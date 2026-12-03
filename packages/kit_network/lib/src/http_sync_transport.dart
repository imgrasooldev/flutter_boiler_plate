import 'package:kit_core/kit_core.dart';
import 'package:kit_sync/kit_sync.dart';

import 'api_client.dart';

/// [SyncTransport] over HTTP, following `docs/sync-protocol.md`:
///
/// * `POST /v1/sync/push`  `{changes: [...]}` → `{accepted: [ids], rejected: {id: reason}}`
/// * `GET  /v1/sync/pull?entity=notes&cursor=…&limit=…`
///   → `{changes: [...], next_cursor: "…", has_more: bool}`
class HttpSyncTransport implements SyncTransport {
  const new(this._api, {this.basePath = '/v1/sync'});

  final ApiClient _api;
  final String basePath;

  @override
  Future<Result<PushResponse>> push(List<OutboxEntry> entries) => _api.post(
    '$basePath/push',
    body: {
      'changes': [for (final entry in entries) entry.toJson()],
    },
    decode: (json) {
      final map = json! as Map<String, Object?>;
      return PushResponse(
        accepted: {for (final id in map['accepted']! as List) id as String},
        rejected: {
          for (final MapEntry(:key, :value)
              in ((map['rejected'] as Map?) ?? const {}).entries)
            '$key': '$value',
        },
      );
    },
  );

  @override
  Future<Result<PullPage>> pull({
    required String entityType,
    String? cursor,
    int limit = 200,
  }) => _api.get(
    '$basePath/pull',
    query: {'entity': entityType, 'cursor': ?cursor, 'limit': limit},
    decode: (json) {
      final map = json! as Map<String, Object?>;
      return PullPage(
        changes: [
          for (final change in map['changes']! as List)
            RemoteChange.fromJson((change as Map).cast<String, Object?>()),
        ],
        nextCursor: map['next_cursor'] as String?,
        hasMore: map['has_more'] as bool? ?? false,
      );
    },
  );
}
