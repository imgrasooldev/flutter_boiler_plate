import 'package:get_it/get_it.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';

import '../../l10n/l10n.dart';
import 'presentation/about_section.dart';
import 'presentation/privacy_section.dart';

/// Store-compliance basics in Settings, for every data mode:
///
/// * **Privacy** — opt-in switches for analytics and crash reports.
/// * **About** — privacy policy and terms (`PRIVACY_POLICY_URL`,
///   `TERMS_URL` in `env/*.json`), open-source licences, version.
class AboutModule extends FeatureModule {
  const new();

  @override
  String get name => 'about';

  @override
  void register(GetIt di, AppConfig config) {}

  @override
  List<SettingsSection> settingsSections(GetIt di) => [
    SettingsSection(
      title: (context) => context.l10n.settingsPrivacy,
      order: 80,
      builder: (_) => PrivacySection(consent: di()),
    ),
    SettingsSection(
      title: (context) => context.l10n.settingsAbout,
      order: 100,
      builder: (_) => AboutSection(config: di(), version: di()),
    ),
  ];
}
