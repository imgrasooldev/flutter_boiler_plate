import 'package:get_it/get_it.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';

import '../../l10n/l10n.dart';
import 'presentation/notifications_section.dart';

/// Notification permission and a test reminder in Settings.
///
/// The `Notifier` itself is registered by the composition root, because any
/// feature may use it (a notes reminder, "backup finished"…). A payload that
/// is a route (`/notes/42`) opens that page when tapped.
class NotificationsModule extends FeatureModule {
  const new();

  @override
  String get name => 'notifications';

  @override
  void register(GetIt di, AppConfig config) {}

  @override
  List<SettingsSection> settingsSections(GetIt di) => [
    SettingsSection(
      title: (context) => context.l10n.settingsNotifications,
      order: 20,
      builder: (_) => NotificationsSection(notifier: di()),
    ),
  ];
}
