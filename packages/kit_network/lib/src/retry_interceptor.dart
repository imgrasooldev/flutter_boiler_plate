import 'dart:async';

import 'package:dio/dio.dart';

/// Retries safe reads (GET / HEAD) that failed for a passing reason:
/// timeouts, a dropped connection, or a gateway answering 502 / 503 / 504.
///
/// Writes (POST, PUT, PATCH, DELETE) are never repeated here — a second
/// POST could create a second order. Offline-first writes go through the
/// outbox instead, which retries them safely with idempotency keys.
class RetryInterceptor extends Interceptor {
  /// [delays] is the wait before each extra attempt; its length is the
  /// number of retries. Pass `const []` to switch retries off.
  new(
    this._dio, {
    this.delays = const [Duration(milliseconds: 400), Duration(seconds: 1)],
    Future<void> Function(Duration delay)? wait,
  }) : _wait = wait ?? Future.delayed;

  static const _attemptKey = 'kit.retry_attempt';
  static const _retryable = {'GET', 'HEAD'};

  final Dio _dio;
  final List<Duration> delays;
  final Future<void> Function(Duration delay) _wait;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final attempt = (request.extra[_attemptKey] as int?) ?? 0;
    if (attempt >= delays.length || !_shouldRetry(err)) {
      return handler.next(err);
    }

    await _wait(delays[attempt]);
    request.extra[_attemptKey] = attempt + 1;
    try {
      handler.resolve(await _dio.fetch<Object?>(request));
    } on DioException catch (next) {
      handler.next(next);
    }
  }

  bool _shouldRetry(DioException err) {
    if (!_retryable.contains(err.requestOptions.method.toUpperCase())) {
      return false;
    }
    return switch (err.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => true,
      DioExceptionType.badResponse => const {
        502,
        503,
        504,
      }.contains(err.response?.statusCode),
      _ => false,
    };
  }
}

/// Adds headers that can change while the app runs (the chosen language,
/// app version, tenant id…) to every request.
///
/// ```dart
/// HeadersInterceptor(() => {'Accept-Language': currentLanguageTag()})
/// ```
class HeadersInterceptor extends Interceptor {
  const new(this._headers);

  final Map<String, String> Function() _headers;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers.addAll(_headers());
    handler.next(options);
  }
}
