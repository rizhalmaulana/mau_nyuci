import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageHelper {
  static const _storage = FlutterSecureStorage();

  static const _tokenKey = 'jwt_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _expiresAtUtcKey = 'token_expires_at_utc';
  static const _roleKey = 'user_role';

  static Future<void> saveToken(String token) async => await _storage.write(key: _tokenKey, value: token);
  static Future<void> saveRefreshToken(String refreshToken) async => await _storage.write(key: _refreshTokenKey, value: refreshToken);
  static Future<void> saveExpiresAtUtc(String expiresAtUtc) async => await _storage.write(key: _expiresAtUtcKey, value: expiresAtUtc);
  static Future<void> saveRole(String role) async => await _storage.write(key: _roleKey, value: role);

  static Future<String?> getToken() async => await _storage.read(key: _tokenKey);
  static Future<String?> getRefreshToken() async => await _storage.read(key: _refreshTokenKey);
  static Future<String?> getExpiresAtUtc() async => await _storage.read(key: _expiresAtUtcKey);
  static Future<String?> getRole() async => await _storage.read(key: _roleKey);

  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  /// Hapus hanya data sesi/auth. Gunakan saat 401 agar data lain di secure
  /// storage tidak ikut terhapus.
  static Future<void> clearAuth() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _refreshTokenKey);
    await _storage.delete(key: _expiresAtUtcKey);
    await _storage.delete(key: _roleKey);
  }

  static Future<void> write(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  static Future<String?> read(String key) async {
    return await _storage.read(key: key);
  }
}