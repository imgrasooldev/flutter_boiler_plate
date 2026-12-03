/// Small, non-sensitive key–value settings (theme, onboarding seen, cached
/// config). Secrets go in a `TokenStore`; relational data in the database.
///
/// The Flutter implementation is `SharedPreferencesStore` in `kit_data`.
abstract interface class PreferencesStore {
  Future<String?> getString(String key);
  Future<void> setString(String key, String value);
  Future<bool?> getBool(String key);
  Future<void> setBool(String key, {required bool value});
  Future<void> remove(String key);
}

/// In-memory [PreferencesStore] for tests and previews.
class InMemoryPreferencesStore implements PreferencesStore {
  final values = <String, Object>{};

  @override
  Future<String?> getString(String key) async => values[key] as String?;

  @override
  Future<void> setString(String key, String value) async => values[key] = value;

  @override
  Future<bool?> getBool(String key) async => values[key] as bool?;

  @override
  Future<void> setBool(String key, {required bool value}) async =>
      values[key] = value;

  @override
  Future<void> remove(String key) async => values.remove(key);
}
