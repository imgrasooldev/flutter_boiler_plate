import 'package:flutter_test/flutter_test.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:template_app/l10n/l10n.dart';

/// Pumps [widget] inside a `MaterialApp` with the app theme and
/// translations, the same way the real app does — so widget tests see
/// exactly what users see.
extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget widget, {
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
  }) {
    const theme = AppTheme();
    return pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme.light,
        darkTheme: theme.dark,
        themeMode: themeMode,
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: widget,
      ),
    );
  }
}
