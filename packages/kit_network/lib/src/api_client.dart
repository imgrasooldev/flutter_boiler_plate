import 'package:dio/dio.dart';
import 'package:kit_core/kit_core.dart';

import 'auth_interceptor.dart';
import 'map_dio_error.dart';
import 'retry_interceptor.dart';
import 'upload_file.dart';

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
  /// With a [refreshPath] (JWT backends), an expired access token is renewed
  /// with the stored refresh token and the request retried — see
  /// `AuthInterceptor`. Leave it `null` for backends without refresh tokens.
  ///
  /// [headers] is read before every request — use it for values that change
  /// at runtime, such as `Accept-Language`. Safe reads (GET / HEAD) that hit
  /// a timeout or a 502–504 are retried after each of [retryDelays]; writes
  /// never are.
  ///
  /// Tests pass an [httpAdapter] that answers from a script, so the whole
  /// stack (interceptors, error mapping) runs without a network.
  factory create({
    required String baseUrl,
    required TokenStore tokens,
    void Function()? onUnauthorized,
    String? refreshPath,
    Map<String, String> Function()? headers,
    List<Duration> retryDelays = const [
      Duration(milliseconds: 400),
      Duration(seconds: 1),
    ],
    Duration timeout = const Duration(seconds: 20),
    List<Interceptor> extraInterceptors = const [],
    HttpClientAdapter? httpAdapter,
  }) {
    final options = BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: timeout,
      receiveTimeout: timeout,
      sendTimeout: timeout,
      headers: {'Accept': 'application/json'},
      contentType: Headers.jsonContentType,
    );
    final dio = Dio(options);
    final refreshClient = Dio(options);
    if (httpAdapter != null) {
      dio.httpClientAdapter = httpAdapter;
      refreshClient.httpClientAdapter = httpAdapter;
    }
    dio.interceptors.addAll([
      if (headers != null) HeadersInterceptor(headers),
      AuthInterceptor(
        tokens,
        onUnauthorized: onUnauthorized,
        refreshPath: refreshPath,
        refreshClient: refreshClient,
        retryClient: dio,
      ),
      RetryInterceptor(dio, delays: retryDelays),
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

  Future<Result<T>> patch<T>(
    String path, {
    required JsonDecoder<T> decode,
    Object? body,
    CancelToken? cancelToken,
  }) => _send(
    () => _dio.patch<Object?>(path, data: body, cancelToken: cancelToken),
    decode,
  );

  /// Multipart upload (photos, documents) with progress:
  ///
  /// ```dart
  /// await api.upload(
  ///   '/v1/me/avatar',
  ///   files: [UploadFile.bytes('avatar', bytes, filename: 'me.jpg')],
  ///   onProgress: (sent, total) => progress.value = sent / total,
  ///   decode: UserDto.fromJson,
  /// );
  /// ```
  ///
  /// [fields] are sent as ordinary form fields next to the files. Laravel,
  /// FastAPI (`UploadFile`) and Django (`request.FILES`) all read this format.
  Future<Result<T>> upload<T>(
    String path, {
    required List<UploadFile> files,
    required JsonDecoder<T> decode,
    Map<String, Object?> fields = const {},
    void Function(int sent, int total)? onProgress,
    String method = 'POST',
    CancelToken? cancelToken,
  }) => _send(() async {
    final form = FormData.fromMap({
      for (final MapEntry(:key, :value) in fields.entries) key: ?value,
    });
    for (final file in files) {
      form.files.add(MapEntry(file.field, await file.toMultipart()));
    }
    return await _dio.request<Object?>(
      path,
      data: form,
      options: Options(method: method),
      onSendProgress: onProgress,
      cancelToken: cancelToken,
    );
  }, decode);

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
