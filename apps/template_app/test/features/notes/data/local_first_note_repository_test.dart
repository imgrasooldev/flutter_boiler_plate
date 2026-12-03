import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_data/kit_data.dart';
import 'package:kit_sync/kit_sync.dart';
import 'package:template_app/app/database/app_database.dart';
import 'package:template_app/features/notes/data/local/note_local_source.dart';
import 'package:template_app/features/notes/data/repositories/local_first_note_repository.dart';
import 'package:template_app/features/notes/domain/entities/note_draft.dart';

/// Runs against a real in-memory SQLite database: the SQL, the transaction
/// and the outbox are all exercised, nothing is mocked.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late FixedClock clock;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = FixedClock(DateTime.utc(2026, 12));
  });

  tearDown(() => db.close());

  LocalFirstNoteRepository repository(ChangeRecorder changes) =>
      LocalFirstNoteRepository(
        local: NoteLocalSource(db),
        changes: changes,
        ids: SequentialIdGenerator(prefix: 'note'),
        clock: clock,
      );

  group('offline mode', () {
    test('creates, lists and updates a note', () async {
      final notes = repository(const ChangeRecorder.none());

      final created = await notes.saveNote(
        const NoteDraft(title: '  Groceries ', body: 'milk'),
      );
      expect(created.valueOrNull?.title, 'Groceries');

      clock.advance(const Duration(minutes: 1));
      await notes.saveNote(
        NoteDraft(
          id: created.valueOrNull!.id,
          title: 'Groceries',
          body: 'milk, eggs',
        ),
      );

      final list = await notes.watchNotes().first;
      expect(list.single.body, 'milk, eggs');
      expect(list.single.updatedAt, clock.nowUtc());
    });

    test('rejects an empty title without touching the database', () async {
      final notes = repository(const ChangeRecorder.none());

      final result = await notes.saveNote(
        const NoteDraft(title: ' ', body: ''),
      );

      expect(
        result.failureOrNull,
        isA<ValidationFailure>().having(
          (f) => f.fieldErrors['title'],
          'title error',
          NoteDraft.titleRequired,
        ),
      );
      expect(await notes.watchNotes().first, isEmpty);
    });

    test('search filters by title and body', () async {
      final notes = repository(const ChangeRecorder.none());
      await notes.saveNote(const NoteDraft(title: 'Groceries', body: 'milk'));
      await notes.saveNote(
        const NoteDraft(title: 'Ideas', body: 'app factory'),
      );

      final found = await notes.watchNotes(query: 'factory').first;

      expect(found.map((n) => n.title), ['Ideas']);
    });

    test('delete hides the note but keeps a tombstone for sync', () async {
      final notes = repository(const ChangeRecorder.none());
      final note = (await notes.saveNote(
        const NoteDraft(title: 'Temp', body: ''),
      )).valueOrNull!;

      await notes.deleteNote(note.id);

      expect(await notes.watchNotes().first, isEmpty);
      final meta = await NoteLocalSource(db).metaOf(note.id);
      expect(meta?.isDeleted, isTrue);
    });
  });

  group('hybrid mode', () {
    test('every write lands in the outbox', () async {
      final outbox = DriftOutboxStore(db);
      final notes = repository(
        OutboxChangeRecorder(
          outbox: outbox,
          ids: SequentialIdGenerator(prefix: 'change'),
          clock: clock,
        ),
      );

      final note = (await notes.saveNote(
        const NoteDraft(title: 'Synced', body: ''),
      )).valueOrNull!;
      await notes.deleteNote(note.id);

      final pending = await outbox.due(now: clock.nowUtc());
      expect(pending.map((e) => e.operation), [
        SyncOperation.upsert,
        SyncOperation.delete,
      ]);
      expect(pending.first.payload['title'], 'Synced');
      expect(await outbox.hasPending('notes', note.id), isTrue);
    });
  });
}
