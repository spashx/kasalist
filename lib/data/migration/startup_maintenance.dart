// RQ-BCK-003 / RQ-SEC-002 / RQ-SEC-003 / RQ-SEC-004 / RQ-MED-005 / RQ-MED-006 / DEC-DAT-012 / DEC-MED-010 / RQ-MED-011
// Storage maintenance executed once at startup, before the first frame.
// Generated with Claude Code (v2.0 changes)

import '../../domain/services/media_store.dart';
import '../backup/restore_recovery.dart';
import '../database/app_database.dart';
import 'legacy_storage_migrator.dart';

/// Result of [StartupMaintenance.run], useful for logs and tests.
/// RQ-BCK-003 / RQ-SEC-002 / RQ-SEC-003 / RQ-SEC-004 / RQ-MED-005 / RQ-MED-006
class StartupMaintenanceReport {
  const StartupMaintenanceReport({
    required this.legacy,
    required this.garbageFilesRemoved,
  });

  final LegacyMediaReport legacy;
  final int garbageFilesRemoved;
}

/// Startup storage maintenance -- ADR-DAT-004 DEC-DAT-012 / ADR-MED-002 DEC-MED-010.
///
/// Order matters: an interrupted restore is recovered first (RQ-BCK-003),
/// then legacy media are imported so that their new keys are referenced
/// before garbage collection runs. Garbage collection never runs while a
/// restore marker or staging folder still exists.
class StartupMaintenance {
  const StartupMaintenance(
    this._db,
    this._store, {
    LegacyStorageMigrator migrator = const LegacyStorageMigrator(),
    RestoreRecovery? recovery,
  }) : _migrator = migrator,
       _recovery = recovery;

  final AppDatabase _db;
  final MediaStore _store;
  final LegacyStorageMigrator _migrator;
  final RestoreRecovery? _recovery;

  // RQ-BCK-003
  Future<StartupMaintenanceReport> run() async {
    final recovery = _recovery;
    var restoreSettled = true;
    if (recovery != null) {
      try {
        await recovery.recoverInterruptedRestore();
      } on Object {
        restoreSettled = false;
      }
      if (restoreSettled) restoreSettled = !await recovery.hasPendingState();
    }
    final legacy = await _migrator.migrateMedia(_db, _store);
    await _store.purgeTemp();
    if (!restoreSettled) {
      return StartupMaintenanceReport(legacy: legacy, garbageFilesRemoved: 0);
    }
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
