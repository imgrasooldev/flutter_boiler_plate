import 'package:kit_core/kit_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [PreferencesStore] backed by `SharedPreferencesAsync` (no stale cache,
/// safe across isolates).
class SharedPreferencesStore implements PreferencesStore {
  new([SharedPreferencesAsync? prefs])
    : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  @override
  Future<String?> getString(String key) => _prefs.getString(key);

  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  Future<bool?> getBool(String key) => _prefs.getBool(key);

  @override
  Future<void> setBool(String key, {required bool value}) =>
      _prefs.setBool(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}
