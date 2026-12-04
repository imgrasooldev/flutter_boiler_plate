import 'package:kit_core/kit_core.dart';
import 'package:kit_network/kit_network.dart';
import 'package:kit_sync/kit_sync.dart';
import 'package:test/test.dart';

Object? _json(Object? json) => json;

void main() {
  late MockBackend backend;
  late InMemoryTokenStore tokens;
  late ApiClient api;
  late List<Map<String, Object?>> saves;

  final now = DateTime.utc(2026, 12, 5, 10);

  ApiClient clientFor(MockBackend server) => ApiClient.create(
    baseUrl: AppConfig.mockBaseUrl,
    tokens: tokens,
    retryDelays: const [],
    httpAdapter: server,
  );

  Future<void> signIn() async {
    final result = await api.post(
      '/v1/auth/login',
      body: {'email': 'sara@example.com', 'password': 'secret'},
      decode: unwrapObject,
    );
    await tokens.writeAccessToken(result.valueOrNull!['token']! as String);
  }

  setUp(() {
    saves = [];
    tokens = InMemoryTokenStore();
    backend = MockBackend(
      latency: Duration.zero,
      clock: FixedClock(now),
      appConfig: {
        'flags': {'new_editor': true},
      },
      onChanged: saves.add,
    );
    api = clientFor(backend);
  });

  group('auth', () {
    test('signs in with any email and answers me with that user', () async {
      await signIn();
      final me = await api.get('/v1/auth/me', decode: unwrapObject);
      expect(me.valueOrNull, {
        'id': 'sara@example.com',
        'name': 'sara',
        'email': 'sara@example.com',
      });
    });

    test('password "wrong" gives field errors the app can read', () async {
      final result = await api.post(
        '/v1/auth/login',
        body: {'email': 'sara@example.com', 'password': 'wrong'},
        decode: _json,
      );
      final failure = result.failureOrNull;
      expect(failure, isA<ValidationFailure>());
      expect((failure! as ValidationFailure).fieldErrors, contains('email'));
    });

    test('protected routes need a token', () async {
      final result = await api.get('/v1/notes', decode: _json);
      expect(result.failureOrNull, isA<AuthFailure>());
    });

    test('app config is public', () async {
      final result = await HttpRemoteConfigSource(api).fetch();
      expect(result.valueOrNull!.flag('new_editor'), isTrue);
    });
  });

  group('REST', () {
    setUp(signIn);

    test('PUT, GET, PATCH and DELETE any resource', () async {
      await api.put(
        '/v1/notes/n1',
        body: {'title': 'Milk', 'body': ''},
        decode: _json,
      );
      await api.patch('/v1/notes/n1', body: {'title': 'Eggs'}, decode: _json);

      final one = await api.get('/v1/notes/n1', decode: unwrapObject);
      expect(one.valueOrNull, containsPair('title', 'Eggs'));
      expect(one.valueOrNull, containsPair('version', 2));

      await api.delete('/v1/notes/n1');
      final gone = await api.get('/v1/notes/n1', decode: _json);
      expect(gone.failureOrNull, isA<NotFoundFailure>());
      expect(backend.records('notes'), isEmpty);
    });

    test('lists, with cursor paging when a limit is given', () async {
      for (final id in ['a', 'b', 'c']) {
        await api.post('/v1/tasks', body: {'id': id}, decode: _json);
      }
      final all = await api.get('/v1/tasks', decode: unwrapData);
      expect(all.valueOrNull, hasLength(3));

      final first = await api.get(
        '/v1/tasks',
        query: {'limit': 2},
        decode: (json) => readPage(json, (item) => item),
      );
      expect(first.valueOrNull!.items, hasLength(2));
      expect(first.valueOrNull!.nextCursor, '2');
    });

    test('reports every write so the state can be saved', () async {
      await api.put('/v1/notes/n1', body: {'title': 'A'}, decode: _json);
      expect(saves, hasLength(1));

      final restored = MockBackend(initialState: saves.last);
      expect(restored.records('notes').single['title'], 'A');
    });
  });

  group('sync', () {
    setUp(signIn);

    OutboxEntry change(String id, SyncOperation operation, String title) =>
        OutboxEntry(
          id: id,
          entityType: 'notes',
          entityId: 'n1',
          operation: operation,
          payload: {
            'id': 'n1',
            'title': title,
            'updated_at': now.toIso8601String(),
          },
          createdAt: now,
        );

    test('push is idempotent and pull returns the latest row', () async {
      final transport = HttpSyncTransport(api);
      final entry = change('c1', SyncOperation.upsert, 'Milk');

      final pushed = await transport.push([entry, entry]);
      expect(pushed.valueOrNull!.accepted, {'c1'});
      await transport.push([entry]);
      expect(backend.records('notes').single['version'], 1);

      final page = await transport.pull(entityType: 'notes');
      expect(page.valueOrNull!.changes.single.payload['title'], 'Milk');
      expect(page.valueOrNull!.nextCursor, '1');

      final later = await transport.pull(entityType: 'notes', cursor: '1');
      expect(later.valueOrNull!.changes, isEmpty);
    });

    test('deletes come back as tombstones', () async {
      final transport = HttpSyncTransport(api);
      await transport.push([change('c1', SyncOperation.upsert, 'Milk')]);
      await transport.push([change('c2', SyncOperation.delete, 'Milk')]);

      final page = await transport.pull(entityType: 'notes');
      expect(page.valueOrNull!.changes.single.operation, SyncOperation.delete);
    });
  });

  test('custom handlers run before the built-in routes', () async {
    final server = MockBackend(
      latency: Duration.zero,
      handlers: [
        (request, _) => request.path == '/v1/app-config'
            ? const MockResponse.ok({'store_url': 'custom'})
            : null,
      ],
    );
    final result = await HttpRemoteConfigSource(clientFor(server)).fetch();
    expect(result.valueOrNull!.storeUrl, 'custom');
  });

  test('a failure rate of 1 answers every request with 503', () async {
    backend.failureRate = 1;
    final result = await api.get('/v1/app-config', decode: _json);
    expect(
      result.failureOrNull,
      isA<NetworkFailure>().having((f) => f.statusCode, 'status', 503),
    );
  });

  test('the network log records each request without bodies', () async {
    final log = NetworkLog(capacity: 2);
    final logged = ApiClient.create(
      baseUrl: AppConfig.mockBaseUrl,
      tokens: tokens,
      retryDelays: const [],
      httpAdapter: backend,
      extraInterceptors: [NetworkLogInterceptor(log)],
    );

    await logged.get('/v1/app-config', decode: _json);
    await logged.get('/v1/notes', decode: _json);
    await logged.get('/v1/auth/me', query: {'x': 1}, decode: _json);

    expect(log.entries, hasLength(2));
    expect(log.entries.first.url, '/v1/auth/me?x=1');
    expect(log.entries.first.status, 401);
    expect(log.entries.first.isSuccess, isFalse);

    log.clear();
    expect(log.entries, isEmpty);
    await log.dispose();
  });
}
