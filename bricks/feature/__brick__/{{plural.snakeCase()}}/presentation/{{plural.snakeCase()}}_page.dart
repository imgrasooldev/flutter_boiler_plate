import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '{{plural.snakeCase()}}_cubit.dart';

// TODO(you): Move the strings below into lib/l10n/arb/*.arb.
class {{plural.pascalCase()}}Page extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<{{plural.pascalCase()}}Cubit>().state;

    return Scaffold(
      appBar: AppBar(title: const Text('{{plural.titleCase()}}')),
      body: switch (state.status) {
        {{plural.pascalCase()}}Status.loading => const LoadingView(),
        _ when state.items.isEmpty => const EmptyView(title: 'Nothing here yet'),
        _ => ListView.separated(
          padding: Space.screen,
          itemCount: state.items.length,
          separatorBuilder: (_, _) => Space.gapSm,
          itemBuilder: (context, index) {
            final item = state.items[index];
            return Card(
              child: ListTile(
                title: Text(item.title),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => context.read<{{plural.pascalCase()}}Cubit>().delete(item.id),
                ),
              ),
            );
          },
        ),
      },
    );
  }
}
