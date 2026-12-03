import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template_app/features/notes/domain/entities/note.dart';
import 'package:template_app/features/notes/domain/entities/note_draft.dart';
import 'package:template_app/features/notes/domain/repositories/note_repository.dart';
import 'package:template_app/features/notes/presentation/editor/note_editor_bloc.dart';

class MockNoteRepository extends Mock implements NoteRepository;

final note = Note(
  id: 'n1',
  title: 'Hello',
  body: 'World',
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
);

void main() {
  late MockNoteRepository repository;

  setUpAll(() => registerFallbackValue(const NoteDraft(title: '', body: '')));
  setUp(() => repository = MockNoteRepository());

  blocTest<NoteEditorBloc, NoteEditorState>(
    'loads an existing note',
    setUp: () =>
        when(() => repository.getNote('n1'))
            .thenAnswer((_) async => Result.ok(note)),
    build: () => NoteEditorBloc(repository),
    act: (bloc) => bloc.add(const NoteEditorStarted('n1')),
    expect: () => [
      const NoteEditorState(
        status: NoteEditorStatus.editing,
        noteId: 'n1',
        title: 'Hello',
        body: 'World',
      ),
    ],
  );

  blocTest<NoteEditorBloc, NoteEditorState>(
    'shows field errors when validation fails',
    setUp: () => when(() => repository.saveNote(any())).thenAnswer(
      (_) async => const Result.err(
        ValidationFailure(fieldErrors: {'title': NoteDraft.titleRequired}),
      ),
    ),
    build: () => NoteEditorBloc(repository),
    seed: () => const NoteEditorState(status: NoteEditorStatus.editing),
    act: (bloc) => bloc.add(const NoteEditorSaved()),
    expect: () => [
      const NoteEditorState(status: NoteEditorStatus.saving),
      const NoteEditorState(
        status: NoteEditorStatus.editing,
        fieldErrors: {'title': NoteDraft.titleRequired},
      ),
    ],
  );

  blocTest<NoteEditorBloc, NoteEditorState>(
    'tapping save repeatedly saves only once (droppable)',
    setUp: () {
      final pending = Completer<Result<Note>>();
      when(() => repository.saveNote(any())).thenAnswer((_) => pending.future);
      Future<void>.delayed(
        const Duration(milliseconds: 10),
        () => pending.complete(Result.ok(note)),
      );
    },
    build: () => NoteEditorBloc(repository),
    seed: () =>
        const NoteEditorState(status: NoteEditorStatus.editing, title: 'Hello'),
    act: (bloc) => bloc
      ..add(const NoteEditorSaved())
      ..add(const NoteEditorSaved())
      ..add(const NoteEditorSaved()),
    wait: const Duration(milliseconds: 50),
    verify: (_) => verify(() => repository.saveNote(any())).called(1),
  );
}
