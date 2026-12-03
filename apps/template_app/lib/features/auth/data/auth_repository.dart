import 'dart:async';
import 'dart:convert';

import 'package:kit_core/kit_core.dart';
import 'package:kit_network/kit_network.dart';

import '../domain/auth_state.dart';
import '../domain/user.dart';

/// Token sign-in against a Laravel Sanctum–style API:
///
/// | Call                    | Request                              | Response        |
/// |-------------------------|--------------------------------------|-----------------|
/// | `POST /v1/auth/login`   | `{email, password, device_name}`     | `{token, user}` |
/// | `GET  /v1/auth/me`      | —                                    | `{user}`        |
/// | `POST /v1/auth/logout`  | —                                    | `204`           |
///
/// The user is cached next to the token, so a signed-in person can open the
/// app with no connection (hybrid mode keeps working offline). A 401 from
/// *any* request signs them out through [SessionExpiry].
class AuthRepository {
  new({
    required this._api,
    required this._tokens,
    required this._prefs,
    required SessionExpiry expiry,
    required this._deviceName,
  }) {
    _expirySubscription = expiry.stream.listen((_) => unawaited(signOut()));
  }

  static const _userKey = 'auth.user';

  final ApiClient _api;
  final TokenStore _tokens;
  final PreferencesStore _prefs;
  final String _deviceName;
  late final StreamSubscription<void> _expirySubscription;

  final _changes = StreamController<AuthState>.broadcast();
  AuthState _state = const SignedOut();

  AuthState get state => _state;

  /// Current state first, then every change.
  Stream<AuthState> watch() async* {
    yield _state;
    yield* _changes.stream;
  }

  /// Restores the cached session. No network — the app starts instantly.
  Future<void> restore() async {
    final token = await _tokens.readAccessToken();
    final cached = await _prefs.getString(_userKey);
    if (token == null || cached == null) return _emit(const SignedOut());
    try {
      final json = (jsonDecode(cached) as Map).cast<String, Object?>();
      _emit(SignedIn(User.fromJson(json)));
    } on Object {
      await _clear();
    }
  }

  Future<Result<User>> signIn({
    required String email,
    required String password,
  }) async {
    final result = await _api.post(
      '/v1/auth/login',
      body: {'email': email, 'password': password, 'device_name': _deviceName},
      decode: (json) => _LoginResponse.fromJson(json! as Map),
    );
    switch (result) {
      case Ok(value: final login):
        await _tokens.writeAccessToken(login.token);
        await _saveUser(login.user);
        return Result.ok(login.user);
      case Err(:final failure):
        return Result.err(failure);
    }
  }

  /// Refreshes the profile when online. Failures are ignored: the cached
  /// user is still valid, and a 401 already signs out on its own.
  Future<void> refreshProfile() async {
    if (_state is! SignedIn) return;
    final result = await _api.get(
      '/v1/auth/me',
      decode: (json) => User.fromJson(_unwrap(json! as Map, 'user')),
    );
    if (result case Ok(value: final user) when _state is SignedIn) {
      await _saveUser(user);
    }
  }

  /// Signs out locally first (instant, works offline), then tells the
  /// server on a best-effort basis.
  Future<void> signOut() async {
    if (_state is SignedOut) return;
    final hadToken = await _tokens.readAccessToken() != null;
    await _clear();
    if (hadToken) unawaited(_api.post('/v1/auth/logout', decode: (_) {}));
  }

  Future<void> dispose() async {
    await _expirySubscription.cancel();
    await _changes.close();
  }

  Future<void> _saveUser(User user) async {
    await _prefs.setString(_userKey, jsonEncode(user.toJson()));
    _emit(SignedIn(user));
  }

  Future<void> _clear() async {
    await _tokens.clear();
    await _prefs.remove(_userKey);
    _emit(const SignedOut());
  }

  void _emit(AuthState state) {
    if (state == _state) return;
    _state = state;
    _changes.add(state);
  }
}

/// Laravel resources often wrap payloads in `{"data": …}`; accept both.
Map<String, Object?> _unwrap(Map<dynamic, dynamic> json, String key) {
  final body = (json['data'] as Map? ?? json).cast<String, Object?>();
  return ((body[key] as Map?) ?? body).cast<String, Object?>();
}

class _LoginResponse {
  const new(this.token, this.user);

  factory fromJson(Map<dynamic, dynamic> json) {
    final body = (json['data'] as Map? ?? json).cast<String, Object?>();
    return _LoginResponse(
      body['token']! as String,
      User.fromJson(_unwrap(body, 'user')),
    );
  }

  final String token;
  final User user;
}
