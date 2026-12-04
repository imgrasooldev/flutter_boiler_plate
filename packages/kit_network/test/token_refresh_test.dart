import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_network/kit_network.dart';
import 'package:test/test.dart';

/// `/x` answers 200 only to the fresh token; `/v1/auth/refresh` hands one out.
class _Server implements HttpClientAdapter {
  int refreshCalls = 0;
  bool refreshWorks = true;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final (int status, Object body) = switch (options.path) {
      '/v1/auth/refresh' when refreshWorks => (
        200,
        {'access_token': 'fresh', 'refresh_token': 'r2'},
      ),
      '/v1/auth/refresh' => (401, {'detail': 'expired'}),
      _ when options.headers['Authorization'] == 'Bearer fresh' => (
        200,
        {'ok': true},
      ),
      _ => (401, {'detail': 'token expired'}),
    };
    if (options.path == '/v1/auth/refresh') refreshCalls++;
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
  late _Server server;
  late InMemoryTokenStore tokens;
  late int signOuts;
  late ApiClient api;

  setUp(() async {
    server = _Server();
    tokens = InMemoryTokenStore();
    await tokens.writeAccessToken('stale');
    await tokens.writeRefreshToken('r1');
    signOuts = 0;
    api = ApiClient.create(
      baseUrl: 'https://api.test',
      tokens: tokens,
      refreshPath: '/v1/auth/refresh',
      onUnauthorized: () => signOuts++,
      httpAdapter: server,
    );
  });

  Future<Result<Object?>> call() => api.get('/x', decode: (json) => json);

  test('an expired token is renewed and the request retried', () async {
    expect((await call()).isOk, isTrue);
    expect(await tokens.readAccessToken(), 'fresh');
    expect(await tokens.readRefreshToken(), 'r2', reason: 'rotated');
    expect(signOuts, 0);
  });

  test('requests failing together share one refresh', () async {
    final results = await Future.wait([call(), call(), call()]);
    expect(results.every((r) => r.isOk), isTrue);
    expect(server.refreshCalls, 1);
  });

  test('a failed refresh signs the user out', () async {
    server.refreshWorks = false;
    expect((await call()).failureOrNull, isA<AuthFailure>());
    expect(signOuts, 1);
  });

  test('no refresh token (Sanctum): straight to sign-out', () async {
    await tokens.writeRefreshToken(null);
    expect((await call()).failureOrNull, isA<AuthFailure>());
    expect(server.refreshCalls, 0);
    expect(signOuts, 1);
  });
}
