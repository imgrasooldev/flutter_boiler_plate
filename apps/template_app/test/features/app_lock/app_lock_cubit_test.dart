import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:template_app/features/app_lock/data/biometric_auth.dart';
import 'package:template_app/features/app_lock/presentation/app_lock_cubit.dart';

class _FakeBiometric implements BiometricAuth {
  bool available = true;
  bool succeeds = true;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate(String reason) async => succeeds;
}

void main() {
  late _FakeBiometric biometric;
  late InMemoryPreferencesStore prefs;
  late FixedClock clock;
  late AppLockCubit lock;

  setUp(() {
    biometric = _FakeBiometric();
    prefs = InMemoryPreferencesStore();
    clock = FixedClock(DateTime.utc(2026, 12, 4));
    lock = AppLockCubit(auth: biometric, prefs: prefs, clock: clock);
  });

  tearDown(() => lock.close());

  test('off by default: never locks', () async {
    await lock.load();
    lock
      ..appPaused()
      ..appResumed();
    expect(lock.state.locked, isFalse);
  });

  test('turning it on needs a successful check first', () async {
    await lock.load();
    biometric.succeeds = false;

    await lock.setEnabled(value: true, reason: 'r');

    expect(lock.state.enabled, isFalse);
  });

  test(
    'locks on start and after 30 s away, not after a quick switch',
    () async {
      await prefs.setBool('app_lock.enabled', value: true);
      await lock.load();
      expect(lock.state.locked, isTrue);

      await lock.unlock('r');
      expect(lock.state.locked, isFalse);

      lock.appPaused();
      clock.advance(const Duration(seconds: 5));
      lock.appResumed();
      expect(lock.state.locked, isFalse);

      lock.appPaused();
      clock.advance(const Duration(seconds: 31));
      lock.appResumed();
      expect(lock.state.locked, isTrue);
    },
  );

  test('a device without biometrics ignores a stale setting', () async {
    await prefs.setBool('app_lock.enabled', value: true);
    biometric.available = false;
    await lock.load();
    expect(lock.state.locked, isFalse);
  });
}
