import 'package:intl/intl.dart';
import 'package:kit_network/kit_network.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';

/// The last requests, newest first: method, path, status and time.
class NetworkLogPage extends StatelessWidget {
  const new({required this.log, super.key});

  final NetworkLog log;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.debugNetworkLog),
        actions: [
          IconButton(
            tooltip: l10n.debugClear,
            icon: const Icon(Icons.delete_outline),
            onPressed: log.clear,
          ),
        ],
      ),
      body: StreamBuilder<List<NetworkLogEntry>>(
        stream: log.watch(),
        initialData: log.entries,
        builder: (context, snapshot) {
          final entries = snapshot.data ?? const [];
          if (entries.isEmpty) {
            return Center(child: Text(l10n.debugNoRequests));
          }
          return ListView.separated(
            itemCount: entries.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) => _EntryTile(entries[index]),
          );
        },
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const new(this.entry);

  final NetworkLogEntry entry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = entry.isSuccess ? colors.primary : colors.error;
    final time = DateFormat.Hms().format(entry.startedAt.toLocal());
    return ListTile(
      dense: true,
      leading: SizedBox(
        width: Space.xxl,
        child: Text(
          '${entry.status ?? '—'}',
          style: context.text.titleSmall?.copyWith(color: color),
        ),
      ),
      title: Text('${entry.method} ${entry.url}'),
      subtitle: Text(
        [time, '${entry.duration.inMilliseconds} ms', ?entry.error].join(' · '),
      ),
    );
  }
}
