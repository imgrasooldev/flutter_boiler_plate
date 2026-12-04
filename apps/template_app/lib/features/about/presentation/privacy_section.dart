import 'package:kit_core/kit_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';

/// Opt-in switches for usage analytics and crash reports.
class PrivacySection extends StatelessWidget {
  const new({required this.consent, super.key});

  final PrivacyConsent consent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return StreamBuilder<void>(
      stream: consent.changes,
      builder: (context, _) => Card(
        child: Column(
          children: [
            SwitchListTile(
              secondary: const Icon(Icons.insights_outlined),
              title: Text(l10n.privacyAnalytics),
              subtitle: Text(l10n.privacyAnalyticsHint),
              value: consent.analytics,
              onChanged: (value) => consent.setAnalytics(value: value),
            ),
            const Divider(height: 1),
            SwitchListTile(
              secondary: const Icon(Icons.bug_report_outlined),
              title: Text(l10n.privacyCrashReports),
              subtitle: Text(l10n.privacyCrashReportsHint),
              value: consent.crashReports,
              onChanged: (value) => consent.setCrashReports(value: value),
            ),
          ],
        ),
      ),
    );
  }
}
