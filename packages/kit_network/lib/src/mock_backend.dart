import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:kit_core/kit_core.dart';

/// One request as the [MockBackend] sees it.
class MockRequest {
  const new({
    required this.method,
    required this.path,
    required this.query,
    required this.body,
    required this.bearerToken,
  });

  /// `GET`, `POST`… in capitals.
  final String method;

  /// Path without the base URL, e.g. `/v1/notes/42`.
  final String path;
  final Map<String, String> query;

  /// Decoded JSON body (a `Map` or `List`), or `null`.
  final Object? body;
  final String? bearerToken;

  /// [body] as a JSON object (empty when it is not one).
  Map<String, Object?> get json =>
      body is Map ? (body! as Map).cast<String, Object?>() : const {};

  List<String> get segments =>
      path.split('/').where((part) => part.isNotEmpty).toList();
}

/// What a [MockHandler] answers.
class MockResponse {
  const new(this.status, [this.body]);

  const new ok([Object? body]) : this(200, body);
  const new noContent() : this(204);
  const new notFound() : this(404, const {'message': 'Not found.'});
  const new unauthorized() : this(401, const {'message': 'Unauthenticated.'});

  /// Laravel-style form errors — the app reads every common shape.
  factory invalid(Map<String, String> errors) => MockResponse(422, {
    'message': errors.values.first,
    'errors': {
      for (final MapEntry(:key, :value) in errors.entries) key: [value],
    },
  });

  final int status;
  final Object? body;
}

/// Answers a request, or returns `null` to let the built-in routes try.
typedef MockHandler = FutureOr<MockResponse?> Function(
  MockRequest request,
  MockBackend backend,
);

/// A whole backend in memory, speaking the kit's contract
/// (`docs/backend-contract.md`, `docs/sync-protocol.md`). Plug it into Dio as
/// the HTTP adapter and online / hybrid apps run with no server at all —
/// before the backend exists, in demos, in UI tests.
///
/// ```dart
/// ApiClient.create(baseUrl: AppConfig.mockBaseUrl, tokens: tokens,
///     httpAdapter: MockBackend());
/// ```
///
/// Built in, with no setup:
///
/// | Route | Behaviour |
/// |---|---|
/// | `POST /v1/auth/login` | any email + password; password `wrong` → 422 |
/// | `GET /v1/auth/me`, `POST /v1/auth/logout`, `DELETE /v1/auth/me` | as documented |
/// | `GET /v1/app-config` | [appConfig] |
/// | `POST /v1/sync/push`, `GET /v1/sync/pull` | idempotent, versions, tombstones |
/// | `GET/POST /v1/<things>`, `GET/PUT/PATCH/DELETE /v1/<things>/<id>` | any resource, no code |
///
/// REST and sync share one store, so a note saved over REST is pulled by
/// sync too. Add app-specific routes with [handlers]; they run first.
///
/// [latency] and [failureRate] are mutable, so a debug menu can make the
/// network slow or flaky while the app runs. Pass [onChanged] to persist
/// [toJson] and `initialState` to restore it.
class MockBackend implements HttpClientAdapter {
  new({
    Map<String, Object?>? initialState,
    this.handlers = const [],
    this.appConfig = const {},
    this.latency = const Duration(milliseconds: 300),
    this.failureRate = 0,
    this.onChanged,
    this.basePath = '/v1',
    this._clock = const SystemClock(),
    Random? random,
  }) : _random = random ?? Random() {
    if (initialState != null) _restore(initialState);
  }

  final List<MockHandler> handlers;

  /// Body of `GET /v1/app-config` (`min_version`, `flags`…).
  Map<String, Object?> appConfig;

  /// Delay before every answer, to see loading states.
  Duration latency;

  /// Share of requests (0–1) answered with a 503, to try error and retry
  /// paths.
  double failureRate;

  /// Called after every write with the new [toJson].
  final void Function(Map<String, Object?> state)? onChanged;

  final String basePath;
  final Clock _clock;
  final Random _random;

  /// `entity type → id → row`. A row is `{seq, payload}`.
  final _tables = <String, Map<String, Map<String, Object?>>>{};
  final _processed = <String>[];
  var _seq = 0;

  /// Requests answered so far (handy in tests).
  int requestCount = 0;

  // ---------------------------------------------------------------- state --

  /// The live (not deleted) records of [entity].
  List<Map<String, Object?>> records(String entity) => [
    for (final row in (_tables[entity] ?? const {}).values)
      if (_payload(row)['deleted_at'] == null) _payload(row),
  ];

  /// Inserts or replaces a record, as a server-side write would.
  Map<String, Object?> put(String entity, Map<String, Object?> payload) {
    final id = '${payload['id']}';
    final table = _tables.putIfAbsent(entity, () => {});
    final previous = table[id] == null ? null : _payload(table[id]!);
    final now = _clock.nowUtc().toIso8601String();
    final saved = <String, Object?>{
      ...payload,
      'id': id,
      'updated_at': payload['updated_at'] ?? now,
      'version': ((previous?['version'] as num?)?.toInt() ?? 0) + 1,
      'deleted_at': payload['deleted_at'],
    };
    table[id] = {'seq': ++_seq, 'payload': saved};
    return saved;
  }

  /// Marks a record deleted (a tombstone, so devices learn about it).
  bool remove(String entity, String id) {
    final row = _tables[entity]?[id];
    if (row == null) return false;
    final now = _clock.nowUtc().toIso8601String();
    put(entity, {..._payload(row), 'deleted_at': now, 'updated_at': now});
    return true;
  }

  /// Forgets everything.
  void reset() {
    _tables.clear();
    _processed.clear();
    _seq = 0;
    _changed();
  }

  Map<String, Object?> toJson() => {
    'seq': _seq,
    'tables': _tables,
    'processed': _processed,
  };

  void _restore(Map<String, Object?> state) {
    _seq = (state['seq'] as num?)?.toInt() ?? 0;
    final tables = (state['tables'] as Map?) ?? const {};
    for (final MapEntry(:key, :value) in tables.entries) {
      _tables['$key'] = {
        for (final row in (value as Map).entries)
          '${row.key}': (row.value as Map).cast<String, Object?>(),
      };
    }
    _processed.addAll([
      for (final id in (state['processed'] as List?) ?? const []) '$id',
    ]);
  }

  static Map<String, Object?> _payload(Map<String, Object?> row) =>
      (row['payload']! as Map).cast<String, Object?>();

  void _changed() => onChanged?.call(toJson());

  // ----------------------------------------------------------- transport --

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestCount++;
    final request = MockRequest(
      method: options.method.toUpperCase(),
      path: _relativePath(options),
      query: options.uri.queryParameters,
      body: await _decode(requestStream),
      bearerToken: _bearer(options.headers['Authorization']),
    );
    if (latency > Duration.zero) await Future<void>.delayed(latency);

    final response = _random.nextDouble() < failureRate
        ? const MockResponse(503, {'message': 'Mock server: random failure.'})
        : await _answer(request);
    return response.body == null
        ? ResponseBody.fromString('', response.status)
        : ResponseBody.fromString(
            jsonEncode(response.body),
            response.status,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
  }

  @override
  void close({bool force = false}) {}

  String _relativePath(RequestOptions options) {
    final full = options.uri.path;
    final index = full.indexOf(basePath);
    return index < 0 ? full : full.substring(index);
  }

  static Future<Object?> _decode(Stream<Uint8List>? stream) async {
    if (stream == null) return null;
    final bytes = await stream.expand((chunk) => chunk).toList();
    if (bytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(bytes));
    } on FormatException {
      return null; // multipart or text: handlers can still answer
    }
  }

  static String? _bearer(Object? header) {
    final value = '${header ?? ''}';
    return value.startsWith('Bearer ') ? value.substring(7) : null;
  }

  Future<MockResponse> _answer(MockRequest request) async {
    for (final handler in handlers) {
      if (await handler(request, this) case final response?) return response;
    }
    final route = request.path.startsWith(basePath)
        ? request.path.substring(basePath.length)
        : request.path;
    final parts = route.split('/').where((p) => p.isNotEmpty).toList();
    final method = request.method;

    switch ((method, parts)) {
      case ('POST', ['auth', 'login']):
        return _login(request);
      case ('GET', ['app-config']):
        return MockResponse.ok(appConfig);
    }

    final user = _userFor(request.bearerToken);
    if (user == null) return const MockResponse.unauthorized();

    switch ((method, parts)) {
      case ('GET', ['auth', 'me']):
        return MockResponse.ok({'data': user});
      case ('POST', ['auth', 'logout']):
        return const MockResponse.noContent();
      case ('DELETE', ['auth', 'me']):
        reset();
        return const MockResponse.noContent();
      case ('POST', ['sync', 'push']):
        return _push(request);
      case ('GET', ['sync', 'pull']):
        return _pull(request);
      case ('GET', [final entity]):
        return _list(entity, request);
      case ('POST', [final entity]):
        final id = request.json['id'] ?? _newId();
        final saved = put(entity, {...request.json, 'id': id});
        _changed();
        return MockResponse(201, {'data': saved});
      case ('GET', [final entity, final id]):
        final row = _tables[entity]?[id];
        if (row == null || _payload(row)['deleted_at'] != null) {
          return const MockResponse.notFound();
        }
        return MockResponse.ok({'data': _payload(row)});
      case ('PUT' || 'PATCH', [final entity, final id]):
        final existing = _tables[entity]?[id];
        final base = method == 'PATCH' && existing != null
            ? _payload(existing)
            : const <String, Object?>{};
        final saved = put(entity, {
          ...base,
          ...request.json,
          'id': id,
          'updated_at': request.json['updated_at'],
        });
        _changed();
        return MockResponse.ok({'data': saved});
      case ('DELETE', [final entity, final id]):
        final removed = remove(entity, id);
        if (removed) _changed();
        return removed
            ? const MockResponse.noContent()
            : const MockResponse.notFound();
    }
    return const MockResponse.notFound();
  }

  // -------------------------------------------------------------- routes --

  MockResponse _login(MockRequest request) {
    final email = '${request.json['email'] ?? ''}'.trim();
    final password = '${request.json['password'] ?? ''}';
    if (!email.contains('@')) {
      return MockResponse.invalid({'email': 'Enter a valid email address.'});
    }
    if (password.isEmpty || password == 'wrong') {
      return MockResponse.invalid({
        'email': 'These credentials do not match our records.',
      });
    }
    return MockResponse.ok({
      'token': 'mock.${base64Url.encode(utf8.encode(email))}',
      'user': _user(email),
    });
  }

  /// Any token this backend issued is valid; it carries the email.
  Map<String, Object?>? _userFor(String? token) {
    if (token == null || !token.startsWith('mock.')) return null;
    try {
      return _user(utf8.decode(base64Url.decode(token.substring(5))));
    } on FormatException {
      return null;
    }
  }

  static Map<String, Object?> _user(String email) => {
    'id': email,
    'name': email.split('@').first,
    'email': email,
  };

  MockResponse _push(MockRequest request) {
    final accepted = <String>[];
    final rejected = <String, String>{};
    for (final raw in (request.json['changes'] as List?) ?? const []) {
      final change = (raw as Map).cast<String, Object?>();
      final id = '${change['id']}';
      if (_processed.contains(id)) {
        accepted.add(id);
        continue;
      }
      final entity = change['entity_type'] as String?;
      final entityId = change['entity_id'] as String?;
      if (entity == null || entityId == null) {
        rejected[id] = 'entity_type and entity_id are required';
        continue;
      }
      if (change['operation'] == 'delete') {
        remove(entity, entityId);
      } else {
        final payload = (change['payload'] as Map?)?.cast<String, Object?>();
        put(entity, {...?payload, 'id': entityId});
      }
      accepted.add(id);
      _processed.add(id);
    }
    if (_processed.length > 1000) {
      _processed.removeRange(0, _processed.length - 1000);
    }
    _changed();
    return MockResponse.ok({'accepted': accepted, 'rejected': rejected});
  }

  MockResponse _pull(MockRequest request) {
    final entity = request.query['entity'] ?? '';
    final cursor = int.tryParse(request.query['cursor'] ?? '') ?? 0;
    final limit = int.tryParse(request.query['limit'] ?? '') ?? 200;
    final rows = [
      for (final MapEntry(:key, :value)
          in (_tables[entity] ?? const {}).entries)
        if ((value['seq']! as num) > cursor) (key, value),
    ]..sort((a, b) => (a.$2['seq']! as num).compareTo(b.$2['seq']! as num));
    final page = rows.take(limit).toList();
    return MockResponse.ok({
      'changes': [
        for (final (id, row) in page)
          {'entity_id': id, 'payload': row['payload']},
      ],
      'next_cursor': page.isEmpty ? '$cursor' : '${page.last.$2['seq']}',
      'has_more': rows.length > limit,
    });
  }

  /// `?limit=` turns on cursor paging (`{data, next_cursor}`).
  MockResponse _list(String entity, MockRequest request) {
    final all = records(entity);
    final limit = int.tryParse(request.query['limit'] ?? '');
    if (limit == null) return MockResponse.ok({'data': all});
    final start = int.tryParse(request.query['cursor'] ?? '') ?? 0;
    final end = min(start + limit, all.length);
    return MockResponse.ok({
      'data': all.sublist(min(start, all.length), end),
      'next_cursor': end < all.length ? '$end' : null,
    });
  }

  String _newId() =>
      '${_clock.nowUtc().microsecondsSinceEpoch}-${_random.nextInt(1 << 32)}';
}
