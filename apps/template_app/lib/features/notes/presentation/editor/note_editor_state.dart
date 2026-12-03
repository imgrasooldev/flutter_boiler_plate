part of 'note_editor_bloc.dart';

enum NoteEditorStatus {
  loading,
  editing,
  saving,

  /// Finished — the page listens for these two and closes itself.
  saved,
  deleted,
}

class NoteEditorState extends Equatable {
  const new({
    this.status = NoteEditorStatus.loading,
    this.noteId,
    this.title = '',
    this.body = '',
    this.fieldErrors = const {},
    this.failure,
  });

  final NoteEditorStatus status;
  final String? noteId;
  final String title;
  final String body;

  /// Field name → error code from `NoteDraft` (e.g. `title_required`).
  final Map<String, String> fieldErrors;
  final Failure? failure;

  bool get isNew => noteId == null;
  bool get isBusy =>
      status == NoteEditorStatus.loading || status == NoteEditorStatus.saving;

  NoteDraft get draft => NoteDraft(id: noteId, title: title, body: body);

  NoteEditorState copyWith({
    NoteEditorStatus? status,
    String? noteId,
    String? title,
    String? body,
    Map<String, String>? fieldErrors,
    Failure? failure,
  }) => NoteEditorState(
    status: status ?? this.status,
    noteId: noteId ?? this.noteId,
    title: title ?? this.title,
    body: body ?? this.body,
    fieldErrors: fieldErrors ?? this.fieldErrors,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    status,
    noteId,
    title,
    body,
    fieldErrors,
    failure,
  ];
}
