import 'package:dio/dio.dart';
import 'package:kit_core/kit_core.dart';

import 'auth_interceptor.dart';
import 'map_dio_error.dart';

/// Turns a decoded JSON body into a typed value.
typedef JsonDecoder<T> = T Function(Object? json);

/// Thin, typed wrapper around Dio.
///
/// ```dart
/// final result = await api.get('/v1/notes', decode: NoteDto.listFromJson);
/// ```
class ApiClient {
  new(this._dio);

  /// Production setup: base URL, timeouts, JSON headers and bearer token.
  ///
  /// Tests pass an [httpAdapter] that answers from a script, so the whole
  /// stack (interceptors, error mapping) runs without a network.
  factory create({
    required String baseUrl,
    required TokenStore tokens,
    void Function()? onUnauthorized,
    Duration timeout = const Duration(seconds: 20),
    List<Interceptor> extraInterceptors = const [],
    HttpClientAdapter? httpAdapter,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: timeout,
        receiveTimeout: timeout,
        sendTimeout: timeout,
        headers: {'Accept': 'application/json'},
        contentType: Headers.jsonContentType,
      ),
    );
    if (httpAdapter != null) dio.httpClientAdapter = httpAdapter;
    dio.interceptors.addAll([
      AuthInterceptor(tokens, onUnauthorized: onUnauthorized),
      ...extraInterceptors,
    ]);
    return ApiClient(dio);
  }

  final Dio _dio;

  Future<Result<T>> get<T>(
    String path, {
    required JsonDecoder<T> decode,
    Map<String, Object?>? query,
    CancelToken? cancelToken,
  }) => _send(
    () => _dio.get<Object?>(
      path,
      queryParameters: query,
      cancelToken: cancelToken,
    ),
    decode,
  );

  Future<Result<T>> post<T>(
    String path, {
    required JsonDecoder<T> decode,
    Object? body,
    CancelToken? cancelToken,
  }) => _send(
    () => _dio.post<Object?>(path, data: body, cancelToken: cancelToken),
    decode,
  );

  Future<Result<T>> put<T>(
    String path, {
    required JsonDecoder<T> decode,
    Object? body,
    CancelToken? cancelToken,
  }) => _send(
    () => _dio.put<Object?>(path, data: body, cancelToken: cancelToken),
    decode,
  );

  Future<Result<void>> delete(String path, {CancelToken? cancelToken}) =>
      _send(() => _dio.delete<Object?>(path, cancelToken: cancelToken), (_) {});

  Future<Result<T>> _send<T>(
    Future<Response<Object?>> Function() request,
    JsonDecoder<T> decode,
  ) => guard(() async {
    final response = await request();
    return decode(response.data);
  }, onError: mapDioError);
}
