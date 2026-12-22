// RQ-DAT-001 / RQ-OBJ-001 / RQ-OBJ-019 / DEC-DAT-010
// Drift table definition for inventory items.

import 'package:drift/drift.dart';

/// Persisted columns for an inventory item -- RQ-OBJ-001.
///
/// @DataClassName('ItemRow') prevents collision with the domain entity Item.
/// Timestamps are stored as milliseconds since epoch (integer) so that
/// the schema has no platform-specific date type dependency.
@DataClassName('ItemRow')
class Items extends Table {
  // RQ-OBJ-001
  TextColumn get id => text()();
  // RQ-OBJ-001
  TextColumn get name => text()();
  // RQ-OBJ-001
  TextColumn get category => text()();

  /// Milliseconds since epoch (UTC) -- RQ-OBJ-001: acquisitionDate.
  IntColumn get acquisitionDate => integer()();

  /// Optional serial number (RQ-OBJ-001).
  TextColumn get serialNumber => text().nullable()();

  /// Milliseconds since epoch (UTC).
  /// RQ-OBJ-001
  IntColumn get createdAt => integer()();

  // -- Schema v2 (DEC-DAT-010 / RQ-OBJ-001 amendment) -- all nullable ---------------

  TextColumn get brand => text().nullable()();
  // RQ-OBJ-001
  TextColumn get model => text().nullable()();

  /// Purchase price in minor units (RQ-OBJ-019 / DEC-NFR-016).
  IntColumn get purchasePriceCents => integer().nullable()();

  /// Replacement value in minor units (RQ-OBJ-019 / DEC-NFR-016).
  IntColumn get replacementValueCents => integer().nullable()();

  // RQ-OBJ-001
  TextColumn get purchasePlace => text().nullable()();
  // RQ-OBJ-001
  TextColumn get room => text().nullable()();

  /// ItemCondition.name (DEC-DAT-014).
  /// RQ-OBJ-001
  TextColumn get itemCondition => text().nullable()();

  /// Milliseconds since epoch (UTC) -- RQ-OBJ-020.
  IntColumn get warrantyEndDate => integer().nullable()();

  // RQ-OBJ-001
  TextColumn get notes => text().nullable()();

  /// Milliseconds since epoch (UTC).
  /// RQ-OBJ-001
  IntColumn get updatedAt => integer()();

  // RQ-OBJ-001
  @override
  Set<Column> get primaryKey => {id};
}
