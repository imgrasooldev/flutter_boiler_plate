import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Opens the app's SQLite file on every platform (Android, iOS, desktop and
/// web via WASM). Heavy queries run on a background isolate automatically.
///
/// Pass an [encryptionKey] (see [DatabaseKey]) to encrypt the file on
/// mobile and desktop. That needs an SQLite build with encryption — opt in
/// once in the workspace `pubspec.yaml`:
///
/// ```yaml
/// hooks:
///   user_defines:
///     sqlite3:
///       source: sqlite3mc   # SQLite3 Multiple Ciphers (MIT licence)
/// ```
///
/// Without it, opening with a key fails loudly instead of silently writing
/// an unencrypted file. The web build is never encrypted.
QueryExecutor openAppDatabase(String name, {String? encryptionKey}) =>
    driftDatabase(
      name: name,
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
      native: encryptionKey == null
          ? null
          : DriftNativeOptions(
              setup: (db) {
                final escaped = encryptionKey.replaceAll("'", "''");
                db.execute("PRAGMA key = '$escaped';");
                // sqlite3mc answers with the cipher name; plain SQLite with
                // nothing — which would mean the key was silently ignored.
                if (db.select('PRAGMA cipher;').isEmpty) {
                  throw StateError(
                    'Database encryption requested, but this SQLite build '
                    'cannot encrypt. Add hooks.user_defines.sqlite3.source: '
                    'sqlite3mc to the workspace pubspec.yaml.',
                  );
                }
              },
            ),
    );

/// The database key: 32 random bytes, created on first use and kept in the
/// platform keychain / keystore, never in the app's files.
///
/// Losing it (app uninstalled, keychain wiped) makes the old file
/// unreadable — which is the point; hybrid / online apps re-sync from the
/// server, offline apps should offer a backup (`DatabaseBackup`).
abstract final class DatabaseKey {
  static const _storageKey = 'kit.database_key';

  static Future<String> obtain([FlutterSecureStorage? storage]) async {
    final store = storage ?? const FlutterSecureStorage();
    final existing = await store.read(key: _storageKey);
    if (existing != null) return existing;
    final random = Random.secure();
    final key = base64Url.encode([
      for (var i = 0; i < 32; i++) random.nextInt(256),
    ]);
    await store.write(key: _storageKey, value: key);
    return key;
  }
}
