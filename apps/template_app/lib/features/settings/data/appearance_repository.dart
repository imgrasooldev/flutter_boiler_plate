import 'package:kit_data/kit_data.dart';
import 'package:material_ui/material_ui.dart';

/// Saves theme and language choices on the device.
class AppearanceRepository {
  const new(this._prefs);

  final PreferencesStore _prefs;

  static const _themeKey = 'appearance.theme_mode';
  static const _localeKey = 'appearance.locale';

  Future<ThemeMode> readThemeMode() async {
    final saved = await _prefs.getString(_themeKey);
    return ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system;
  }

  Future<void> saveThemeMode(ThemeMode mode) =>
      _prefs.setString(_themeKey, mode.name);

  /// `null` means "follow the device language".
  Future<Locale?> readLocale() async {
    final code = await _prefs.getString(_localeKey);
    return code == null ? null : Locale(code);
  }

  Future<void> saveLocale(Locale? locale) => locale == null
      ? _prefs.remove(_localeKey)
      : _prefs.setString(_localeKey, locale.languageCode);
}
