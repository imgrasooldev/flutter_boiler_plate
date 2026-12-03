import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import 'app_lock_cubit.dart';

/// "Lock with fingerprint" switch on the Settings screen. Hidden on devices
/// that cannot do it.
class AppLockSection extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppLockCubit>().state;
    if (!state.available) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.lock_open),
          title: Text(context.l10n.appLockUnavailable),
        ),
      );
    }
    return Card(
      child: SwitchListTile(
        secondary: const Icon(Icons.fingerprint),
        title: Text(context.l10n.appLockSwitch),
        subtitle: Text(context.l10n.appLockHint),
        value: state.enabled,
        onChanged: (value) => context.read<AppLockCubit>().setEnabled(
          value: value,
          reason: context.l10n.appLockReason,
        ),
      ),
    );
  }
}
