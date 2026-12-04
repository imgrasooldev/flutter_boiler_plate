import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_network/kit_network.dart';
import 'package:template_app/features/auth/data/auth_repository.dart';
import 'package:template_app/features/auth/domain/auth_state.dart';
import 'package:template_app/features/auth/domain/user.dart';

/// A scripted server: path → (status, JSON body). Everything above the
/// socket — interceptors, error mapping, the repository — is real.
class _FakeServer implements HttpClientAdapter {
  final routes = <String, (int, Object?)>{};
  final calls = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls.add('${options.method} ${options.path}');
    final (status, body) = routes[options.path] ?? (404, {'message': 'nope'});
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  const sara = User(id: '7', name: 'Sara', email: 'sara@example.com');

  late _FakeServer server;
  late InMemoryTokenStore tokens;
  late InMemoryPreferencesStore prefs;
  late SessionExpiry expiry;
  late int wipes;

  AuthRepository build() => AuthRepository(
    api: ApiClient.create(
      baseUrl: 'https://api.test',
      tokens: tokens,
      onUnauthorized: expiry.notify,
      httpAdapter: server,
    ),
    tokens: tokens,
    prefs: prefs,
    expiry: expiry,
    deviceName: 'test',
    clearLocalData: () async => wipes++,
  );

  setUp(() {
    server = _FakeServer();
    tokens = InMemoryTokenStore();
    prefs = InMemoryPreferencesStore();
    expiry = SessionExpiry();
    wipes = 0;
  });

  test('sign-in stores the token and the user', () async {
    server.routes['/v1/auth/login'] = (
      200,
      {'token': 'secret', 'user': sara.toJson()},
    );
    final auth = build();

    final result = await auth.signIn(email: 'sara@example.com', password: 'x');

    expect(result.valueOrNull, sara);
    expect(auth.state, const SignedIn(sara));
    expect(await tokens.readAccessToken(), 'secret');
  });

  test('the session survives a restart with no network', () async {
    server.routes['/v1/auth/login'] = (
      200,
      {'token': 'secret', 'user': sara.toJson()},
    );
    await build().signIn(email: 'sara@example.com', password: 'x');

    server.routes.clear(); // offline from here on
    final afterRestart = build();
    await afterRestart.restore();

    expect(afterRestart.state, const SignedIn(sara));
  });

  test('wrong password surfaces the field message', () async {
    server.routes['/v1/auth/login'] = (
      422,
      {
        'message': 'invalid',
        'errors': {
          'email': ['These credentials do not match our records.'],
        },
      },
    );

    final result = await build().signIn(email: 'a@b.c', password: 'bad');

    expect(result.failureOrNull, isA<ValidationFailure>());
    expect(await tokens.readAccessToken(), isNull);
  });

  test('a 401 from any request signs the user out', () async {
    server.routes['/v1/auth/login'] = (
      200,
      {'token': 'secret', 'user': sara.toJson()},
    );
    server.routes['/v1/auth/me'] = (401, {'message': 'Unauthenticated.'});
    final auth = build();
    await auth.signIn(email: 'sara@example.com', password: 'x');

    await auth.refreshProfile();
    await pumpEventQueue();

    expect(auth.state, const SignedOut());
    expect(await tokens.readAccessToken(), isNull);
  });

  test('FastAPI style: access_token only, user fetched from /me', () async {
    server.routes['/v1/auth/login'] = (
      200,
      {'access_token': 'jwt', 'token_type': 'bearer'},
    );
    server.routes['/v1/auth/me'] = (200, sara.toJson());
    final auth = build();

    final result = await auth.signIn(email: 'sara@example.com', password: 'x');

    expect(result.valueOrNull, sara);
    expect(await tokens.readAccessToken(), 'jwt');
    expect(server.calls, ['POST /v1/auth/login', 'GET /v1/auth/me']);
  });

  test('deleting the account wipes this device and signs out', () async {
    server.routes['/v1/auth/login'] = (
      200,
      {'token': 'secret', 'user': sara.toJson()},
    );
    final auth = build();
    await auth.signIn(email: 'sara@example.com', password: 'x');

    server.routes['/v1/auth/me'] = (204, null);
    final result = await auth.deleteAccount();

    expect(result.isOk, isTrue);
    expect(server.calls.last, 'DELETE /v1/auth/me');
    expect(wipes, 1);
    expect(auth.state, const SignedOut());
    expect(await tokens.readAccessToken(), isNull);
  });

  test('a failed delete keeps the account and the data', () async {
    server.routes['/v1/auth/login'] = (
      200,
      {'token': 'secret', 'user': sara.toJson()},
    );
    final auth = build();
    await auth.signIn(email: 'sara@example.com', password: 'x');

    server.routes['/v1/auth/me'] = (503, {'message': 'down'});
    expect((await auth.deleteAccount()).isErr, isTrue);
    expect(wipes, 0);
    expect(auth.state, const SignedIn(sara));
  });

  test('a different person signing in never sees the old data', () async {
    const omar = User(id: '8', name: 'Omar', email: 'omar@example.com');
    final auth = build();

    server.routes['/v1/auth/login'] = (
      200,
      {'token': 't1', 'user': sara.toJson()},
    );
    await auth.signIn(email: 'sara@example.com', password: 'x');
    await auth.signOut();
    await auth.signIn(email: 'sara@example.com', password: 'x');
    expect(wipes, 0, reason: 'same person: unsynced work is kept');

    await auth.signOut();
    server.routes['/v1/auth/login'] = (
      200,
      {'token': 't2', 'user': omar.toJson()},
    );
    await auth.signIn(email: 'omar@example.com', password: 'x');
    expect(wipes, 1);
  });

  test('a refresh token from the login is stored', () async {
    server.routes['/v1/auth/login'] = (
      200,
      {'access_token': 'a', 'refresh_token': 'r', 'user': sara.toJson()},
    );
    await build().signIn(email: 'sara@example.com', password: 'x');
    expect(await tokens.readRefreshToken(), 'r');
  });
}
