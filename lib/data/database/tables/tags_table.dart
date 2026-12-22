// RQ-DAT-001 / RQ-OBJ-002 / RQ-TAG-001
// Drift table definition for reusable tags.

import 'package:drift/drift.dart';

/// Persisted columns for a reusable tag -- RQ-OBJ-002 / RQ-TAG-001.
///
/// @DataClassName('TagRow') prevents collision with the domain entity Tag.
@DataClassName('TagRow')
class Tags extends Table {
  // RQ-OBJ-002 / RQ-TAG-001
  TextColumn get id => text()();
  // RQ-OBJ-002 / RQ-TAG-001
  TextColumn get name => text()();

  // RQ-OBJ-002 / RQ-TAG-001
  @override
  Set<Column> get primaryKey => {id};
}
