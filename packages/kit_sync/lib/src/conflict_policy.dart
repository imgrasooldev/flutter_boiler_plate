import 'models/record_meta.dart';

/// Decides what happens when a pulled server change meets a local record.
///
/// Pick one per entity. Wrong choices silently lose user data, so the
/// default ([ClientWinsWhilePending]) never overwrites unsynced local edits.
abstract interface class ConflictPolicy {
  /// Returns `true` when the [remote] version should replace the local one.
  ///
  /// [local] is `null` when the record does not exist on this device yet.
  /// [localHasPendingChanges] is `true` while an outbox entry for the record
  /// has not been accepted by the server.
  bool shouldApplyRemote({
    required RecordMeta? local,
    required RecordMeta remote,
    required bool localHasPendingChanges,
  });
}

/// The server is always right. Good for reference data the user cannot edit
/// (price lists, categories managed by an admin).
class ServerWins implements ConflictPolicy {
  const new();

  @override
  bool shouldApplyRemote({
    required RecordMeta? local,
    required RecordMeta remote,
    required bool localHasPendingChanges,
  }) => true;
}

/// Unsynced local edits are kept; once pushed, the server version is taken.
/// The safe default for user-owned records (notes, expenses, orders).
class ClientWinsWhilePending implements ConflictPolicy {
  const new();

  @override
  bool shouldApplyRemote({
    required RecordMeta? local,
    required RecordMeta remote,
    required bool localHasPendingChanges,
  }) => !localHasPendingChanges;
}

/// The newest `updatedAt` wins. Simple, but depends on device clocks being
/// roughly right — use it for low-stakes data such as preferences.
class LastWriteWins implements ConflictPolicy {
  const new();

  @override
  bool shouldApplyRemote({
    required RecordMeta? local,
    required RecordMeta remote,
    required bool localHasPendingChanges,
  }) => local == null || remote.updatedAt.isAfter(local.updatedAt);
}
