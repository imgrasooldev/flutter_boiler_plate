/// What the device uses to prove the person holding it is its owner.
enum BiometricKind {
  face,
  fingerprint,
  iris,

  /// No biometrics enrolled, but a screen lock (PIN, pattern, passcode).
  screenLock,

  /// Nothing at all — the device cannot verify anyone.
  none;

  bool get isAvailable => this != none;
}

/// How a verification attempt ended.
enum VerificationResult {
  verified,

  /// The person closed the prompt.
  cancelled,

  /// Not recognised, or a system error.
  failed,

  /// Too many wrong attempts; the system blocks biometrics for a while (or
  /// until the screen lock is used).
  lockedOut,

  /// The device supports it but nothing is set up (no fingerprint, face or
  /// screen lock in the phone's settings).
  notSetUp,

  /// This platform or device cannot verify at all.
  unavailable;

  bool get isVerified => this == verified;
}

/// Fingerprint / face / screen-lock check, behind an interface so features,
/// tests and platforms without biometrics never touch a plugin.
///
/// Used by the app lock and before sensitive actions (deleting the account,
/// paying) — see `confirmIdentity` in the template app.
abstract interface class UserVerifier {
  /// The strongest method this device has set up right now.
  Future<BiometricKind> kind();

  /// Shows the system prompt with [reason]. The screen lock is accepted as a
  /// fallback, so people with a wet finger or a mask are not stuck.
  Future<VerificationResult> verify(String reason);
}

/// A device that cannot verify (web, tests that do not care).
class NoUserVerifier implements UserVerifier {
  const new();

  @override
  Future<BiometricKind> kind() async => BiometricKind.none;

  @override
  Future<VerificationResult> verify(String reason) async =>
      VerificationResult.unavailable;
}

/// Scripted [UserVerifier] for tests: set [deviceKind] and [nextResult].
class FakeUserVerifier implements UserVerifier {
  new({
    this.deviceKind = BiometricKind.fingerprint,
    this.nextResult = VerificationResult.verified,
  });

  BiometricKind deviceKind;
  VerificationResult nextResult;

  /// Every reason shown, in order.
  final reasons = <String>[];

  @override
  Future<BiometricKind> kind() async => deviceKind;

  @override
  Future<VerificationResult> verify(String reason) async {
    reasons.add(reason);
    return nextResult;
  }
}

/// The one line features use before a sensitive action:
///
/// ```dart
/// if (!await verifier.confirm('Delete your account?')) return;
/// ```
extension UserVerifierConfirm on UserVerifier {
  /// `true` when the person proved it is them — or when the device has no
  /// lock at all, so there is nothing to check (never block those users).
  Future<bool> confirm(String reason) async {
    if (!(await kind()).isAvailable) return true;
    return (await verify(reason)).isVerified;
  }
}
