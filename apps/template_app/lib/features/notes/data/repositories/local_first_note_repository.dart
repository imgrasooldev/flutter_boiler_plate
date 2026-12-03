import 'package:kit_core/kit_core.dart';
import 'package:kit_sync/kit_sync.dart';

import '../../domain/entities/note.dart';
import '../../domain/entities/note_draft.dart';
import '../../domain/repositories/note_repository.dart';
import '../local/note_local_source.dart';
import '../remote/note_dto.dart';

/// Offline and hybrid modes: the device database is the source of truth.
///
/// Every write is saved locally *and* handed to the [ChangeRecorder] in one
/// transaction. Offline apps get a recorder that does nothing; hybrid apps
/// get one that fills the sync outbox. Same code, two behaviours.
class LocalFirstNoteRepository implements NoteRepository {
  new({
    required this._local,
    required this._changes,
    required this._ids,
    required this._clock,
    this._sync,
  });

  final NoteLocalSource _local;
  final ChangeRecorder _changes;
  final IdGenerator _ids;
  final Clock _clock;
  final SyncRequester? _sync;

  @override
  Stream<List<Note>> watchNotes({String query = ''}) =>
      _local.watchAll(query: query);

  @override
  Future<Result<Note>> getNote(String id) async {
    final found = await _storage(() => _local.findById(id));
    return switch (found) {
      Ok(value: final note?) => Result.ok(note),
      Ok() => const Result.err(NotFoundFailure()),
      Err(:final failure) => Result.err(failure),
    };
  }

  @override
  Future<Result<Note>> saveNote(NoteDraft draft) async {
    if (draft.validate() case final failure?) return Result.err(failure);

    final result = await _storage(() async {
      final now = _clock.nowUtc();
      final existing = draft.isNew ? null : await _local.findById(draft.id!);
      final note =
          existing?.copyWith(
            title: draft.title.trim(),
            body: draft.body,
            updatedAt: now,
          ) ??
          Note(
            id: draft.id ?? _ids.newId(),
            title: draft.title.trim(),
            body: draft.body,
            createdAt: now,
            updatedAt: now,
          );

      await _local.transaction(() async {
        await _local.upsert(note);
        await _changes.record(
          entityType: NoteDto.entityType,
          entityId: note.id,
          operation: SyncOperation.upsert,
          payload: NoteDto.fromEntity(note).toJson(),
        );
      });
      return note;
    });

    if (result.isOk) _sync?.requestSync();
    return result;
  }

  @override
  Future<Result<void>> deleteNote(String id) async {
    final result = await _storage(() async {
      final note = await _local.findById(id);
      if (note == null) return;
      final now = _clock.nowUtc();

      await _local.transaction(() async {
        await _local.markDeleted(id, now);
        await _changes.record(
          entityType: NoteDto.entityType,
          entityId: id,
          operation: SyncOperation.delete,
          payload: NoteDto.fromEntity(
            note.copyWith(updatedAt: now),
            deletedAt: now,
          ).toJson(),
        );
      });
    });

    if (result.isOk) _sync?.requestSync();
    return result;
  }

  @override
  Future<Result<void>> refresh() async {
    _sync?.requestSync();
    return ok;
  }

  /// Database errors become a [StorageFailure], never a raw exception.
  Future<Result<T>> _storage<T>(Future<T> Function() action) => guard(
    action,
    onError: (error, stackTrace) =>
        StorageFailure(cause: error, stackTrace: stackTrace),
  );
}
