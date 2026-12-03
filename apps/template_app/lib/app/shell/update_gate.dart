import 'package:kit_core/kit_core.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/l10n.dart';

/// Wraps the whole app and reacts to `RemoteConfig.minVersion` /
/// `latestVersion`:
///
/// * **required** — a full-screen "Please update" that cannot be dismissed.
/// * **optional** — a slim banner with "Update" and "Later".
/// * **none**     — just [child].
///
/// Offline apps get `RemoteConfig.empty`, so this never shows for them.
class UpdateGate extends StatefulWidget {
  const new({
    required this.config,
    required this.installed,
    required this.child,
    super.key,
  });

  final RemoteConfigService config;
  final AppVersion installed;
  final Widget child;

  @override
  State<UpdateGate> createState() => _UpdateGateState();
}

class _UpdateGateState extends State<UpdateGate> {
  bool _dismissed = false;

  Future<void> _openStore(String? url) async {
    if (url == null) return;
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<RemoteConfig>(
    stream: widget.config.watch(),
    initialData: widget.config.current,
    builder: (context, snapshot) {
      final config = snapshot.requireData;
      final l10n = context.l10n;

      return switch (config.updateFor(widget.installed)) {
        UpdateRequirement.required => Scaffold(
          body: MessageView(
            icon: Icons.system_update,
            title: l10n.updateRequiredTitle,
            message: l10n.updateRequiredMessage,
            actionLabel: config.storeUrl == null ? null : l10n.updateNow,
            onAction: () => _openStore(config.storeUrl),
          ),
        ),
        UpdateRequirement.optional when !_dismissed => Column(
          children: [
            Material(
              color: context.colors.secondaryContainer,
              child: SafeArea(
                bottom: false,
                child: ListTile(
                  dense: true,
                  leading: const Icon(Icons.new_releases_outlined),
                  title: Text(l10n.updateAvailable),
                  trailing: Wrap(
                    children: [
                      TextButton(
                        onPressed: () => setState(() => _dismissed = true),
                        child: Text(l10n.updateLater),
                      ),
                      if (config.storeUrl != null)
                        TextButton(
                          onPressed: () => _openStore(config.storeUrl),
                          child: Text(l10n.updateNow),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(child: widget.child),
          ],
        ),
        _ => widget.child,
      };
    },
  );
}
