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

  late AppDatabase db;
  late LocalFirstNoteRepository notes;
  final now = DateTime.utc(2026, 12, 4);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    notes = LocalFirstNoteRepository(
      local: NoteLocalSource(db),
      changes: const ChangeRecorder.none(),
      ids: SequentialIdGenerator(prefix: 'note'),
      clock: FixedClock(now),
    );
  });

  tearDown(() => db.close());

  test('a backup restores the exact data on a fresh device', () async {
    await notes.saveNote(const NoteDraft(title: 'Keep me', body: 'safe'));
    final file = await DatabaseBackup(db).exportJson(now: now);

    final newPhone = AppDatabase(NativeDatabase.memory());
    addTearDown(newPhone.close);
    final result = await DatabaseBackup(newPhone).restoreJson(file);

    expect(result.valueOrNull?.rows, 1);
    final restored = await newPhone.select(newPhone.notes).get();
    expect(restored.single.title, 'Keep me');
  });

  test('restore replaces what was there', () async {
    final file = await DatabaseBackup(db).exportJson(now: now); // empty
    await notes.saveNote(const NoteDraft(title: 'Newer', body: ''));

    await DatabaseBackup(db).restoreJson(file);

    expect(await db.select(db.notes).get(), isEmpty);
  });

  test('rejects files that are not backups', () async {
    final result = await DatabaseBackup(db).restoreJson('{"hello": 1}');
    expect(result.failureOrNull, isA<ValidationFailure>());
  });
}
