import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_sync/kit_sync.dart';
import 'package:workmanager/workmanager.dart';

import '../app_modules.dart';
import '../database/app_database.dart';
import '../di/injector.dart';

/// Hybrid apps: push the outbox and pull changes even while the app is
/// closed, roughly every `interval`, only when there is a network.
///
/// Android runs it through WorkManager; iOS through BGTaskScheduler when the
/// system allows (see `docs/background-sync.md`). Web and desktop skip it —
/// they sync while open.
abstract final class BackgroundSync {
  static const _task = 'kit.sync';

  static bool get isSupported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  static Future<void> schedule(
    AppConfig config, {
    Duration interval = const Duration(hours: 1),
  }) async {
    if (!isSupported || !config.dataMode.usesOutbox) return;
    final manager = Workmanager();
    await manager.initialize(backgroundSyncDispatcher);
    await manager.registerPeriodicTask(
      _task,
      _task,
      frequency: interval,
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
    );
  }

  static Future<void> cancel() async {
    if (isSupported) await Workmanager().cancelByUniqueName(_task);
  }
}

/// Runs in a fresh background isolate: no widgets, no UI state. It builds
/// the same dependency graph as the app (so the same repositories, outbox
/// and adapters), runs one sync cycle and closes the database.
@pragma('vm:entry-point')
void backgroundSyncDispatcher() => Workmanager().executeTask((_, _) async {
  final config = AppConfig.fromEnvironment();
  if (!config.dataMode.usesOutbox) return true;

  await configureDependencies(config, appModules, background: true);
  try {
    final result = await di<SyncEngine>().sync();
    return result.isOk; // false → the OS retries with backoff
  } finally {
    await di<AppDatabase>().close();
    await di.reset(dispose: false);
  }
});
