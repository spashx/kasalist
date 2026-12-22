// RQ-SET-003 / DEC-DAT-013
// Drift DAO for the app_settings key/value table.
// Generated with Claude Code

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/app_settings_table.dart';

part 'settings_dao.g.dart';

/// Data-access object for user settings -- RQ-SET-003 / DEC-DAT-013.
@DriftAccessor(tables: [AppSettingsEntries])
class SettingsDao extends DatabaseAccessor<AppDatabase>
    with _$SettingsDaoMixin {
  SettingsDao(super.db);

  /// Emits all setting rows whenever any of them changes.
  /// RQ-SET-003
  Stream<List<AppSettingRow>> watchAll() => select(appSettingsEntries).watch();

  /// Returns all setting rows.
  /// RQ-SET-003
  Future<List<AppSettingRow>> getAll() => select(appSettingsEntries).get();

  /// Replaces the whole settings set in one transaction: [values] are
  /// upserted and keys absent from [values] are deleted (cleared settings).
  /// RQ-SET-003
  Future<void> replaceAll(Map<String, String> values) {
    return transaction(() async {
      await (delete(
        appSettingsEntries,
      )..where((t) => t.key.isNotIn(values.keys))).go();
      for (final entry in values.entries) {
        await into(appSettingsEntries).insertOnConflictUpdate(
          AppSettingsEntriesCompanion.insert(
            key: entry.key,
            value: entry.value,
          ),
        );
      }
    });
  }
}
