import 'package:drift/drift.dart';
import 'package:kit_data/kit_data.dart';

/// Add `{{plural.pascalCase()}}` to `@DriftDatabase(tables: [...])` in
/// `lib/app/database/app_database.dart`, then run build_runner.
@DataClassName('{{name.pascalCase()}}Row')
class {{plural.pascalCase()}} extends Table with SyncColumns {
  TextColumn get title => text()();
}
