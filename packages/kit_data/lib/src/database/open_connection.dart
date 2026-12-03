import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

/// Opens the app's SQLite file on every platform (Android, iOS, desktop and
/// web via WASM). Heavy queries run on a background isolate automatically.
QueryExecutor openAppDatabase(String name) => driftDatabase(
  name: name,
  web: DriftWebOptions(
    sqlite3Wasm: Uri.parse('sqlite3.wasm'),
    driftWorker: Uri.parse('drift_worker.js'),
  ),
);
