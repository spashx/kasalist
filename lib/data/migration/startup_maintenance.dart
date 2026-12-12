// RQ-SEC-002 / RQ-SEC-003 / RQ-SEC-004 / RQ-MED-005 / RQ-MED-006 / D-78 / D-88
// Storage maintenance executed once at startup, before the first frame.
// Generated with Claude Code

import '../../domain/services/media_store.dart';
import '../database/app_database.dart';
import 'legacy_storage_migrator.dart';

/// Result of [StartupMaintenance.run], useful for logs and tests.
class StartupMaintenanceReport {
  const StartupMaintenanceReport({
    required this.legacy,
    required this.garbageFilesRemoved,
  });

  final LegacyMediaReport legacy;
  final int garbageFilesRemoved;
}

/// Startup storage maintenance -- ADR-017 D-78 / ADR-019 D-88.
///
/// Order matters: legacy media are imported first so that their new keys
/// are referenced before garbage collection runs.
class StartupMaintenance {
  const StartupMaintenance(
    this._db,
    this._store, {
    LegacyStorageMigrator migrator = const LegacyStorageMigrator(),
  }) : _migrator = migrator;

  final AppDatabase _db;
  final MediaStore _store;
  final LegacyStorageMigrator _migrator;

  Future<StartupMaintenanceReport> run() async {
    final legacy = await _migrator.migrateMedia(_db, _store);
    await _store.purgeTemp();
    final referenced = {
      for (final row in await _db.mediaDao.getAllAttachments()) row.filePath,
    };
    final removed = await _store.collectGarbage(referenced);
    return StartupMaintenanceReport(
      legacy: legacy,
      garbageFilesRemoved: removed,
    );
  }
}
