import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/presentation/failure_message.dart';
import 'backup_cubit.dart';

/// "Back up" and "Restore" tiles on the Settings screen.
class BackupSection extends StatelessWidget {
  const new({super.key});

  Future<void> _restore(BuildContext context) async {
    final l10n = context.l10n;
    final cubit = context.read<BackupCubit>();
    final yes = await confirm(
      context,
      title: l10n.backupRestoreTitle,
      message: l10n.backupRestoreMessage,
      confirmLabel: l10n.backupRestore,
      cancelLabel: l10n.actionCancel,
      isDestructive: true,
    );
    if (yes) await cubit.restore();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocConsumer<BackupCubit, BackupState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) => switch (state.status) {
        BackupStatus.restored => context.showMessage(
          l10n.backupRestored(state.summary?.rows ?? 0),
        ),
        BackupStatus.failed when state.failure != null => context.showMessage(
          state.failure!.localized(l10n),
        ),
        _ => null,
      },
      builder: (context, state) => Card(
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.upload_file),
              title: Text(l10n.backupExport),
              subtitle: Text(l10n.backupExportHint),
              enabled: !state.isWorking,
              onTap: context.read<BackupCubit>().export,
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.settings_backup_restore),
              title: Text(l10n.backupRestore),
              subtitle: Text(l10n.backupRestoreHint),
              enabled: !state.isWorking,
              trailing: state.isWorking
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : null,
              onTap: () => _restore(context),
            ),
          ],
        ),
      ),
    );
  }
}
