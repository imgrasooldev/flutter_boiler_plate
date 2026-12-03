import 'package:kit_core/kit_core.dart';

/// Reads one page from the shapes common backends return:
///
/// | Backend                        | Body                                                 |
/// |--------------------------------|------------------------------------------------------|
/// | Laravel `cursorPaginate`       | `{"data": [...], "next_cursor": "…"}` (or in `meta`) |
/// | FastAPI / generic              | `{"items": [...], "next_cursor": "…"}`               |
/// | Django REST cursor pagination  | `{"results": [...], "next": "https://…?cursor=…"}`   |
/// | Bare list                      | `[...]` (single page)                                |
///
/// ```dart
/// api.get('/v1/orders', query: {'cursor': ?cursor}, decode: (json) => readPage(json, Order.fromJson));
/// ```
PageResult<T> readPage<T>(
  Object? json,
  T Function(Map<String, Object?> json) item,
) {
  List<T> items(Object? list) => [
    for (final e in (list ?? const <Object?>[]) as List<Object?>)
      item((e! as Map<Object?, Object?>).cast()),
  ];

  if (json is List) return PageResult(items(json));
  final body = (json! as Map<Object?, Object?>).cast<String, Object?>();
  final list = body['data'] ?? body['items'] ?? body['results'];
  final meta = body['meta'] is Map
      ? (body['meta']! as Map<Object?, Object?>).cast<String, Object?>()
      : const <String, Object?>{};

  final cursor = body['next_cursor'] ?? meta['next_cursor'];
  if (cursor != null) return PageResult(items(list), nextCursor: '$cursor');

  // A "next" link: keep only its cursor (or page) parameter.
  if (body['next'] case final String next) {
    final query = Uri.parse(next).queryParameters;
    return PageResult(
      items(list),
      nextCursor: query['cursor'] ?? query['page'] ?? next,
    );
  }
  return PageResult(items(list));
}
