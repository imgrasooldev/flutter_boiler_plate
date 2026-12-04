import 'dart:async';

import 'package:dio/dio.dart';
import 'package:kit_core/kit_core.dart';

import 'json_envelope.dart';

/// Adds `Authorization: Bearer …` to every request and handles expired
/// sessions:
///
/// 1. A request comes back **401**.
/// 2. If a refresh token is stored and [refreshPath] is set, it is sent to
///    `POST refreshPath {"refresh_token": …}` — **once**, even when ten
///    requests fail together.
/// 3. Success → new tokens are saved and the failed requests are retried
///    transparently. The user never notices.
/// 4. No refresh token (e.g. Laravel Sanctum), or the refresh fails →
///    [onUnauthorized] (the app signs the user out).
///
/// The refresh answer may be `{token | access_token, refresh_token?}`,
/// optionally inside `data`.
class AuthInterceptor extends Interceptor {
  new(
    this._tokens, {
    this.onUnauthorized,
    this.refreshPath,
    this._refreshClient,
    this._retryClient,
  });

  static const _retriedKey = 'kit.auth_retried';

  final TokenStore _tokens;
  final void Function()? onUnauthorized;
  final String? refreshPath;

  /// Plain client (no interceptors) for the refresh call itself.
  final Dio? _refreshClient;

  /// The app's client, to replay the failed request.
  final Dio? _retryClient;

  Future<bool>? _refreshing;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokens.readAccessToken();
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) return handler.next(err);

    final request = err.requestOptions;
    final canRetry =
        refreshPath != null &&
        _refreshClient != null &&
        _retryClient != null &&
        request.extra[_retriedKey] != true;

    if (canRetry && await (_refreshing ??= _refresh())) {
      try {
        request.extra[_retriedKey] = true;
        request.headers['Authorization'] =
            'Bearer ${await _tokens.readAccessToken()}';
        // A multipart body can be sent only once; send a fresh copy.
        if (request.data case final FormData form) request.data = form.clone();
        return handler.resolve(await _retryClient.fetch<Object?>(request));
      } on DioException catch (retryError) {
        return handler.next(retryError);
      }
    }

    onUnauthorized?.call();
    handler.next(err);
  }

  /// One refresh for every request that failed at the same time.
  Future<bool> _refresh() async {
    try {
      final refreshToken = await _tokens.readRefreshToken();
      if (refreshToken == null) return false;
      final response = await _refreshClient!.post<Object?>(
        refreshPath!,
        data: {'refresh_token': refreshToken},
      );
      final body = unwrapObject(response.data);
      final access = body['token'] ?? body['access_token'];
      if (access is! String) return false;
      await _tokens.writeAccessToken(access);
      if (body['refresh_token'] case final String rotated) {
        await _tokens.writeRefreshToken(rotated);
      }
      return true;
    } on Object {
      return false;
    } finally {
      // Let the next expiry (much later) refresh again.
      unawaited(Future<void>(() => _refreshing = null));
    }
  }
}
