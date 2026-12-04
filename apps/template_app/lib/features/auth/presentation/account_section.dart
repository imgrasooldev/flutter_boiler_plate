import 'package:kit_core/kit_core.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/presentation/failure_message.dart';
import '../data/auth_repository.dart';
import '../domain/auth_state.dart';

/// The "Account" block on the Settings screen: who is signed in, sign out
/// and delete account. Contributed by `AuthModule`, so Settings never imports
/// anything from the auth feature.
class AccountSection extends StatelessWidget {
  const new({required this.auth, this.verifier, super.key});

  final AuthRepository auth;

  /// Asks for fingerprint / face before deleting the account. `null` skips
  /// the check.
  final UserVerifier? verifier;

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

  /// Store rule: people who can sign up must be able to delete the account
  /// from inside the app.
  Future<void> _deleteAccount(BuildContext context) async {
    final l10n = context.l10n;
    final yes = await confirm(
      context,
      title: l10n.deleteAccountTitle,
      message: l10n.deleteAccountMessage,
      confirmLabel: l10n.deleteAccount,
      cancelLabel: l10n.actionCancel,
      isDestructive: true,
    );
    if (!yes) return;
    // Someone holding an unlocked phone should not delete the account.
    if (verifier case final check?
        when !await check.confirm(l10n.deleteAccountTitle)) {
      return;
    }
    final result = await auth.deleteAccount();
    if (!context.mounted) return;
    if (result case Err(:final failure)) {
      context.showMessage(failure.localized(l10n), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<AuthState>(
    stream: auth.watch(),
    initialData: auth.state,
    builder: (context, snapshot) => switch (snapshot.data) {
      SignedIn(:final user) => Card(
        child: Column(
          children: [
            ListTile(
              leading: CircleAvatar(
                child: Text(
                  user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                ),
              ),
              title: Text(user.name),
              subtitle: Text(user.email),
              trailing: TextButton(
                onPressed: () => _signOut(context),
                child: Text(context.l10n.signOut),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(Icons.delete_forever, color: context.colors.error),
              title: Text(
                context.l10n.deleteAccount,
                style: TextStyle(color: context.colors.error),
              ),
              onTap: () => _deleteAccount(context),
            ),
          ],
        ),
      ),
      _ => const SizedBox.shrink(),
    },
  );
}
