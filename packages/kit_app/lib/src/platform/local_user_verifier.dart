import 'package:flutter/foundation.dart';
import 'package:kit_core/kit_core.dart';
import 'package:local_auth/local_auth.dart';

/// [UserVerifier] on the platform's own prompt (`local_auth`): Face ID /
/// Touch ID on iOS, BiometricPrompt on Android, Windows Hello. The screen
/// lock is accepted as a fallback.
///
/// Needs `USE_BIOMETRIC` in the Android manifest, `NSFaceIDUsageDescription`
/// in iOS `Info.plist` and a `FlutterFragmentActivity` (all in the template).
class LocalUserVerifier implements UserVerifier {
  new([LocalAuthentication? auth]) : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<BiometricKind> kind() async {
    if (kIsWeb) return BiometricKind.none;
    try {
      if (!await _auth.isDeviceSupported()) return BiometricKind.none;
      final enrolled = await _auth.getAvailableBiometrics();
      return kindFrom(enrolled);
    } on Object {
      return BiometricKind.none;
    }
  }

  /// Face first (that is what the person will see), then fingerprint, iris.
  /// Android reports only `strong` / `weak` on many phones — those are shown
  /// as fingerprint, by far the most common sensor.
  @visibleForTesting
  static BiometricKind kindFrom(List<BiometricType> enrolled) {
    if (enrolled.contains(BiometricType.face)) return BiometricKind.face;
    if (enrolled.contains(BiometricType.fingerprint)) {
      return BiometricKind.fingerprint;
    }
    if (enrolled.contains(BiometricType.iris)) return BiometricKind.iris;
    if (enrolled.contains(BiometricType.strong) ||
        enrolled.contains(BiometricType.weak)) {
      return BiometricKind.fingerprint;
    }
    return BiometricKind.screenLock;
  }

  @override
  Future<VerificationResult> verify(String reason) async {
    if (kIsWeb) return VerificationResult.unavailable;
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        // Come back to the prompt if the app was backgrounded mid-check.
        persistAcrossBackgrounding: true,
      );
      return ok ? VerificationResult.verified : VerificationResult.failed;
    } on LocalAuthException catch (error) {
      return resultFor(error.code);
    } on Object {
      return VerificationResult.failed;
    }
  }

  @visibleForTesting
  static VerificationResult resultFor(LocalAuthExceptionCode code) =>
      switch (code) {
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout ||
        LocalAuthExceptionCode.userRequestedFallback =>
          VerificationResult.cancelled,
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout => VerificationResult.lockedOut,
        LocalAuthExceptionCode.noCredentialsSet ||
        LocalAuthExceptionCode.noBiometricsEnrolled =>
          VerificationResult.notSetUp,
        LocalAuthExceptionCode.noBiometricHardware =>
          VerificationResult.unavailable,
        _ => VerificationResult.failed,
      };
}
