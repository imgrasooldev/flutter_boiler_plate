import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';

import '../data/biometric_auth.dart';

class AppLockState extends Equatable {
  const new({
    this.available = false,
    this.enabled = false,
    this.locked = false,
  });

  /// The device can do biometrics / PIN at all.
  final bool available;
  final bool enabled;
  final bool locked;

  AppLockState copyWith({bool? available, bool? enabled, bool? locked}) =>
      AppLockState(
        available: available ?? this.available,
        enabled: enabled ?? this.enabled,
        locked: locked ?? this.locked,
      );

  @override
  List<Object?> get props => [available, enabled, locked];
}

/// Locks the app on start and after [timeout] in the background, when the
/// user switched it on. Purely local: works the same in every data mode.
class AppLockCubit extends Cubit<AppLockState> {
  new({
    required this._auth,
    required this._prefs,
    required this._clock,
    this.timeout = const Duration(seconds: 30),
  }) : super(const AppLockState());

  static const _key = 'app_lock.enabled';

  final BiometricAuth _auth;
  final PreferencesStore _prefs;
  final Clock _clock;
  final Duration timeout;
  DateTime? _pausedAt;

  Future<void> load() async {
    final available = await _auth.isAvailable();
    final enabled = available && (await _prefs.getBool(_key) ?? false);
    emit(AppLockState(available: available, enabled: enabled, locked: enabled));
  }

  /// Switching on asks for a fingerprint first, so nobody locks themselves
  /// out with a sensor that does not work.
  Future<void> setEnabled({required bool value, required String reason}) async {
    if (value && !await _auth.authenticate(reason)) return;
    await _prefs.setBool(_key, value: value);
    emit(state.copyWith(enabled: value, locked: false));
  }

  Future<void> unlock(String reason) async {
    if (!state.locked) return;
    if (await _auth.authenticate(reason)) emit(state.copyWith(locked: false));
  }

  void appPaused() => _pausedAt = _clock.nowUtc();

  void appResumed() {
    final pausedAt = _pausedAt;
    _pausedAt = null;
    if (!state.enabled || pausedAt == null) return;
    if (_clock.nowUtc().difference(pausedAt) >= timeout) {
      emit(state.copyWith(locked: true));
    }
  }
}
