import '../models/outbox_entry.dart';

/// Durable queue of local changes. Must survive app restarts, so production
/// implementations live in the database (see `kit_data`'s `DriftOutboxStore`).
abstract interface class OutboxStore {
  /// Adds a change. Call it in the same transaction as the local write.
  Future<void> enqueue(OutboxEntry entry);

  /// Entries whose retry time has come, oldest first.
  Future<List<OutboxEntry>> due({required DateTime now, int limit = 100});

  /// Whether a record still has changes the server has not accepted.
  /// Conflict policies use this to avoid overwriting unsynced edits.
  Future<bool> hasPending(String entityType, String entityId);

  Future<void> remove(Iterable<String> ids);

  Future<void> markFailed(
    String id, {
    required String error,
    required DateTime retryAt,
  });

  /// Number of waiting entries; emits on every change.
  Stream<int> watchPendingCount();
}

/// Remembers how far each entity type has been pulled.
abstract interface class SyncCursorStore {
  Future<String?> read(String entityType);
  Future<void> write(String entityType, String cursor);
}
