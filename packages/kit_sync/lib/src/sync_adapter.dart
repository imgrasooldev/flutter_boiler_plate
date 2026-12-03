import 'models/transport_models.dart';

/// Applies pulled server changes for one entity type to the local database.
///
/// Each feature that syncs provides one adapter (e.g. `NoteSyncAdapter`).
/// The adapter owns the mapping JSON → table row and asks its
/// `ConflictPolicy` before overwriting anything.
abstract interface class SyncAdapter {
  /// Must match the server resource and `OutboxEntry.entityType`.
  String get entityType;

  /// Called with each pulled page, in order. Should run in one transaction so
  /// a crash mid-page never leaves half a page applied.
  Future<void> applyRemoteChanges(List<RemoteChange> changes);
}
