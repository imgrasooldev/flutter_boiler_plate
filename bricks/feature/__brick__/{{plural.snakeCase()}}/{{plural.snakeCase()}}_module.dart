import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_sync/kit_sync.dart';
import 'package:material_ui/material_ui.dart';

import 'data/local/{{name.snakeCase()}}_local_source.dart';
import 'data/repositories/local_first_{{name.snakeCase()}}_repository.dart';
import 'domain/repositories/{{name.snakeCase()}}_repository.dart';
import 'presentation/{{plural.snakeCase()}}_cubit.dart';
import 'presentation/{{plural.snakeCase()}}_page.dart';

/// Register in `lib/app/app_modules.dart`: `{{plural.pascalCase()}}Module()`.
class {{plural.pascalCase()}}Module extends FeatureModule {
  const new();

  static const path = '/{{plural.paramCase()}}';

  @override
  String get name => '{{plural.snakeCase()}}';

  /// Online mode needs a RemoteFirst repository — see `NotesModule`.
  @override
  Set<DataMode> get supportedModes => {DataMode.offline, DataMode.hybrid};

  @override
  void register(GetIt di, AppConfig config) {
    di
      ..registerLazySingleton(() => {{name.pascalCase()}}LocalSource(di()))
      ..registerLazySingleton<{{name.pascalCase()}}Repository>(
        () => LocalFirst{{name.pascalCase()}}Repository(
          local: di(),
          changes: di(),
          ids: di(),
          clock: di(),
          sync: di.isRegistered<SyncRequester>() ? di() : null,
        ),
      )
      ..registerFactory(() => {{plural.pascalCase()}}Cubit(di()));
  }

  @override
  ShellDestination get destination => ShellDestination(
    path: path,
    icon: Icons.folder_outlined,
    selectedIcon: Icons.folder,
    label: (_) => '{{plural.titleCase()}}',
  );

  @override
  List<RouteBase> shellRoutes(GetIt di) => [
    GoRoute(
      path: path,
      builder: (context, state) => BlocProvider(
        create: (_) => di<{{plural.pascalCase()}}Cubit>()..start(),
        child: const {{plural.pascalCase()}}Page(),
      ),
    ),
  ];
}
