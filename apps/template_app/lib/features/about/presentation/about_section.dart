import 'package:kit_core/kit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/l10n.dart';

/// Privacy policy, terms, open-source licences and the version — what both
/// stores expect to find inside the app.
class AboutSection extends StatelessWidget {
  const new({required this.config, required this.version, super.key});

  final AppConfig config;
  final AppVersion version;

  static Future<void> _open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final privacy = config.privacyPolicyUrl;
    final terms = config.termsUrl;

    return Card(
      child: Column(
        children: [
          if (privacy != null)
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: Text(l10n.aboutPrivacyPolicy),
              trailing: const Icon(Icons.open_in_new, size: 18),
              onTap: () => _open(privacy),
            ),
          if (terms != null)
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: Text(l10n.aboutTerms),
              trailing: const Icon(Icons.open_in_new, size: 18),
              onTap: () => _open(terms),
            ),
          ListTile(
            leading: const Icon(Icons.code),
            title: Text(l10n.aboutLicenses),
            onTap: () => showLicensePage(
              context: context,
              applicationName: config.appName,
              applicationVersion: '$version',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.aboutVersion),
            trailing: Text('$version'),
          ),
        ],
      ),
    );
  }
}
