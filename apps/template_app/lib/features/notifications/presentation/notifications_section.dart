import 'package:flutter/foundation.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/permissions/ask_permission.dart';
import '../../../l10n/l10n.dart';
import '../data/notification_permission.dart';

/// "Allow notifications" and "Send a test" on the Settings screen.
class NotificationsSection extends StatelessWidget {
  const new({required this.notifier, super.key});

  final Notifier notifier;

  Future<void> _allow(BuildContext context) async {
    final l10n = context.l10n;
    final granted = await askPermission(
      context,
      NotificationPermission(
        notifier,
        // iOS can open the app's settings page; Android needs a plugin
        // (see docs/permissions.md), so it shows the hint instead.
        openSettings: defaultTargetPlatform == TargetPlatform.iOS
            ? () => launchUrl(Uri.parse('app-settings:'))
            : null,
      ),
      title: l10n.notificationsAllow,
      reason: l10n.notificationsWhy,
    );
    if (!context.mounted) return;
    context.showMessage(
      granted ? l10n.notificationsAllowed : l10n.notificationsDenied,
    );
  }

  Future<void> _test(BuildContext context) async {
    final l10n = context.l10n;
    await notifier.schedule(
      id: 1,
      at: DateTime.now().add(const Duration(seconds: 5)),
      title: l10n.notificationsTestTitle,
      body: l10n.notificationsTestBody,
      payload: '/settings',
    );
    if (context.mounted) context.showMessage(l10n.notificationsTestScheduled);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.notifications_active_outlined),
            title: Text(l10n.notificationsAllow),
            onTap: () => _allow(context),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.schedule),
            title: Text(l10n.notificationsTest),
            subtitle: Text(l10n.notificationsTestHint),
            onTap: () => _test(context),
          ),
        ],
      ),
    );
  }
}
