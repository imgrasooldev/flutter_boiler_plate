import 'package:meta/meta.dart';

/// What happened to a record locally.
enum SyncOperation { upsert, delete }

/// One local change waiting to be pushed to the server.
///
/// [id] doubles as the idempotency key: if a push is retried after a timeout,
/// the server recognises the same id and does not apply the change twice.
@immutable
class OutboxEntry {
  const new({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.payload,
    required this.createdAt,
    this.attempts = 0,
    this.nextAttemptAt,
    this.lastError,
  });

  final String id;

  /// e.g. `notes`. Matches `SyncAdapter.entityType` and the server resource.
  final String entityType;
  final String entityId;
  final SyncOperation operation;

  /// The record as JSON (empty for deletes).
  final Map<String, Object?> payload;
  final DateTime createdAt;

  final int attempts;
  final DateTime? nextAttemptAt;
  final String? lastError;

  bool isDue(DateTime now) =>
      nextAttemptAt == null || !nextAttemptAt!.isAfter(now);

  OutboxEntry failed({required String error, required DateTime retryAt}) =>
      OutboxEntry(
        id: id,
        entityType: entityType,
        entityId: entityId,
        operation: operation,
        payload: payload,
        createdAt: createdAt,
        attempts: attempts + 1,
        nextAttemptAt: retryAt,
        lastError: error,
      );

  Map<String, Object?> toJson() => {
    'id': id,
    'entity_type': entityType,
    'entity_id': entityId,
    'operation': operation.name,
    'payload': payload,
    'created_at': createdAt.toUtc().toIso8601String(),
  };

  @override
  String toString() => 'OutboxEntry($entityType/$entityId ${operation.name})';
}
