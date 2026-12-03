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
  );

  setUp(() {
    server = _FakeServer();
    tokens = InMemoryTokenStore();
    prefs = InMemoryPreferencesStore();
    expiry = SessionExpiry();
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
}
