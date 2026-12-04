import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_sync/kit_sync.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import 'data/local/note_local_source.dart';
import 'data/remote/note_remote_source.dart';
import 'data/repositories/local_first_note_repository.dart';
import 'data/repositories/remote_first_note_repository.dart';
import 'data/sync/note_sync_adapter.dart';
import 'domain/repositories/note_repository.dart';
import 'notes_routes.dart';
import 'presentation/editor/note_editor_bloc.dart';
import 'presentation/list/notes_cubit.dart';
import 'presentation/pages/note_editor_page.dart';
import 'presentation/pages/notes_page.dart';

/// The notes feature: the reference example every new feature copies.
///
/// This file is the *only* place that decides which repository a data mode
/// gets. Pages and blocs only ever see `NoteRepository`.
class NotesModule extends FeatureModule {
  const new();

  @override
  String get name => 'notes';

  @override
  void register(GetIt di, AppConfig config) {
    di
      ..registerLazySingleton(() => NoteLocalSource(di()))
      ..registerLazySingleton<NoteRepository>(
        () => switch (config.dataMode) {
          DataMode.online => RemoteFirstNoteRepository(
            local: di(),
            remote: NoteRemoteSource(di()),
            ids: di(),
            clock: di(),
          ),
          DataMode.offline || DataMode.hybrid => LocalFirstNoteRepository(
            local: di(),
            changes: di(),
            ids: di(),
            clock: di(),
            sync: di.isRegistered<SyncRequester>() ? di() : null,
          ),
        },
      )
      ..registerFactory(() => NotesCubit(di()))
      ..registerFactory(
        () => NoteEditorBloc(
          di(),
          // Optional: only when the review module is in the app.
          onSaved: di.isRegistered<AppReview>()
              ? di<AppReview>().significantEvent
              : null,
        ),
      );
  }

  @override
  ShellDestination get destination => ShellDestination(
    path: NotesRoutes.list,
    icon: Icons.sticky_note_2_outlined,
    selectedIcon: Icons.sticky_note_2,
    label: (context) => context.l10n.navNotes,
  );

  @override
  List<RouteBase> shellRoutes(GetIt di) => [
    GoRoute(
      path: NotesRoutes.list,
      builder: (context, state) => BlocProvider(
        create: (_) => di<NotesCubit>()..start(),
        child: NotesPage(canRefresh: di<AppConfig>().dataMode.needsServer),
      ),
    ),
  ];

  @override
  List<RouteBase> routes(GetIt di) => [
    GoRoute(
      path: NotesRoutes.editorPattern,
      builder: (context, state) => BlocProvider(
        create: (_) => di<NoteEditorBloc>()
          ..add(
            NoteEditorStarted(
              NotesRoutes.idFromPath(state.pathParameters['id']),
            ),
          ),
        child: const NoteEditorPage(),
      ),
    ),
  ];

  @override
  List<SyncAdapter> syncAdapters(GetIt di) => [
    NoteSyncAdapter(local: di(), outbox: di()),
  ];
}
