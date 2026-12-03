import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_data/kit_data.dart';

import '../../app/database/app_database.dart';
import '../../l10n/l10n.dart';
import 'data/backup_files.dart';
import 'presentation/backup_cubit.dart';
import 'presentation/backup_section.dart';

/// Backup & restore to a file.
///
/// Offline apps only: there the device *is* the only copy of the data. In
/// online and hybrid modes the server already holds it, and restoring an old
/// file would fight with sync — so the module switches itself off.
class BackupModule extends FeatureModule {
  const new();

  @override
  String get name => 'backup';

  @override
  bool enabledIn(DataMode mode) => mode == DataMode.offline;

  @override
  void register(GetIt di, AppConfig config) => di
    ..registerLazySingleton<BackupFiles>(PlatformBackupFiles.new)
    ..registerFactory(
      () => BackupCubit(
        backup: DatabaseBackup(di<AppDatabase>()),
        files: di(),
        clock: di(),
      ),
    );

  @override
  List<SettingsSection> settingsSections(GetIt di) => [
    SettingsSection(
      title: (context) => context.l10n.settingsBackup,
      order: 50,
      builder: (_) => BlocProvider(
        create: (_) => di<BackupCubit>(),
        child: const BackupSection(),
      ),
    ),
  ];
}
