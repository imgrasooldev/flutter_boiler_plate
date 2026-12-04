import 'package:flutter_test/flutter_test.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';
import 'package:local_auth/local_auth.dart';

void main() {
  test('names the sensor the person will actually see', () {
    expect(
      LocalUserVerifier.kindFrom([
        BiometricType.fingerprint,
        BiometricType.face,
      ]),
      BiometricKind.face,
    );
    expect(
      LocalUserVerifier.kindFrom([BiometricType.fingerprint]),
      BiometricKind.fingerprint,
    );
    expect(
      LocalUserVerifier.kindFrom([BiometricType.strong]),
      BiometricKind.fingerprint,
    );
    expect(LocalUserVerifier.kindFrom([]), BiometricKind.screenLock);
  });

  test('turns plugin errors into results a screen can explain', () {
    expect(
      LocalUserVerifier.resultFor(LocalAuthExceptionCode.userCanceled),
      VerificationResult.cancelled,
    );
    expect(
      LocalUserVerifier.resultFor(LocalAuthExceptionCode.temporaryLockout),
      VerificationResult.lockedOut,
    );
    expect(
      LocalUserVerifier.resultFor(LocalAuthExceptionCode.biometricLockout),
      VerificationResult.lockedOut,
    );
    expect(
      LocalUserVerifier.resultFor(LocalAuthExceptionCode.noBiometricsEnrolled),
      VerificationResult.notSetUp,
    );
    expect(
      LocalUserVerifier.resultFor(LocalAuthExceptionCode.noBiometricHardware),
      VerificationResult.unavailable,
    );
    expect(
      LocalUserVerifier.resultFor(LocalAuthExceptionCode.deviceError),
      VerificationResult.failed,
    );
  });
}
