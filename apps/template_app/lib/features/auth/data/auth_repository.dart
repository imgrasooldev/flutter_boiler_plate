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
    this.deleteAccount = '/v1/auth/me',
  });

  final String login;
  final String me;
  final String logout;

  /// `DELETE` — required by the App Store and Google Play for any app that
  /// lets people sign up.
  final String deleteAccount;
}

/// Bearer-token sign-in that works with any backend (Laravel Sanctum,
/// FastAPI + JWT, Django REST, Node…):
///
/// | Call           | Request                          | Response                              |
/// |----------------|----------------------------------|---------------------------------------|
/// | `POST login`   | `{email, password, device_name}` | `{token or access_token, user?}`      |
/// | `GET  me`      | —                                | `{user}` or the user object itself    |
/// | `POST logout`  | —                                | anything (best effort)                |
/// | `DELETE me`    | —                                | 2xx when the account is gone          |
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
    this._clearLocalData,
  }) {
    _expirySubscription = expiry.stream.listen((_) => unawaited(signOut()));
  }

  static const _userKey = 'auth.user';

  /// Who used this device last — kept after sign-out, so we can tell when a
  /// *different* person signs in.
  static const _lastUserKey = 'auth.last_user_id';

  final ApiClient _api;
  final TokenStore _tokens;
  final PreferencesStore _prefs;
  final String _deviceName;
  final AuthEndpoints _endpoints;

  /// Wipes this device's copy of the user's data (database rows).
  final Future<void> Function()? _clearLocalData;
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
    await _tokens.writeRefreshToken(response.refreshToken);

    final user = response.user != null
        ? Result.ok(response.user!)
        : await _fetchMe();
    switch (user) {
      case Ok(value: final user):
        await _forgetPreviousUser(user);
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

  /// Deletes the account on the server, then everything about it on this
  /// device. Stays signed in if the server refuses (e.g. offline), so the
  /// user can try again.
  Future<Result<void>> deleteAccount() async {
    final result = await _api.delete(_endpoints.deleteAccount);
    if (result.isOk) {
      await _clearLocalData?.call();
      await _prefs.remove(_lastUserKey);
      await _clear();
    }
    return result;
  }

  /// A different person signing in must not see the previous one's data.
  /// Sign-out alone keeps it: unsynced changes are not lost when the same
  /// person signs back in.
  Future<void> _forgetPreviousUser(User user) async {
    final previous = await _prefs.getString(_lastUserKey);
    if (previous != null && previous != user.id) await _clearLocalData?.call();
    await _prefs.setString(_lastUserKey, user.id);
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
  const new(this.token, this.user, this.refreshToken);

  factory fromJson(Object? json) {
    final body = unwrapObject(json);
    final token = body['token'] ?? body['access_token'];
    if (token is! String) {
      throw const FormatException('login response has no token');
    }
    return _LoginResponse(
      token,
      body['user'] is Map ? User.fromJson(_user(body)) : null,
      body['refresh_token'] as String?,
    );
  }

  final String token;
  final User? user;
  final String? refreshToken;
}
