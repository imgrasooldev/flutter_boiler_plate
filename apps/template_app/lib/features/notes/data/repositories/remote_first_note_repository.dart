import 'package:kit_core/kit_core.dart';

import '../../domain/entities/note.dart';
import '../../domain/entities/note_draft.dart';
import '../../domain/repositories/note_repository.dart';
import '../local/note_local_source.dart';
import '../remote/note_dto.dart';
import '../remote/note_remote_source.dart';

/// Online mode: the server is the source of truth; the local database is a
/// cache so lists open instantly and stay readable without a connection.
///
/// Writes go to the server first and reach the cache only once accepted, so
/// the user never sees a change the server refused.
class RemoteFirstNoteRepository implements NoteRepository {
  new({
    required this._local,
    required this._remote,
    required this._ids,
    required this._clock,
  });

  final NoteLocalSource _local;
  final NoteRemoteSource _remote;
  final IdGenerator _ids;
  final Clock _clock;

  @override
  Stream<List<Note>> watchNotes({String query = ''}) =>
      _local.watchAll(query: query);

  @override
  Future<Result<Note>> getNote(String id) async {
    final cached = await _local.findById(id);
    return cached == null
        ? const Result.err(NotFoundFailure())
        : Result.ok(cached);
  }

  @override
  Future<Result<Note>> saveNote(NoteDraft draft) async {
    if (draft.validate() case final failure?) return Result.err(failure);

    final now = _clock.nowUtc();
    final existing = draft.isNew ? null : await _local.findById(draft.id!);
    final note = NoteDto(
      id: draft.id ?? _ids.newId(),
      title: draft.title.trim(),
      body: draft.body,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    final saved = await _remote.upsert(note);
    return await saved.andThen((dto) async {
      await _local.upsert(dto.toEntity(), version: dto.version);
      return Result.ok(dto.toEntity());
    });
  }

  @override
  Future<Result<void>> deleteNote(String id) async {
    final deleted = await _remote.delete(id);
    return await deleted.andThen((_) async {
      await _local.markDeleted(id, _clock.nowUtc());
      return ok;
    });
  }

  @override
  Future<Result<void>> refresh() async {
    final fetched = await _remote.fetchAll();
    return await fetched.andThen((notes) async {
      await _local.transaction(() async {
        for (final dto in notes) {
          await _local.upsert(
            dto.toEntity(),
            version: dto.version,
            deletedAt: dto.deletedAt,
          );
        }
      });
      return ok;
    });
  }
}
