import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../constants/api_constants.dart';
import '../storage/secure_storage_helper.dart';

class ApiClient {
  late Dio dio;
  static void Function()? onUnauthorized;
  static void Function()? onForbidden; // Added for 403 handling

  /// Penanda request yang sudah pernah di-retry setelah refresh token.
  static const _retriedKey = '__maunyuci_retried';

  /// Refresh yang sedang berjalan. Static agar semua instance [ApiClient]
  /// (setiap provider bisa membuat instance sendiri) berbagi satu proses
  /// refresh saat banyak request kena 401 bersamaan.
  static Future<String?>? _refreshInFlight;

  ApiClient() {
    dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(milliseconds: ApiConstants.connectionTimeout),
      receiveTimeout: const Duration(milliseconds: ApiConstants.receiveTimeout),
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await SecureStorageHelper.getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) async {
        final statusCode = e.response?.statusCode;
        final path = e.requestOptions.path;

        if (statusCode == 401 && !_isAuthPath(path)) {
          // Request hasil retry yang masih 401: jangan refresh lagi,
          // serahkan ke pemanggil retry agar tidak terjadi loop.
          if (e.requestOptions.extra[_retriedKey] == true) {
            return handler.next(e);
          }

          final newToken = await _refreshAccessToken();
          if (newToken != null && newToken.isNotEmpty) {
            try {
              final response = await _retryWithToken(e, newToken);
              return handler.resolve(response);
            } on DioException catch (retryError) {
              final retryStatus = retryError.response?.statusCode;
              if (retryStatus == 401) {
                await _handleSessionExpired();
              } else if (retryStatus == 403) {
                onForbidden?.call();
              }
              return handler.next(retryError);
            } catch (_) {
              // Retry gagal bukan karena auth: biarkan error asli tampil.
              return handler.next(e);
            }
          }

          await _handleSessionExpired();
        } else if (statusCode == 403) {
          if (onForbidden != null) {
            onForbidden!();
          }
        }
        return handler.next(e);
      },
    ));
  }

  static Future<void> _handleSessionExpired() async {
    await SecureStorageHelper.clearAuth();
    if (onUnauthorized != null) {
      onUnauthorized!();
    }
  }

  /// Endpoint auth tidak boleh memicu refresh (mencegah loop).
  static bool _isAuthPath(String path) {
    return path.contains(ApiConstants.login) ||
        path.contains(ApiConstants.firebaseAuth) ||
        path.contains(ApiConstants.register) ||
        path.contains(ApiConstants.refreshToken) ||
        path.contains(ApiConstants.logout);
  }

  Future<Response> _retryWithToken(DioException e, String token) {
    final options = e.requestOptions;
    options.headers['Authorization'] = 'Bearer $token';
    options.extra[_retriedKey] = true;

    // FormData yang sudah terkirim tidak bisa dipakai ulang; clone dulu.
    final data = options.data;
    if (data is FormData) {
      options.data = data.clone();
    }

    return dio.fetch(options);
  }

  /// Refresh access token sekali untuk semua request yang menunggu.
  static Future<String?> _refreshAccessToken() {
    return _refreshInFlight ??= _performRefresh().whenComplete(() {
      _refreshInFlight = null;
    });
  }

  static Future<String?> _performRefresh() async {
    final refreshToken = await SecureStorageHelper.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return null;

    // Dio terpisah tanpa interceptor agar tidak terjadi rekursi refresh.
    final refreshDio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(milliseconds: ApiConstants.connectionTimeout),
      receiveTimeout: const Duration(milliseconds: ApiConstants.receiveTimeout),
    ));

    try {
      final response = await refreshDio.post(
        ApiConstants.refreshToken,
        data: {'refreshToken': refreshToken},
        options: Options(contentType: 'application/json'),
      );

      // Backend memakai envelope { success, message, data }.
      final body = response.data;
      final data = body is Map<String, dynamic> && body['data'] != null
          ? body['data']
          : body;
      if (data is! Map) return null;

      final token =
          (data['token'] ?? data['accessToken'] ?? data['access_token'])?.toString();
      if (token == null || token.isEmpty) return null;

      await SecureStorageHelper.saveToken(token);

      final newRefreshToken =
          (data['refreshToken'] ?? data['refresh_token'])?.toString();
      if (newRefreshToken != null && newRefreshToken.isNotEmpty) {
        await SecureStorageHelper.saveRefreshToken(newRefreshToken);
      }

      final expiresAtUtc =
          (data['expiresAtUtc'] ?? data['expiresAt'] ?? data['expires_at_utc'])
              ?.toString();
      if (expiresAtUtc != null && expiresAtUtc.isNotEmpty) {
        await SecureStorageHelper.saveExpiresAtUtc(expiresAtUtc);
      }

      return token;
    } on DioException catch (e) {
      debugPrint('[API REFRESH] gagal: HTTP ${e.response?.statusCode}');
      return null;
    } catch (e) {
      debugPrint('[API REFRESH] error: $e');
      return null;
    }
  }

  /// Transport internal. Jangan panggil [dio] langsung dari Provider/Controller.
  /// Gunakan [ApiClientNetwork] agar parsing envelope, error handling,
  /// dan content-type (JSON vs multipart) konsisten.
  /// Getter ini dipertahankan hanya untuk kompatibilitas internal.
  @Deprecated('Gunakan ApiClientNetwork agar tidak bypass interceptor/parsing envelope')
  Dio get formDataClient => dio;

  static String handleErrorMessage(dynamic responseData) {
    if (responseData == null) {
      return 'Terjadi kesalahan. Silakan coba lagi.';
    }

    String extractMessage() {
      if (responseData is String) {
        return responseData;
      }

      if (responseData is Map<String, dynamic>) {
        if (responseData.containsKey('message')) {
          return responseData['message'].toString();
        }
        
        if (responseData.containsKey('errors')) {
          final errors = responseData['errors'];
          if (errors is List && errors.isNotEmpty) {
            return errors.join('\n');
          }
          if (errors is Map && errors.isNotEmpty) {
            return errors.values.first?.toString() ?? 'Terjadi kesalahan.';
          }
        }
      }
      return 'Terjadi kesalahan. Silakan coba lagi.';
    }

    String message = extractMessage();

    // Saring pesan error teknis (database/server exception) menjadi bahasa yang dimengerti user
    final technicalKeywords = [
      'inner exception',
      'saving the entity changes',
      'SqlException',
      'NullReferenceException',
      'System.Exception',
      'Stack trace',
    ];

    for (var keyword in technicalKeywords) {
      if (message.toLowerCase().contains(keyword.toLowerCase())) {
        return 'Maaf, terjadi kendala pada sistem kami. Silakan periksa kembali kelengkapan data Anda atau coba beberapa saat lagi.';
      }
    }

    return message;
  }
}
