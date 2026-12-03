import 'dart:async';

import 'package:kit_core/kit_core.dart';

/// Remembers whether the welcome screens were shown. Works in every data
/// mode — it is just a flag on the device.
class OnboardingRepository {
  new(this._prefs);

  static const _key = 'onboarding.completed';

  final PreferencesStore _prefs;
  final _changes = StreamController<bool>.broadcast();
  bool _completed = false;

  bool get isCompleted => _completed;

  Stream<bool> watch() => _changes.stream;

  Future<void> load() async => _completed = await _prefs.getBool(_key) ?? false;

  Future<void> complete() async {
    await _prefs.setBool(_key, value: true);
    _completed = true;
    _changes.add(true);
  }

  Future<void> dispose() => _changes.close();
}
