import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_sync/kit_sync.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/presentation/failure_message.dart';
import 'appearance_cubit.dart';
import 'sync_status_cubit.dart';

class SettingsPage extends StatelessWidget {
  const new({required this.dataMode, this.sections = const [], super.key});

  final DataMode dataMode;

  /// Blocks contributed by other modules (account, backup…). Settings shows
  /// them without knowing what they are.
  final List<SettingsSection> sections;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appearance = context.watch<AppearanceCubit>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxContentWidth),
          child: ListView(
            padding: Space.screen,
            children: [
              _SectionTitle(l10n.settingsAppearance),
              _Labelled(
                label: l10n.settingsTheme,
                child: SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text(l10n.themeSystem),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text(l10n.themeLight),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text(l10n.themeDark),
                    ),
                  ],
                  selected: {appearance.state.themeMode},
                  onSelectionChanged: (modes) =>
                      appearance.setThemeMode(modes.single),
                ),
              ),
              Space.gapMd,
              _Labelled(
                label: l10n.settingsLanguage,
                child: SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: '', label: Text(l10n.languageSystem)),
                    const ButtonSegment(value: 'en', label: Text('English')),
                    const ButtonSegment(value: 'ur', label: Text('اردو')),
                  ],
                  selected: {appearance.state.locale?.languageCode ?? ''},
                  onSelectionChanged: (codes) => appearance.setLocale(
                    codes.single.isEmpty ? null : Locale(codes.single),
                  ),
                ),
              ),
              Space.gapLg,
              _SectionTitle(l10n.settingsData),
              Card(
                child: ListTile(
                  leading: Icon(switch (dataMode) {
                    DataMode.offline => Icons.phone_android,
                    DataMode.online => Icons.cloud_outlined,
                    DataMode.hybrid => Icons.cloud_sync_outlined,
                  }),
                  title: Text(switch (dataMode) {
                    DataMode.offline => l10n.dataModeOffline,
                    DataMode.online => l10n.dataModeOnline,
                    DataMode.hybrid => l10n.dataModeHybrid,
                  }),
                ),
              ),
              if (dataMode.usesOutbox) ...[Space.gapSm, const _SyncCard()],
              for (final section in sections) ...[
                Space.gapLg,
                _SectionTitle(section.title(context)),
                section.builder(context),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SyncCard extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = context.watch<SyncStatusCubit>().state;

    final subtitle = [
      if (status.isSyncing)
        l10n.syncInProgress
      else if (status.lastSyncedAt case final at?)
        l10n.syncLastAt(at.toLocal())
      else
        l10n.syncNever,
      l10n.syncPending(status.pendingCount),
      if (status.phase == SyncPhase.failed && status.lastFailure != null)
        status.lastFailure!.localized(l10n),
    ].join('\n');

    return Card(
      child: ListTile(
        isThreeLine: true,
        leading: Icon(
          status.phase == SyncPhase.failed ? Icons.sync_problem : Icons.sync,
          color: status.phase == SyncPhase.failed ? context.colors.error : null,
        ),
        title: Text(l10n.syncNow),
        subtitle: Text(subtitle),
        trailing: status.isSyncing
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.chevron_right),
        onTap: status.isSyncing
            ? null
            : context.read<SyncStatusCubit>().syncNow,
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Space.sm),
    child: Text(
      text,
      style: context.text.titleSmall?.copyWith(color: context.colors.primary),
    ),
  );
}

class _Labelled extends StatelessWidget {
  const new({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: context.text.bodyMedium),
      Space.gapSm,
      SizedBox(width: double.infinity, child: child),
    ],
  );
}
