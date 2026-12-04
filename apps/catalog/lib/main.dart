import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

import 'use_cases.dart';

/// Every kit_ui widget in one place, in light and dark, at any text size:
///
/// ```sh
/// cd apps/catalog && flutter run -d chrome
/// ```
///
/// Add a widget: one `WidgetbookComponent` in `use_cases.dart`. Delete this
/// folder (and its line in the root `pubspec.yaml`) if you do not want it.
void main() => runApp(const CatalogApp());

class CatalogApp extends StatelessWidget {
  const new({this.initialRoute = '/', super.key});

  /// Opens straight on one use case, e.g. `/?path=inputs/appbutton/playground`.
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    const theme = AppTheme();
    // Widgetbook.material builds with package:flutter/material; the kit
    // uses package:material_ui, so the app and theme are wired by hand.
    return Widgetbook(
      initialRoute: initialRoute,
      directories: catalogDirectories,
      appBuilder: (context, child) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme.light,
        home: Material(child: child),
      ),
      addons: [
        ThemeAddon<ThemeData>(
          themes: [
            WidgetbookTheme(name: 'Light', data: theme.light),
            WidgetbookTheme(name: 'Dark', data: theme.dark),
          ],
          themeBuilder: (context, data, child) => Theme(
            data: data,
            child: Material(color: data.colorScheme.surface, child: child),
          ),
        ),
        TextScaleAddon(max: 3),
        AlignmentAddon(),
        InspectorAddon(),
      ],
    );
  }
}
