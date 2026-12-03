import 'package:dio/dio.dart';
import 'package:kit_core/kit_core.dart';

/// Adds `Authorization: Bearer …` to every request and reports expired
/// sessions through [onUnauthorized] (e.g. to send the user to sign-in).
class AuthInterceptor extends Interceptor {
  new(this._tokens, {this.onUnauthorized});

  final TokenStore _tokens;
  final void Function()? onUnauthorized;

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
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) onUnauthorized?.call();
    handler.next(err);
  }
}
