import 'package:go_router/go_router.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

/// The app frame: bottom navigation on phones, a side rail on tablets and
/// desktop. Destinations come from the modules, so this file never changes
/// when features are added.
class HomeShell extends StatelessWidget {
  const new({required this.shell, required this.destinations, super.key});

  final StatefulNavigationShell shell;
  final List<ShellDestination> destinations;

  void _select(int index) =>
      shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    if (context.windowSize.isCompact) {
      return Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: _select,
          destinations: [
            for (final d in destinations)
              NavigationDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.selectedIcon),
                label: d.label(context),
              ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: shell.currentIndex,
            onDestinationSelected: _select,
            labelType: NavigationRailLabelType.all,
            destinations: [
              for (final d in destinations)
                NavigationRailDestination(
                  icon: Icon(d.icon),
                  selectedIcon: Icon(d.selectedIcon),
                  label: Text(d.label(context)),
                ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(child: shell),
        ],
      ),
    );
  }
}
