import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';

class AppLockState extends Equatable {
  const new({
    this.kind = BiometricKind.none,
    this.enabled = false,
    this.locked = false,
    this.timeout = AppLockCubit.defaultTimeout,
    this.lastResult,
  });

  /// What the device has set up: face, fingerprint, screen lock or nothing.
  /// Lets a screen say "Face ID" instead of "fingerprint".
  final BiometricKind kind;
  final bool enabled;
  final bool locked;

  /// Time in the background before the app locks again.
  final Duration timeout;

  /// How the last check ended — `lockedOut` or `notSetUp` are worth telling
  /// the person about; `null` before the first check.
  final VerificationResult? lastResult;

  /// The device can do biometrics or a screen lock at all.
  bool get available => kind.isAvailable;

  AppLockState copyWith({
    BiometricKind? kind,
    bool? enabled,
    bool? locked,
    Duration? timeout,
    VerificationResult? lastResult,
  }) => AppLockState(
    kind: kind ?? this.kind,
    enabled: enabled ?? this.enabled,
    locked: locked ?? this.locked,
    timeout: timeout ?? this.timeout,
    lastResult: lastResult ?? this.lastResult,
  );

  @override
  List<Object?> get props => [kind, enabled, locked, timeout, lastResult];
}

/// Locks the app on start and after [AppLockState.timeout] in the
/// background, when the user switched it on. Purely local: works the same
/// in every data mode.
class AppLockCubit extends Cubit<AppLockState> {
  new({required this._verifier, required this._prefs, required this._clock})
    : super(const AppLockState());

  static const defaultTimeout = Duration(seconds: 30);

  /// Sensible choices for a "lock after" setting.
  static const timeoutChoices = [
    Duration.zero,
    Duration(seconds: 30),
    Duration(minutes: 1),
    Duration(minutes: 5),
  ];

  static const _enabledKey = 'app_lock.enabled';
  static const _timeoutKey = 'app_lock.timeout_seconds';

  final UserVerifier _verifier;
  final PreferencesStore _prefs;
  final Clock _clock;
  DateTime? _pausedAt;

  Future<void> load() async {
    final kind = await _verifier.kind();
    final enabled =
        kind.isAvailable && (await _prefs.getBool(_enabledKey) ?? false);
    final seconds = int.tryParse(await _prefs.getString(_timeoutKey) ?? '');
    emit(
      AppLockState(
        kind: kind,
        enabled: enabled,
        locked: enabled,
        timeout: seconds == null ? defaultTimeout : Duration(seconds: seconds),
      ),
    );
  }

  /// Switching on asks for a fingerprint first, so nobody locks themselves
  /// out with a sensor that does not work.
  Future<void> setEnabled({required bool value, required String reason}) async {
    if (value) {
      final result = await _verifier.verify(reason);
      if (!result.isVerified) {
        emit(state.copyWith(lastResult: result));
        return;
      }
    }
    await _prefs.setBool(_enabledKey, value: value);
    emit(state.copyWith(enabled: value, locked: false));
  }

  Future<void> setTimeout(Duration timeout) async {
    await _prefs.setString(_timeoutKey, '${timeout.inSeconds}');
    emit(state.copyWith(timeout: timeout));
  }

  Future<void> unlock(String reason) async {
    if (!state.locked) return;
    final result = await _verifier.verify(reason);
    emit(state.copyWith(locked: !result.isVerified, lastResult: result));
  }

  void appPaused() => _pausedAt = _clock.nowUtc();

  void appResumed() {
    final pausedAt = _pausedAt;
    _pausedAt = null;
    if (!state.enabled || pausedAt == null) return;
    if (_clock.nowUtc().difference(pausedAt) >= state.timeout) {
      emit(state.copyWith(locked: true));
    }
  }
}
