/// Where the session token lives. The Flutter implementation
/// (`SecureTokenStore` in `kit_data`) uses the platform keychain/keystore.
abstract interface class TokenStore {
  Future<String?> readAccessToken();
  Future<void> writeAccessToken(String token);
  Future<void> clear();
}

/// Keeps the token in memory only. For tests.
class InMemoryTokenStore implements TokenStore {
  String? _token;

  @override
  Future<String?> readAccessToken() async => _token;

  @override
  Future<void> writeAccessToken(String token) async => _token = token;

  @override
  Future<void> clear() async => _token = null;
}
