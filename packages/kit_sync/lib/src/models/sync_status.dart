import 'package:kit_core/kit_core.dart';
import 'package:meta/meta.dart';

enum SyncPhase { idle, syncing, failed }

/// What the UI needs to show a sync indicator: is it running, how much is
/// waiting, when did it last succeed, and what went wrong.
@immutable
class SyncStatus {
  const new({
    this.phase = SyncPhase.idle,
    this.pendingCount = 0,
    this.lastSyncedAt,
    this.lastFailure,
  });

  final SyncPhase phase;
  final int pendingCount;
  final DateTime? lastSyncedAt;
  final Failure? lastFailure;

  bool get isSyncing => phase == SyncPhase.syncing;
  bool get hasPendingChanges => pendingCount > 0;

  SyncStatus copyWith({
    SyncPhase? phase,
    int? pendingCount,
    DateTime? lastSyncedAt,
    Failure? lastFailure,
    bool clearFailure = false,
  }) => SyncStatus(
    phase: phase ?? this.phase,
    pendingCount: pendingCount ?? this.pendingCount,
    lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    lastFailure: clearFailure ? null : lastFailure ?? this.lastFailure,
  );

  @override
  bool operator ==(Object other) =>
      other is SyncStatus &&
      other.phase == phase &&
      other.pendingCount == pendingCount &&
      other.lastSyncedAt == lastSyncedAt &&
      other.lastFailure == lastFailure;

  @override
  int get hashCode =>
      Object.hash(phase, pendingCount, lastSyncedAt, lastFailure);

  @override
  String toString() =>
      'SyncStatus(${phase.name}, pending: $pendingCount, last: $lastSyncedAt)';
}
