/// Strips the common `{"data": …}` envelope (Laravel resources, JSON:API,
/// many Express / FastAPI apps) and returns the payload. A body without an
/// envelope is returned as-is, so the same client works with any backend.
Object? unwrapData(Object? json) =>
    json is Map && json.containsKey('data') && json.length <= 3
    ? json['data']
    : json;

/// [unwrapData], then as a JSON object.
Map<String, Object?> unwrapObject(Object? json) =>
    (unwrapData(json)! as Map).cast<String, Object?>();
