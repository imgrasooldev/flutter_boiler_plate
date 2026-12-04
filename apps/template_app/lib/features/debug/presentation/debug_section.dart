import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../debug_routes.dart';

/// The Settings row that opens the developer menu.
class DebugSection extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: const Icon(Icons.developer_mode_outlined),
      title: Text(context.l10n.debugMenu),
      subtitle: Text(context.l10n.debugMenuHint),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(DebugRoutes.menu),
    ),
  );
}
