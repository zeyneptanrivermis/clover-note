import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/storage_keys.dart';

class StorageService {
  StorageService._();
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;

  late final FlutterSecureStorage _storage;

  StorageService._internal() {
    _storage = const FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
    );
  }

  // Generic methods
  Future<void> write(String key, String value) async => await _storage.write(key: key, value: value);
  Future<String?> read(String key) async => await _storage.read(key: key);
  Future<void> delete(String key) async => await _storage.delete(key: key);
  Future<void> clearAll() async => await _storage.deleteAll();

  // Typed Helper Methods
  Future<void> saveAccessToken(String token) async => await write(StorageKeys.accessToken, token);
  Future<String?> getAccessToken() async => await read(StorageKeys.accessToken);

  Future<void> saveRefreshToken(String token) async => await write(StorageKeys.refreshToken, token);
  Future<String?> getRefreshToken() async => await read(StorageKeys.refreshToken);

  Future<void> clearAuth() async {
    await delete(StorageKeys.accessToken);
    await delete(StorageKeys.refreshToken);
  }

  // Activities
  Future<void> saveActivities(String jsonStr) async => await write(StorageKeys.userActivitiesCache, jsonStr);
  Future<String?> getActivities() async => await read(StorageKeys.userActivitiesCache);
}








