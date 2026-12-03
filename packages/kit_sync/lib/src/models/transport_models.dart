import 'package:meta/meta.dart';

import 'outbox_entry.dart';
import 'record_meta.dart';

/// The server's answer to a push.
@immutable
class PushResponse {
  const new({required this.accepted, this.rejected = const {}});

  /// Outbox entry ids the server stored (or had already stored).
  final Set<String> accepted;

  /// Outbox entry id → reason, for entries the server refused permanently
  /// (validation error, forbidden). These are not retried.
  final Map<String, String> rejected;
}

/// A change made on the server, received during a pull.
@immutable
class RemoteChange {
  const new({
    required this.entityId,
    required this.operation,
    required this.payload,
    required this.meta,
  });

  factory fromJson(Map<String, Object?> json) {
    final payload = (json['payload'] as Map?)?.cast<String, Object?>() ?? {};
    final meta = RecordMeta.fromJson(payload);
    return RemoteChange(
      entityId: json['entity_id']! as String,
      operation: meta.isDeleted ? SyncOperation.delete : SyncOperation.upsert,
      payload: payload,
      meta: meta,
    );
  }

  final String entityId;
  final SyncOperation operation;
  final Map<String, Object?> payload;
  final RecordMeta meta;
}

/// One page of server changes after a cursor.
@immutable
class PullPage {
  const new({required this.changes, this.nextCursor, this.hasMore = false});

  final List<RemoteChange> changes;

  /// Opaque position to resume from. Store it only after [changes] are applied.
  final String? nextCursor;
  final bool hasMore;
}
