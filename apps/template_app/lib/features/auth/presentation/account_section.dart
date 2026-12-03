import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../data/auth_repository.dart';
import '../domain/auth_state.dart';

/// The "Account" block on the Settings screen: who is signed in, and a
/// sign-out button. Contributed by `AuthModule`, so Settings never imports
/// anything from the auth feature.
class AccountSection extends StatelessWidget {
  const new({required this.auth, super.key});

  final AuthRepository auth;

  Future<void> _signOut(BuildContext context) async {
    final l10n = context.l10n;
    final yes = await confirm(
      context,
      title: l10n.signOutTitle,
      message: l10n.signOutMessage,
      confirmLabel: l10n.signOut,
      cancelLabel: l10n.actionCancel,
    );
    if (yes) await auth.signOut();
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<AuthState>(
    stream: auth.watch(),
    initialData: auth.state,
    builder: (context, snapshot) => switch (snapshot.data) {
      SignedIn(:final user) => Card(
        child: ListTile(
          leading: CircleAvatar(
            child: Text(user.name.isEmpty ? '?' : user.name[0].toUpperCase()),
          ),
          title: Text(user.name),
          subtitle: Text(user.email),
          trailing: TextButton(
            onPressed: () => _signOut(context),
            child: Text(context.l10n.signOut),
          ),
        ),
      ),
      _ => const SizedBox.shrink(),
    },
  );
}
