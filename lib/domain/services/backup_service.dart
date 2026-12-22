// RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003 / DEC-BCK-001 / DEC-BCK-003 / DEC-BCK-004
// Domain contract of the encrypted backup and restore feature.
// Pure Dart -- no dependency on Flutter or any infrastructure package.
// Generated with Claude Code

/// Constants shared by the backup feature -- RQ-BCK-001 / DEC-BCK-002.
abstract final class BackupConstants {
  BackupConstants._();

  /// Minimum password length, entered twice (RQ-BCK-001 / DEC-BCK-002).
  static const int minPasswordLength = 8;

  /// File extension of a backup, without the dot (DEC-BCK-001).
  static const String fileExtension = 'flutinsbackup';
}

/// Plaintext description of a backup file -- RQ-BCK-002 / DEC-BCK-001.
///
/// Holds no inventory data: only counters and format information.
class BackupManifest {
  const BackupManifest({
    required this.formatVersion,
    required this.createdAt,
    required this.appVersion,
    required this.itemCount,
    required this.mediaCount,
  });

  final int formatVersion;
  final DateTime createdAt;
  final String appVersion;
  final int itemCount;
  final int mediaCount;
}

/// The password does not open the backup -- RQ-BCK-003.
class BackupWrongPasswordException implements Exception {
  const BackupWrongPasswordException();

  // RQ-BCK-003
  @override
  String toString() => 'BackupWrongPasswordException';
}

/// The file is not a backup, has an unsupported version or is damaged
/// -- RQ-BCK-003.
class BackupInvalidFileException implements Exception {
  const BackupInvalidFileException(this.reason);

  final String reason;

  // RQ-BCK-003
  @override
  String toString() => 'BackupInvalidFileException: $reason';
}

/// Encrypted backup and restore -- RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003.
abstract interface class BackupService {
  /// Writes an encrypted backup into the temporary directory and returns
  /// its path (RQ-BCK-001 / DEC-BCK-003).
  Future<String> createBackup(String password);

  /// Reads the plaintext manifest of the backup at [path]; throws
  /// [BackupInvalidFileException] for anything that is not a backup.
  /// RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  Future<BackupManifest> readManifest(String path);

  /// Replaces all current data with the backup at [path] -- all or nothing
  /// (RQ-BCK-002 / RQ-BCK-003 / DEC-BCK-004). Throws [BackupWrongPasswordException]
  /// or [BackupInvalidFileException] before anything is modified.
  Future<void> restore(String path, String password);
}
