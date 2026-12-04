import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:template_app/features/app_lock/presentation/app_lock_cubit.dart';

void main() {
  late FakeUserVerifier verifier;
  late InMemoryPreferencesStore prefs;
  late FixedClock clock;
  late AppLockCubit lock;

  setUp(() {
    verifier = FakeUserVerifier();
    prefs = InMemoryPreferencesStore();
    clock = FixedClock(DateTime.utc(2026, 12, 4));
    lock = AppLockCubit(verifier: verifier, prefs: prefs, clock: clock);
  });

  tearDown(() => lock.close());

  test('off by default: never locks', () async {
    await lock.load();
    lock
      ..appPaused()
      ..appResumed();
    expect(lock.state.locked, isFalse);
  });

  test('knows whether the device uses face or fingerprint', () async {
    verifier.deviceKind = BiometricKind.face;
    await lock.load();
    expect(lock.state.kind, BiometricKind.face);
    expect(lock.state.available, isTrue);
  });

  test('turning it on needs a successful check first', () async {
    await lock.load();
    verifier.nextResult = VerificationResult.cancelled;

    await lock.setEnabled(value: true, reason: 'r');

    expect(lock.state.enabled, isFalse);
    expect(lock.state.lastResult, VerificationResult.cancelled);
  });

  test(
    'a phone without a fingerprint or face set up reports notSetUp',
    () async {
      await lock.load();
      verifier.nextResult = VerificationResult.notSetUp;

      await lock.setEnabled(value: true, reason: 'r');

      expect(lock.state.lastResult, VerificationResult.notSetUp);
    },
  );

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

  test('the lock-after time is saved and used', () async {
    await prefs.setBool('app_lock.enabled', value: true);
    await lock.load();
    await lock.unlock('r');
    await lock.setTimeout(Duration.zero);

    lock
      ..appPaused()
      ..appResumed();
    expect(lock.state.locked, isTrue);

    final again = AppLockCubit(verifier: verifier, prefs: prefs, clock: clock);
    addTearDown(again.close);
    await again.load();
    expect(again.state.timeout, Duration.zero);
  });

  test('too many tries keeps it locked and says why', () async {
    await prefs.setBool('app_lock.enabled', value: true);
    await lock.load();
    verifier.nextResult = VerificationResult.lockedOut;

    await lock.unlock('r');

    expect(lock.state.locked, isTrue);
    expect(lock.state.lastResult, VerificationResult.lockedOut);
  });

  test('a device without biometrics ignores a stale setting', () async {
    await prefs.setBool('app_lock.enabled', value: true);
    verifier.deviceKind = BiometricKind.none;
    await lock.load();
    expect(lock.state.locked, isFalse);
  });
}
