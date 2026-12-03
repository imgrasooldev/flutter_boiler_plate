import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:template_app/features/notes/domain/entities/note.dart';
import 'package:template_app/features/notes/presentation/list/notes_cubit.dart';
import 'package:template_app/features/notes/presentation/list/notes_state.dart';
import 'package:template_app/features/notes/presentation/pages/notes_page.dart';

import '../../../helpers/pump_app.dart';

class MockNotesCubit extends MockCubit<NotesState> implements NotesCubit;

void main() {
  late MockNotesCubit cubit;

  setUp(() => cubit = MockNotesCubit());

  Future<void> pump(WidgetTester tester, NotesState state) {
    when(() => cubit.state).thenReturn(state);
    return tester.pumpApp(
      BlocProvider<NotesCubit>.value(value: cubit, child: const NotesPage()),
    );
  }

  testWidgets('shows the empty state when there are no notes', (tester) async {
    await pump(tester, const NotesState(status: NotesStatus.ready));

    expect(find.text('No notes yet'), findsOneWidget);
  });

  testWidgets('lists notes', (tester) async {
    await pump(
      tester,
      NotesState(
        status: NotesStatus.ready,
        notes: [
          Note(
            id: '1',
            title: 'Groceries',
            body: 'milk',
            createdAt: DateTime.utc(2026),
            updatedAt: DateTime.utc(2026),
          ),
        ],
      ),
    );

    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('milk'), findsOneWidget);
  });
}
