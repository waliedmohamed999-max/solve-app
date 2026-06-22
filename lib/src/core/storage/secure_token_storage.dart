import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureTokenStorage {
  SecureTokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _accessTokenKey = 'solve_access_token';
  static const _refreshTokenKey = 'solve_refresh_token';
  static const _operationTimeout = Duration(seconds: 2);

  Future<String?> readAccessToken() => _safeRead(_accessTokenKey);

  Future<String?> readRefreshToken() => _safeRead(_refreshTokenKey);

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _safeWrite(_accessTokenKey, accessToken);
    await _safeWrite(_refreshTokenKey, refreshToken);
  }

  Future<void> clear() async {
    await _safeDelete(_accessTokenKey);
    await _safeDelete(_refreshTokenKey);
  }

  Future<String?> _safeRead(String key) async {
    try {
      return await _storage.read(key: key).timeout(_operationTimeout);
    } catch (_) {
      return null;
    }
  }

  Future<void> _safeWrite(String key, String value) async {
    try {
      await _storage.write(key: key, value: value).timeout(_operationTimeout);
    } catch (_) {}
  }

  Future<void> _safeDelete(String key) async {
    try {
      await _storage.delete(key: key).timeout(_operationTimeout);
    } catch (_) {}
  }
}
