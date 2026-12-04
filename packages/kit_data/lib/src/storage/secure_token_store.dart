import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kit_core/kit_core.dart';

/// Session tokens in the Android Keystore / iOS Keychain.
class SecureTokenStore implements TokenStore {
  new([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _accessTokenKey = 'kit.access_token';
  static const _refreshTokenKey = 'kit.refresh_token';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readAccessToken() => _storage.read(key: _accessTokenKey);

  @override
  Future<void> writeAccessToken(String token) =>
      _storage.write(key: _accessTokenKey, value: token);

  @override
  Future<String?> readRefreshToken() => _storage.read(key: _refreshTokenKey);

  @override
  Future<void> writeRefreshToken(String? token) => token == null
      ? _storage.delete(key: _refreshTokenKey)
      : _storage.write(key: _refreshTokenKey, value: token);

  @override
  Future<void> clear() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }
}
