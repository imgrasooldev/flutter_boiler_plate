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

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('wipeDatabase empties feature tables and the outbox', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final clock = FixedClock(DateTime.utc(2026, 12, 4));
    final outbox = DriftOutboxStore(db);
    final notes = LocalFirstNoteRepository(
      local: NoteLocalSource(db),
      changes: OutboxChangeRecorder(
        outbox: outbox,
        ids: SequentialIdGenerator(),
        clock: clock,
      ),
      ids: SequentialIdGenerator(prefix: 'note'),
      clock: clock,
    );
    await notes.saveNote(const NoteDraft(title: 'Private', body: ''));
    expect((await outbox.due(now: DateTime.utc(2100))).length, 1);

    await wipeDatabase(db);

    expect(await db.select(db.notes).get(), isEmpty);
    expect(await outbox.due(now: DateTime.utc(2100)), isEmpty);
  });
}
