import 'package:kit_sync/kit_sync.dart';

import '../local/note_local_source.dart';
import '../remote/note_dto.dart';

/// Applies notes pulled from the server (hybrid mode).
///
/// Uses [ClientWinsWhilePending] by default: a note edited on this device and
/// not yet pushed is never overwritten by an older server copy.
class NoteSyncAdapter implements SyncAdapter {
  new({
    required this._local,
    required this._outbox,
    this.policy = const ClientWinsWhilePending(),
  });

  final NoteLocalSource _local;
  final OutboxStore _outbox;
  final ConflictPolicy policy;

  @override
  String get entityType => NoteDto.entityType;

  @override
  Future<void> applyRemoteChanges(List<RemoteChange> changes) =>
      _local.transaction(() async {
        for (final change in changes) {
          final apply = policy.shouldApplyRemote(
            local: await _local.metaOf(change.entityId),
            remote: change.meta,
            localHasPendingChanges: await _outbox.hasPending(
              entityType,
              change.entityId,
            ),
          );
          if (!apply) continue;

          final note = NoteDto.fromJson(change.payload);
          await _local.upsert(
            note.toEntity(),
            version: note.version,
            deletedAt: note.deletedAt,
          );
        }
      });
}
