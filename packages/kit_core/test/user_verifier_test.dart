import 'package:kit_core/kit_core.dart';
import 'package:test/test.dart';

void main() {
  test('confirm passes only a verified person', () async {
    final verifier = FakeUserVerifier();
    expect(await verifier.confirm('Delete?'), isTrue);
    expect(verifier.reasons, ['Delete?']);

    verifier.nextResult = VerificationResult.cancelled;
    expect(await verifier.confirm('Delete?'), isFalse);

    verifier.nextResult = VerificationResult.lockedOut;
    expect(await verifier.confirm('Delete?'), isFalse);
  });

  test('a device with no lock at all is never blocked', () async {
    final verifier = FakeUserVerifier(deviceKind: BiometricKind.none);
    expect(await verifier.confirm('Delete?'), isTrue);
    expect(verifier.reasons, isEmpty);
    expect(await const NoUserVerifier().confirm('Delete?'), isTrue);
  });
}
