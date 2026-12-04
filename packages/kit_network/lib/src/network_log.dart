import 'dart:async';
import 'dart:collection';

import 'package:dio/dio.dart';
import 'package:kit_core/kit_core.dart';

/// One finished request, as shown in a debug menu. Bodies and headers are
/// never kept — they may hold tokens or personal data.
class NetworkLogEntry {
  const new({
    required this.method,
    required this.url,
    required this.startedAt,
    required this.duration,
    this.status,
    this.error,
  });

  final String method;

  /// Path and query, without the base URL's host.
  final String url;
  final DateTime startedAt;
  final Duration duration;

  /// HTTP status, `null` when no answer came (timeout, no connection).
  final int? status;

  /// Short reason when the request failed.
  final String? error;

  bool get isSuccess => status != null && status! < 400;
}

/// The last [capacity] requests, newest first. Only wired in non-production
/// builds (see the debug module).
class NetworkLog {
  new({this.capacity = 100});

  final int capacity;
  final _entries = ListQueue<NetworkLogEntry>();
  final _changes = StreamController<List<NetworkLogEntry>>.broadcast();

  List<NetworkLogEntry> get entries => List.unmodifiable(_entries);

  /// [entries] now and after every new request.
  Stream<List<NetworkLogEntry>> watch() async* {
    yield entries;
    yield* _changes.stream;
  }

  void add(NetworkLogEntry entry) {
    _entries.addFirst(entry);
    while (_entries.length > capacity) {
      _entries.removeLast();
    }
    _changes.add(entries);
  }

  void clear() {
    _entries.clear();
    _changes.add(entries);
  }

  Future<void> dispose() => _changes.close();
}

/// Records every request into a [NetworkLog]. Add it last, so it sees what
/// the app finally got after refreshes and retries.
class NetworkLogInterceptor extends Interceptor {
  new(this._log, {this._clock = const SystemClock()});

  final NetworkLog _log;
  final Clock _clock;

  static const _startKey = 'kit.log_started';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startKey] = _clock.nowUtc();
    handler.next(options);
  }

  @override
  void onResponse(
    Response<Object?> response,
    ResponseInterceptorHandler handler,
  ) {
    _record(response.requestOptions, status: response.statusCode);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _record(
      err.requestOptions,
      status: err.response?.statusCode,
      error: err.response == null ? err.type.name : null,
    );
    handler.next(err);
  }

  void _record(RequestOptions options, {int? status, String? error}) {
    final now = _clock.nowUtc();
    final started = options.extra[_startKey] as DateTime? ?? now;
    final uri = options.uri;
    _log.add(
      NetworkLogEntry(
        method: options.method.toUpperCase(),
        url: uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path,
        startedAt: started,
        duration: now.difference(started),
        status: status,
        error: error,
      ),
    );
  }
}
