part of 'note_editor_bloc.dart';

/// Everything the user can do in the editor.
sealed class NoteEditorEvent {
  const new();
}

/// Screen opened. [noteId] is null for a new note.
final class NoteEditorStarted extends NoteEditorEvent {
  const new(this.noteId);
  final String? noteId;
}

final class NoteEditorTitleChanged extends NoteEditorEvent {
  const new(this.title);
  final String title;
}

final class NoteEditorBodyChanged extends NoteEditorEvent {
  const new(this.body);
  final String body;
}

final class NoteEditorSaved extends NoteEditorEvent {
  const new();
}

final class NoteEditorDeleted extends NoteEditorEvent {
  const new();
}
