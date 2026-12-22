// RQ-NFR-009 / RQ-ABT-001 / TASK-NFR-017
// Build identification: the commit the application was built from, passed by
// the continuous integration with --dart-define=APP_COMMIT=<sha>.
// Generated with Claude Code

import 'dart:math' as math;

/// Build commit and About dialog version label -- RQ-NFR-009 / RQ-ABT-001.
abstract final class BuildInfo {
  BuildInfo._();

  /// Name of the compile-time variable holding the build commit.
  static const String commitVariable = 'APP_COMMIT';

  /// Commit the application was built from; empty for a local build.
  static const String commit = String.fromEnvironment(commitVariable);

  /// Number of commit characters shown, as in `git log --oneline`.
  static const int shortCommitLength = 7;

  /// "{version}+{build}", followed by " ({short commit})" when the build
  /// commit is known -- RQ-NFR-009 / RQ-ABT-001.
  static String versionLabel(
    String version,
    String buildNumber, {
    String commit = BuildInfo.commit,
  }) {
    final base = '$version+$buildNumber';
    if (commit.isEmpty) return base;
    final short = commit.substring(
      0,
      math.min(shortCommitLength, commit.length),
    );
    return '$base ($short)';
  }
}
