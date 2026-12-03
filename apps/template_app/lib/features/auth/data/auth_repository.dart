import 'dart:async';
import 'dart:convert';

import 'package:kit_core/kit_core.dart';
import 'package:kit_network/kit_network.dart';

import '../domain/auth_state.dart';
import '../domain/user.dart';

/// Where the auth calls go. Change the paths to match your backend.
class AuthEndpoints {
  const new({
    this.login = '/v1/auth/login',
    this.me = '/v1/auth/me',
    this.logout = '/v1/auth/logout',
  });

  final String login;
  final String me;
  final String logout;
}

/// Bearer-token sign-in that works with any backend (Laravel Sanctum,
/// FastAPI + JWT, Django REST, Node…):
///
/// | Call           | Request                          | Response                              |
/// |----------------|----------------------------------|---------------------------------------|
/// | `POST login`   | `{email, password, device_name}` | `{token or access_token, user?}`      |
/// | `GET  me`      | —                                | `{user}` or the user object itself    |
/// | `POST logout`  | —                                | anything (best effort)                |
///
/// A `{"data": …}` envelope is accepted everywhere. If the login answer has
/// no `user`, it is fetched from `me` right after.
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
    this._endpoints = const AuthEndpoints(),
  }) {
    _expirySubscription = expiry.stream.listen((_) => unawaited(signOut()));
  }

  static const _userKey = 'auth.user';

  final ApiClient _api;
  final TokenStore _tokens;
  final PreferencesStore _prefs;
  final String _deviceName;
  final AuthEndpoints _endpoints;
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
    final login = await _api.post(
      _endpoints.login,
      body: {'email': email, 'password': password, 'device_name': _deviceName},
      decode: _LoginResponse.fromJson,
    );
    if (login case Err(:final failure)) return Result.err(failure);
    final response = login.valueOrNull!;
    await _tokens.writeAccessToken(response.token);

    final user = response.user != null
        ? Result.ok(response.user!)
        : await _fetchMe();
    switch (user) {
      case Ok(value: final user):
        await _saveUser(user);
      case Err():
        await _tokens.clear();
    }
    return user;
  }

  /// Refreshes the profile when online. Failures are ignored: the cached
  /// user is still valid, and a 401 already signs out on its own.
  Future<void> refreshProfile() async {
    if (_state is! SignedIn) return;
    if (await _fetchMe() case Ok(value: final user) when _state is SignedIn) {
      await _saveUser(user);
    }
  }

  /// Signs out locally first (instant, works offline), then tells the
  /// server on a best-effort basis.
  Future<void> signOut() async {
    if (_state is SignedOut) return;
    final hadToken = await _tokens.readAccessToken() != null;
    await _clear();
    if (hadToken) unawaited(_api.post(_endpoints.logout, decode: (_) {}));
  }

  Future<Result<User>> _fetchMe() =>
      _api.get(_endpoints.me, decode: (json) => User.fromJson(_user(json)));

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

/// The user object, whether it comes bare, as `{user: …}` or in `data`.
Map<String, Object?> _user(Object? json) {
  final body = unwrapObject(json);
  return switch (body['user']) {
    final Map<Object?, Object?> user => user.cast<String, Object?>(),
    _ => body,
  };
}

class _LoginResponse {
  const new(this.token, this.user);

  factory fromJson(Object? json) {
    final body = unwrapObject(json);
    final token = body['token'] ?? body['access_token'];
    if (token is! String) {
      throw const FormatException('login response has no token');
    }
    return _LoginResponse(
      token,
      body['user'] is Map ? User.fromJson(_user(body)) : null,
    );
  }

  final String token;
  final User? user;
}
