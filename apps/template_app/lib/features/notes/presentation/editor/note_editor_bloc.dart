import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';

import '../../domain/entities/note_draft.dart';
import '../../domain/repositories/note_repository.dart';

part 'note_editor_event.dart';
part 'note_editor_state.dart';

/// Create / edit / delete one note.
///
/// A Bloc (not a Cubit) because the events need different concurrency:
/// typing is processed in order, while save and delete use `droppable()` —
/// tapping "Save" five times saves exactly once.
class NoteEditorBloc extends Bloc<NoteEditorEvent, NoteEditorState> {
  /// [onSaved] runs after every successful save — the app uses it to ask
  /// for a store rating at a happy moment (review module).
  new(this._repository, {this.onSaved}) : super(const NoteEditorState()) {
    on<NoteEditorStarted>(_onStarted);
    on<NoteEditorTitleChanged>(_onTitleChanged);
    on<NoteEditorBodyChanged>(_onBodyChanged);
    on<NoteEditorSaved>(_onSaved, transformer: droppable());
    on<NoteEditorDeleted>(_onDeleted, transformer: droppable());
  }

  final NoteRepository _repository;
  final Future<void> Function()? onSaved;

  Future<void> _onStarted(
    NoteEditorStarted event,
    Emitter<NoteEditorState> emit,
  ) async {
    final id = event.noteId;
    if (id == null) {
      emit(state.copyWith(status: NoteEditorStatus.editing));
      return;
    }

    final result = await _repository.getNote(id);
    switch (result) {
      case Ok(value: final note):
        emit(
          state.copyWith(
            status: NoteEditorStatus.editing,
            noteId: note.id,
            title: note.title,
            body: note.body,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(status: NoteEditorStatus.editing, failure: failure),
        );
    }
  }

  void _onTitleChanged(
    NoteEditorTitleChanged event,
    Emitter<NoteEditorState> emit,
  ) {
    // Typing clears the title error; it is re-checked on save.
    final errors = Map.of(state.fieldErrors)..remove('title');
    emit(state.copyWith(title: event.title, fieldErrors: errors));
  }

  void _onBodyChanged(
    NoteEditorBodyChanged event,
    Emitter<NoteEditorState> emit,
  ) => emit(state.copyWith(body: event.body));

  Future<void> _onSaved(
    NoteEditorSaved event,
    Emitter<NoteEditorState> emit,
  ) async {
    emit(
      state.copyWith(status: NoteEditorStatus.saving, fieldErrors: const {}),
    );

    final result = await _repository.saveNote(state.draft);
    switch (result) {
      case Ok(value: final note):
        emit(state.copyWith(status: NoteEditorStatus.saved, noteId: note.id));
        await onSaved?.call();
      case Err(failure: ValidationFailure(:final fieldErrors)):
        emit(
          state.copyWith(
            status: NoteEditorStatus.editing,
            fieldErrors: fieldErrors,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(status: NoteEditorStatus.editing, failure: failure),
        );
    }
  }

  Future<void> _onDeleted(
    NoteEditorDeleted event,
    Emitter<NoteEditorState> emit,
  ) async {
    final id = state.noteId;
    if (id == null) return;

    emit(state.copyWith(status: NoteEditorStatus.saving));
    final result = await _repository.deleteNote(id);
    emit(
      state.copyWith(
        status: result.isOk
            ? NoteEditorStatus.deleted
            : NoteEditorStatus.editing,
        failure: result.failureOrNull,
      ),
    );
  }
}
