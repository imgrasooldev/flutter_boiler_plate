import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import 'app_lock_cubit.dart';

/// Covers the whole app with a lock screen while [AppLockCubit] says so.
/// The app underneath stays alive (no lost drafts), just hidden.
class AppLockGate extends StatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final lock = context.read<AppLockCubit>();
    switch (state) {
      case AppLifecycleState.paused:
        lock.appPaused();
      case AppLifecycleState.resumed:
        lock.appResumed();
      case _:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final locked = context.select<AppLockCubit, bool>((c) => c.state.locked);
    return Stack(
      children: [
        ExcludeSemantics(
          excluding: locked,
          child: ExcludeFocus(excluding: locked, child: widget.child),
        ),
        if (locked) const Positioned.fill(child: _LockScreen()),
      ],
    );
  }
}

class _LockScreen extends StatefulWidget {
  const new();

  @override
  State<_LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<_LockScreen> {
  @override
  void initState() {
    super.initState();
    // Ask straight away; the button is there if they cancel.
    WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  Future<void> _unlock() async {
    if (!mounted) return;
    await context.read<AppLockCubit>().unlock(context.l10n.appLockReason);
  }

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    child: SafeArea(
      child: MessageView(
        icon: Icons.lock_outline,
        title: context.l10n.appLockTitle,
        actionLabel: context.l10n.appLockUnlock,
        onAction: _unlock,
      ),
    ),
  );
}
