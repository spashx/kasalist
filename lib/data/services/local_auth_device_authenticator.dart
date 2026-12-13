// RQ-SEC-005 / D-96
// DeviceAuthenticator implemented with the local_auth plugin.
// Generated with Claude Code

import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

import '../../domain/services/device_authenticator.dart';

/// Biometric OR device credential authentication -- RQ-SEC-005 / D-96.
class LocalAuthDeviceAuthenticator implements DeviceAuthenticator {
  LocalAuthDeviceAuthenticator([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isSupported() async {
    try {
      return await _auth.isDeviceSupported();
    } on PlatformException {
      return false;
    } on LocalAuthException {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      // biometricOnly defaults to false -> the device PIN / pattern is
      // accepted as fallback (D-96).
      return await _auth.authenticate(localizedReason: reason);
    } on PlatformException {
      return false;
    } on LocalAuthException {
      return false;
    }
  }
}
