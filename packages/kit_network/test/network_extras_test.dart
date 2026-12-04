import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_network/kit_network.dart';
import 'package:test/test.dart';

/// Answers from a queue of statuses per path and records what it saw.
class _Server implements HttpClientAdapter {
  final statuses = <String, List<int>>{};
  final seen = <RequestOptions>[];
  final bodies = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    seen.add(options);
    if (requestStream != null) {
      final bytes = await requestStream.expand((chunk) => chunk).toList();
      bodies.add(latin1.decode(bytes));
    }
    final queue = statuses[options.path] ?? [200];
    final status = queue.length > 1 ? queue.removeAt(0) : queue.single;
    return ResponseBody.fromString(
      jsonEncode({'id': '1'}),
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
  late List<Duration> waits;
  late String language;
  late ApiClient api;

  setUp(() {
    server = _Server();
    waits = [];
    language = 'en';
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = server;
    dio.interceptors.addAll([
      HeadersInterceptor(() => {'Accept-Language': language}),
      AuthInterceptor(InMemoryTokenStore()),
      RetryInterceptor(dio, wait: (delay) async => waits.add(delay)),
    ]);
    api = ApiClient(dio);
  });

  group('retry', () {
    test('a GET that hits a busy gateway is tried again', () async {
      server.statuses['/x'] = [503, 502, 200];
      final result = await api.get('/x', decode: (json) => json);

      expect(result.isOk, isTrue);
      expect(server.seen, hasLength(3));
      expect(waits, const [Duration(milliseconds: 400), Duration(seconds: 1)]);
    });

    test('gives up after the last delay', () async {
      server.statuses['/x'] = [503];
      final result = await api.get('/x', decode: (json) => json);

      expect(result.isErr, isTrue);
      expect(server.seen, hasLength(3));
    });

    test('a POST is never repeated', () async {
      server.statuses['/orders'] = [503];
      await api.post('/orders', body: {'a': 1}, decode: (json) => json);
      expect(server.seen, hasLength(1));
    });

    test('a client error (404) is not retried', () async {
      server.statuses['/x'] = [404];
      await api.get('/x', decode: (json) => json);
      expect(server.seen, hasLength(1));
    });
  });

  test('headers are read fresh for every request', () async {
    await api.get('/x', decode: (json) => json);
    language = 'ur';
    await api.get('/x', decode: (json) => json);

    expect(server.seen.map((request) => request.headers['Accept-Language']), [
      'en',
      'ur',
    ]);
  });

  test(
    'upload sends files and fields as multipart and reports progress',
    () async {
      final progress = <int>[];
      final result = await api.upload(
        '/v1/files',
        files: [
          UploadFile.bytes(
            'file',
            utf8.encode('hello'),
            filename: 'note.txt',
            contentType: 'text/plain',
          ),
        ],
        fields: {'title': 'Note', 'skip': null},
        onProgress: (sent, total) => progress.add(sent),
        decode: (json) => (json! as Map)['id'],
      );

      expect(result.valueOrNull, '1');
      expect(server.seen.single.contentType, startsWith('multipart/form-data'));
      final body = server.bodies.single;
      expect(body, contains('name="file"; filename="note.txt"'));
      expect(body, contains('hello'));
      expect(body, contains('name="title"'));
      expect(body, isNot(contains('skip')));
      expect(progress, isNotEmpty);
    },
  );
}
