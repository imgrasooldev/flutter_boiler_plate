/// Where the session tokens live. The Flutter implementation
/// (`SecureTokenStore` in `kit_data`) uses the platform keychain/keystore.
///
/// The refresh token is optional: Laravel Sanctum issues none, JWT backends
/// (FastAPI, Django SimpleJWT, Node) usually do.
abstract interface class TokenStore {
  Future<String?> readAccessToken();
  Future<void> writeAccessToken(String token);

  Future<String?> readRefreshToken();

  /// `null` removes it.
  Future<void> writeRefreshToken(String? token);

  /// Removes both tokens.
  Future<void> clear();
}

/// Keeps the tokens in memory only. For tests.
class InMemoryTokenStore implements TokenStore {
  String? _access;
  String? _refresh;

  @override
  Future<String?> readAccessToken() async => _access;

  @override
  Future<void> writeAccessToken(String token) async => _access = token;

  @override
  Future<String?> readRefreshToken() async => _refresh;

  @override
  Future<void> writeRefreshToken(String? token) async => _refresh = token;

  @override
  Future<void> clear() async => _access = _refresh = null;
}
