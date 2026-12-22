// RQ-SEC-005 / DEC-SEC-001
// Domain-level interface for device authentication (biometrics or device PIN).
// Pure Dart -- no dependency on Flutter or any authentication plugin.
// Generated with Claude Code

/// Contract for authenticating the user with the device's own credentials --
/// RQ-SEC-005 / DEC-SEC-001.
///
/// The concrete implementation lives in lib/data/services/.
abstract interface class DeviceAuthenticator {
  /// Whether the device offers any authentication method (RQ-SEC-005).
  Future<bool> isSupported();

  /// Prompts the user; [reason] is shown by the system dialog.
  ///
  /// Returns `true` only on success; failure, cancellation and plugin errors
  /// all return `false` (RQ-SEC-005).
  Future<bool> authenticate(String reason);
}
