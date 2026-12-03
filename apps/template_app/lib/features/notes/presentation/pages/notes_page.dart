import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/presentation/failure_message.dart';
import '../../notes_routes.dart';
import '../list/notes_cubit.dart';
import '../list/notes_state.dart';
import '../widgets/note_tile.dart';

class NotesPage extends StatelessWidget {
  const new({this.canRefresh = false, super.key});

  /// Shows pull-to-refresh and the refresh button (online / hybrid only).
  final bool canRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocListener<NotesCubit, NotesState>(
      listenWhen: (previous, current) =>
          current.failure != null && previous.failure != current.failure,
      listener: (context, state) =>
          context.showMessage(state.failure!.localized(l10n), isError: true),
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.notesTitle),
          actions: [
            if (canRefresh)
              IconButton(
                tooltip: l10n.actionRefresh,
                icon: const Icon(Icons.refresh),
                onPressed: () => context.read<NotesCubit>().refresh(),
              ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push(NotesRoutes.create),
          icon: const Icon(Icons.add),
          label: Text(l10n.noteNew),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxContentWidth),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.md,
                    Space.sm,
                    Space.md,
                    Space.sm,
                  ),
                  child: SearchBar(
                    hintText: l10n.notesSearchHint,
                    leading: const Icon(Icons.search),
                    elevation: const WidgetStatePropertyAll(0),
                    onChanged: context.read<NotesCubit>().search,
                  ),
                ),
                Expanded(child: _NotesBody(canRefresh: canRefresh)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotesBody extends StatelessWidget {
  const new({required this.canRefresh});

  final bool canRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<NotesCubit>().state;

    final Widget content = switch (state) {
      NotesState(status: NotesStatus.loading) => const LoadingView(),
      NotesState(status: NotesStatus.failure) => ErrorView(
        title: l10n.errorStorage,
        retryLabel: l10n.actionRetry,
        onRetry: context.read<NotesCubit>().start,
      ),
      NotesState(isEmpty: true, isSearching: true) => EmptyView(
        icon: Icons.search_off,
        title: l10n.notesNoResults,
      ),
      NotesState(isEmpty: true) => EmptyView(
        icon: Icons.sticky_note_2_outlined,
        title: l10n.notesEmptyTitle,
        message: l10n.notesEmptyMessage,
        actionLabel: l10n.noteNew,
        onAction: () => context.push(NotesRoutes.create),
      ),
      NotesState(:final notes) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          Space.md,
          0,
          Space.md,
          Space.xxl * 2,
        ),
        itemCount: notes.length,
        separatorBuilder: (_, _) => Space.gapSm,
        itemBuilder: (context, index) => NoteTile(
          key: ValueKey(notes[index].id),
          note: notes[index],
          onTap: () => context.push(NotesRoutes.edit(notes[index].id)),
        ),
      ),
    };

    if (!canRefresh) return content;
    return RefreshIndicator(
      onRefresh: context.read<NotesCubit>().refresh,
      child: content,
    );
  }
}
