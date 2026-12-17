// RQ-SET-003 / DEC-DAT-010 / DEC-DAT-013
// Key/value table holding user settings inside the encrypted database.
// Generated with Claude Code

import 'package:drift/drift.dart';

/// One user setting per row -- RQ-SET-003 / DEC-DAT-013.
///
/// Values are string-encoded by SettingsRepositoryImpl; unknown keys are
/// ignored, so adding a setting never requires a schema migration.
@DataClassName('AppSettingRow')
class AppSettingsEntries extends Table {
  @override
  String get tableName => 'app_settings';

  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
