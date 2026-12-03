import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/presentation/failure_message.dart';
import '../../domain/entities/note_draft.dart';
import '../editor/note_editor_bloc.dart';

class NoteEditorPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocConsumer<NoteEditorBloc, NoteEditorState>(
      listenWhen: (previous, current) =>
          previous.status != current.status ||
          previous.failure != current.failure,
      listener: (context, state) {
        if (state.failure case final failure?) {
          context.showMessage(failure.localized(l10n), isError: true);
        }
        switch (state.status) {
          case NoteEditorStatus.saved:
            context
              ..showMessage(l10n.noteSaved)
              ..pop();
          case NoteEditorStatus.deleted:
            context
              ..showMessage(l10n.noteDeleted)
              ..pop();
          case _:
            break;
        }
      },
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.fieldErrors != current.fieldErrors,
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: Text(state.isNew ? l10n.noteNew : l10n.noteEdit),
          actions: [
            if (!state.isNew)
              IconButton(
                tooltip: l10n.actionDelete,
                icon: const Icon(Icons.delete_outline),
                onPressed: state.isBusy ? null : () => _confirmDelete(context),
              ),
          ],
        ),
        body: state.status == NoteEditorStatus.loading
            ? const LoadingView()
            : _EditorForm(state: state),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: Space.screen,
            child: AppButton(
              label: l10n.actionSave,
              icon: Icons.check,
              expand: true,
              isLoading: state.status == NoteEditorStatus.saving,
              onPressed: () =>
                  context.read<NoteEditorBloc>().add(const NoteEditorSaved()),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = context.l10n;
    final bloc = context.read<NoteEditorBloc>();
    final confirmed = await confirm(
      context,
      title: l10n.noteDeleteTitle,
      message: l10n.noteDeleteMessage,
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
      isDestructive: true,
    );
    if (confirmed) bloc.add(const NoteEditorDeleted());
  }
}

class _EditorForm extends StatefulWidget {
  const new({required this.state});

  final NoteEditorState state;

  @override
  State<_EditorForm> createState() => _EditorFormState();
}

class _EditorFormState extends State<_EditorForm> {
  // Controllers are created once from the loaded note; after that the text
  // fields are the source of truth and push changes into the bloc.
  late final _title = TextEditingController(text: widget.state.title);
  late final _body = TextEditingController(text: widget.state.body);

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<NoteEditorBloc>();
    final titleError = switch (widget.state.fieldErrors['title']) {
      NoteDraft.titleRequired => l10n.noteTitleRequired,
      NoteDraft.titleTooLong => l10n.noteTitleTooLong(NoteDraft.titleMaxLength),
      _ => null,
    };

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxContentWidth),
        child: ListView(
          padding: Space.screen,
          children: [
            TextField(
              controller: _title,
              autofocus: widget.state.isNew,
              textInputAction: TextInputAction.next,
              maxLength: NoteDraft.titleMaxLength,
              style: context.text.titleLarge,
              onChanged: (value) => bloc.add(NoteEditorTitleChanged(value)),
              decoration: InputDecoration(
                labelText: l10n.noteTitleLabel,
                errorText: titleError,
                counterText: '',
              ),
            ),
            Space.gapMd,
            AppTextField(
              controller: _body,
              label: l10n.noteBodyLabel,
              minLines: 8,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              onChanged: (value) => bloc.add(NoteEditorBodyChanged(value)),
            ),
          ],
        ),
      ),
    );
  }
}
