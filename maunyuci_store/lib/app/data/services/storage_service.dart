import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:maunyuci_core/maunyuci_core.dart';

class StorageService extends GetxService {
  final _storage = const FlutterSecureStorage();

  // Inisialisasi service
  Future<StorageService> init() async {
    return this;
  }

  Future<void> write(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  Future<String?> read(String key) async {
    return await _storage.read(key: key);
  }

  Future<void> delete(String key) async {
    await _storage.delete(key: key);
  }

  Future<void> deleteAll() async {
    await _storage.deleteAll();
  }

  // Helper untuk User Token.
  // Delegasi ke SecureStorageHelper (core) agar hanya ada satu sumber
  // kebenaran untuk key token, dipakai juga oleh interceptor ApiClient.
  Future<void> saveToken(String token) => SecureStorageHelper.saveToken(token);

  Future<String?> getToken() => SecureStorageHelper.getToken();

  Future<void> saveRefreshToken(String refreshToken) =>
      SecureStorageHelper.saveRefreshToken(refreshToken);

  Future<String?> getRefreshToken() => SecureStorageHelper.getRefreshToken();

  Future<void> saveExpiresAtUtc(String expiresAtUtc) =>
      SecureStorageHelper.saveExpiresAtUtc(expiresAtUtc);

  Future<String?> getExpiresAtUtc() => SecureStorageHelper.getExpiresAtUtc();
}
