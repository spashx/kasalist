// RQ-SEC-002 / RQ-SEC-003 / RQ-NFR-005 / DEC-DAT-012
// Moves v1.0 files out of the user-visible Documents folder into the
// private support directory, encrypting legacy media on the way.
// Generated with Claude Code

import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/entities/media_attachment.dart';
import '../../domain/services/media_store.dart';
import '../database/app_database.dart';
import '../media/media_paths.dart';

/// Outcome of [LegacyStorageMigrator.migrateMedia].
/// RQ-SEC-002 / RQ-SEC-003 / RQ-NFR-005
class LegacyMediaReport {
  const LegacyMediaReport({required this.migrated, required this.missing});

  /// Files moved into the encrypted store.
  final int migrated;

  /// Rows whose legacy file no longer existed (key rewritten anyway).
  final int missing;
}

/// One-shot, idempotent relocation of v1.0 storage -- ADR-DAT-004 DEC-DAT-012.
/// RQ-SEC-002 / RQ-SEC-003 / RQ-NFR-005
class LegacyStorageMigrator {
  const LegacyStorageMigrator();

  /// SQLite companion files that must move with the database file.
  static const List<String> _companionSuffixes = ['-wal', '-shm', '-journal'];

  static const String _missingFilePrefix = 'missing_';

  /// Moves `<legacyDir>/flutins.db` (and its companions) to [targetDir]
  /// when the target does not exist yet. Returns true when a move happened.
  /// RQ-SEC-002 / RQ-SEC-003 / RQ-NFR-005
  Future<bool> relocateDatabaseFile({
    required String legacyDir,
    required String targetDir,
    String fileName = AppDatabaseConstants.databaseFileName,
  }) async {
    if (p.equals(legacyDir, targetDir)) return false;
    final legacy = File(p.join(legacyDir, fileName));
    final target = File(p.join(targetDir, fileName));
    if (!await legacy.exists() || await target.exists()) return false;

    await Directory(targetDir).create(recursive: true);
    await _move(legacy, target.path);
    for (final suffix in _companionSuffixes) {
      final companion = File('${legacy.path}$suffix');
      if (await companion.exists()) {
        await _move(companion, '${target.path}$suffix');
      }
    }
    return true;
  }

  /// Imports every media file still referenced by an absolute v1.0 path
  /// into [store] and rewrites its row with the new storage key.
  ///
  /// Only files referenced by the database are touched (never a folder).
  /// RQ-SEC-002 / RQ-SEC-003 / RQ-NFR-005
  Future<LegacyMediaReport> migrateMedia(
    AppDatabase db,
    MediaStore store,
  ) async {
    var migrated = 0;
    var missing = 0;
    for (final row in await db.mediaDao.getAllAttachments()) {
      if (!MediaPaths.isLegacyAbsolutePath(row.filePath)) continue;

      try {
        final source = File(row.filePath);
        if (await source.exists()) {
          final key = await store.importLegacyFile(
            row.filePath,
            itemId: row.itemId,
            type: MediaType.values.byName(row.type),
          );
          // Row first, then the source: a crash in between loses nothing.
          await db.mediaDao.updateFilePath(row.id, key);
          await source.delete();
          migrated++;
        } else {
          // Keep the row (RQ-NFR-005) with a key that resolves to no file,
          // so the UI shows the broken-image placeholder as v1.0 did.
          final key = MediaPaths.buildKey(
            row.itemId,
            '$_missingFilePrefix${row.id}${p.extension(row.filePath)}',
          );
          await db.mediaDao.updateFilePath(row.id, key);
          missing++;
        }
      } on Object {
        // D11: one unreadable legacy file must not stop the others; the row
        // stays unchanged and is retried at the next start.
        continue;
      }
    }
    return LegacyMediaReport(migrated: migrated, missing: missing);
  }

  /// Renames [source] to [targetPath], copying then deleting when the two
  /// paths are on different volumes.
  /// RQ-SEC-002 / RQ-SEC-003 / RQ-NFR-005
  static Future<void> _move(File source, String targetPath) async {
    try {
      await source.rename(targetPath);
    } on FileSystemException {
      await source.copy(targetPath);
      await source.delete();
    }
  }
}
