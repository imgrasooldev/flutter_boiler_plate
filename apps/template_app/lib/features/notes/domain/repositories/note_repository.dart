import 'package:kit_core/kit_core.dart';

import '../entities/note.dart';
import '../entities/note_draft.dart';

/// Everything the notes UI may do with notes — and nothing about *how*.
///
/// Three implementations exist, one per `DataMode`; the UI never knows which
/// one it got:
///
/// | Mode    | Implementation                                     |
/// |---------|----------------------------------------------------|
/// | offline | `LocalFirstNoteRepository` + `ChangeRecorder.none` |
/// | hybrid  | `LocalFirstNoteRepository` + outbox recorder       |
/// | online  | `RemoteFirstNoteRepository`                        |
abstract interface class NoteRepository {
  /// Live list, newest first. Re-emits whenever notes change — from this
  /// screen, another screen, or a background sync.
  Stream<List<Note>> watchNotes({String query = ''});

  Future<Result<Note>> getNote(String id);

  /// Creates the note when `draft.id` is null, otherwise updates it.
  Future<Result<Note>> saveNote(NoteDraft draft);

  Future<Result<void>> deleteNote(String id);

  /// Pulls fresh data from the server. A no-op in offline mode.
  Future<Result<void>> refresh();
}
