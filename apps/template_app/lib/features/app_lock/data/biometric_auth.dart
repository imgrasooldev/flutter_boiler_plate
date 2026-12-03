import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

/// Fingerprint / face / device PIN. An interface so tests and unsupported
/// platforms never touch the plugin.
abstract interface class BiometricAuth {
  Future<bool> isAvailable();

  /// `true` only if the person proved it is them.
  Future<bool> authenticate(String reason);
}

class LocalBiometricAuth implements BiometricAuth {
  new([LocalAuthentication? auth]) : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isAvailable() async {
    if (kIsWeb) return false;
    try {
      return await _auth.isDeviceSupported();
    } on Object {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      // biometricOnly: false → the device PIN works as a fallback.
      return await _auth.authenticate(localizedReason: reason);
    } on Object {
      return false;
    }
  }
}
