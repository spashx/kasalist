// RQ-SEC-005 / DEC-SEC-001 / D13
// DeviceAuthenticator implemented with the local_auth plugin.
// Generated with Claude Code

import 'package:local_auth/local_auth.dart';

import '../../domain/services/device_authenticator.dart';

/// Biometric OR device credential authentication -- RQ-SEC-005 / DEC-SEC-001.
class LocalAuthDeviceAuthenticator implements DeviceAuthenticator {
  LocalAuthDeviceAuthenticator([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  // RQ-SEC-005
  @override
  Future<bool> isSupported() async {
    try {
      return await _auth.isDeviceSupported();
    } on Object {
      // Includes MissingPluginException (no plugin on this platform).
      return false;
    }
  }

  // RQ-SEC-005
  @override
  Future<bool> authenticate(String reason) async {
    try {
      // biometricOnly defaults to false -> the device PIN / pattern is
      // accepted as fallback (DEC-SEC-001).
      return await _auth.authenticate(localizedReason: reason);
    } on Object {
      // PlatformException, LocalAuthException, MissingPluginException...:
      // any failure means "not authenticated" (D13).
      return false;
    }
  }
}
