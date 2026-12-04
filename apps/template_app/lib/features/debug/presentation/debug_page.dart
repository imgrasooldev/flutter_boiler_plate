import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_network/kit_network.dart';
import 'package:kit_sync/kit_sync.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../debug_routes.dart';

/// The developer menu. Everything optional is `null` when that part is not
/// in the app (no server → no sync, no mock server).
class DebugPage extends StatefulWidget {
  const new({
    required this.config,
    required this.version,
    required this.prefs,
    required this.remoteConfig,
    required this.notifier,
    required this.crashReporter,
    required this.networkLog,
    this.mockServer,
    this.onClearMockServer,
    this.sync,
    super.key,
  });

  final AppConfig config;
  final AppVersion version;
  final PreferencesStore prefs;
  final RemoteConfigService remoteConfig;
  final Notifier notifier;
  final CrashReporter crashReporter;
  final NetworkLog networkLog;
  final MockBackend? mockServer;
  final Future<void> Function()? onClearMockServer;
  final SyncEngine? sync;

  @override
  State<DebugPage> createState() => _DebugPageState();
}

class _DebugPageState extends State<DebugPage> {
  final _baseUrl = TextEditingController();
  bool? _useMock;

  @override
  void initState() {
    super.initState();
    unawaited(_loadOverride());
  }

  Future<void> _loadOverride() async {
    final saved = await ServerOverride.load(widget.prefs);
    if (!mounted) return;
    setState(() {
      _baseUrl.text = saved.baseUrl ?? '';
      _useMock = saved.useMockServer ?? widget.config.useMockServer;
    });
  }

  @override
  void dispose() {
    _baseUrl.dispose();
    super.dispose();
  }

  void _toast(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> _saveOverride({bool reset = false}) async {
    final url = _baseUrl.text.trim();
    final override = reset
        ? ServerOverride.none
        : ServerOverride(
            baseUrl: url.isEmpty ? null : url,
            useMockServer: _useMock == widget.config.useMockServer
                ? null
                : _useMock,
          );
    await override.save(widget.prefs);
    if (reset) await _loadOverride();
    if (mounted) _toast(context.l10n.debugRestartToApply);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final config = widget.config;
    final mock = widget.mockServer;
    final sync = widget.sync;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.debugMenu)),
      body: ListView(
        padding: const EdgeInsets.all(Space.md),
        children: [
          _Heading(l10n.debugBuild),
          Card(
            child: Column(
              children: [
                _Fact(l10n.debugEnvironment, config.environment.name),
                _Fact(l10n.debugDataMode, config.dataMode.name),
                _Fact(l10n.debugBaseUrl, config.apiBaseUrl ?? '—'),
                _Fact(l10n.debugMockServer, '${config.useMockServer}'),
                _Fact(l10n.aboutVersion, '${widget.version}'),
              ],
            ),
          ),
          if (config.dataMode.needsServer) ...[
            _Heading(l10n.debugServer),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(Space.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      controller: _baseUrl,
                      label: l10n.debugBaseUrl,
                      hint: l10n.debugBaseUrlHint,
                      keyboardType: TextInputType.url,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.debugMockServer),
                      subtitle: Text(l10n.debugMockServerHint),
                      value: _useMock ?? config.useMockServer,
                      onChanged: (value) => setState(() => _useMock = value),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      spacing: Space.sm,
                      children: [
                        TextButton(
                          onPressed: () => _saveOverride(reset: true),
                          child: Text(l10n.debugReset),
                        ),
                        FilledButton(
                          onPressed: _saveOverride,
                          child: Text(l10n.debugSave),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (mock != null) ...[
            _Heading(l10n.debugMockServer),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text(l10n.debugSlowNetwork),
                    value: mock.latency >= const Duration(seconds: 2),
                    onChanged: (slow) => setState(
                      () => mock.latency = slow
                          ? const Duration(seconds: 2)
                          : const Duration(milliseconds: 300),
                    ),
                  ),
                  SwitchListTile(
                    title: Text(l10n.debugFlakyNetwork),
                    value: mock.failureRate > 0,
                    onChanged: (flaky) =>
                        setState(() => mock.failureRate = flaky ? 0.3 : 0),
                  ),
                  if (widget.onClearMockServer case final clear?)
                    ListTile(
                      leading: const Icon(Icons.delete_sweep_outlined),
                      title: Text(l10n.debugClearMockData),
                      onTap: () async {
                        await clear();
                        if (context.mounted) _toast(context.l10n.debugCleared);
                      },
                    ),
                ],
              ),
            ),
          ],
          _Heading(l10n.debugNetworkLog),
          Card(
            child: StreamBuilder<List<NetworkLogEntry>>(
              stream: widget.networkLog.watch(),
              builder: (context, snapshot) => ListTile(
                leading: const Icon(Icons.swap_vert),
                title: Text(l10n.debugNetworkLog),
                subtitle: Text(
                  l10n.debugRequestCount(snapshot.data?.length ?? 0),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(DebugRoutes.network),
              ),
            ),
          ),
          if (sync != null) ...[
            _Heading(l10n.debugSync),
            Card(
              child: StreamBuilder<SyncStatus>(
                stream: sync.watchStatus(),
                initialData: sync.status,
                builder: (context, snapshot) {
                  final status = snapshot.data ?? sync.status;
                  final last = status.lastSyncedAt;
                  return Column(
                    children: [
                      _Fact(l10n.debugPending, '${status.pendingCount}'),
                      _Fact(
                        l10n.debugLastSynced,
                        last == null
                            ? l10n.debugNever
                            : DateFormat.yMMMd().add_Hms().format(
                                last.toLocal(),
                              ),
                      ),
                      if (status.lastFailure case final failure?)
                        _Fact('!', '${failure.message ?? failure}'),
                      ListTile(
                        leading: const Icon(Icons.sync),
                        title: Text(l10n.debugSyncNow),
                        onTap: sync.requestSync,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
          _Heading(l10n.debugFlags),
          Card(
            child: StreamBuilder<RemoteConfig>(
              stream: widget.remoteConfig.watch(),
              initialData: widget.remoteConfig.current,
              builder: (context, snapshot) {
                final flags = (snapshot.data ?? RemoteConfig.empty).flags;
                return Column(
                  children: [
                    if (flags.isEmpty)
                      ListTile(title: Text(l10n.debugNoFlags))
                    else
                      for (final MapEntry(:key, :value) in flags.entries)
                        _Fact(key, '$value'),
                    if (config.dataMode.needsServer)
                      ListTile(
                        leading: const Icon(Icons.refresh),
                        title: Text(l10n.debugRefresh),
                        onTap: widget.remoteConfig.refresh,
                      ),
                  ],
                );
              },
            ),
          ),
          _Heading(l10n.debugTools),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: Text(l10n.debugTestNotification),
                  onTap: () => widget.notifier.show(
                    id: 9999,
                    title: config.appName,
                    body: l10n.debugMenu,
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.bug_report_outlined),
                  title: Text(l10n.debugTestCrash),
                  onTap: () async {
                    await widget.crashReporter.record(
                      StateError('Test crash from the developer menu'),
                      StackTrace.current,
                    );
                    if (context.mounted) {
                      _toast(context.l10n.debugTestCrashSent);
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Space.sm, Space.lg, Space.sm, Space.sm),
    child: Text(
      text,
      style: context.text.titleSmall?.copyWith(color: context.colors.primary),
    ),
  );
}

/// A label and a value the developer can select and copy.
class _Fact extends StatelessWidget {
  const new(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => ListTile(
    dense: true,
    title: Text(label),
    subtitle: SelectableText(value),
  );
}
