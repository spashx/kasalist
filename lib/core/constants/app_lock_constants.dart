// RQ-SEC-005 / D-97
// Constants of the optional app lock.
// Generated with Claude Code

/// App lock constants -- RQ-SEC-005 / D-97.
abstract final class AppLockConstants {
  AppLockConstants._();

  /// Time the app may stay in background before it locks again.
  static const Duration backgroundGracePeriod = Duration(seconds: 60);
}
