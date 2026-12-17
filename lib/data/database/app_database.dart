// RQ-DAT-001 / RQ-DAT-002 / RQ-SEC-001 / RQ-NFR-005 / RQ-SET-003 / DEC-DAT-010
// Drift database class -- registers all tables and DAOs.
// The database file is opened with SQLCipher encryption in database_factory.dart.
// v2.0: schema version 2 with the v1 -> v2 migration (ADR-DAT-004 DEC-DAT-010).
// Generated with Claude Code (v2.0 changes)

import 'package:drift/drift.dart';

import 'daos/items_dao.dart';
import 'daos/media_dao.dart';
import 'daos/settings_dao.dart';
import 'daos/tags_dao.dart';
import 'tables/app_settings_table.dart';
import 'tables/item_custom_properties_table.dart';
import 'tables/item_tags_table.dart';
import 'tables/items_table.dart';
import 'tables/media_attachments_table.dart';
import 'tables/tags_table.dart';

part 'app_database.g.dart';

/// Database-scoped constants -- no inline literals anywhere in the data layer.
/// RQ-DAT-001 / RQ-DAT-002 / RQ-SEC-001 / RQ-NFR-005 / RQ-SET-003
abstract final class AppDatabaseConstants {
  AppDatabaseConstants._();

  /// Current schema version -- DEC-DAT-010 (v1: initial, v2: insurance fields,
  /// document type, sort order, settings table).
  static const int schemaVersion = 2;

  /// First schema version shipped with v2.0 of the application.
  static const int schemaVersionV2 = 2;

  static const String databaseFileName = 'flutins.db';
}

// RQ-DAT-001 / RQ-DAT-002 / RQ-SEC-001 / RQ-NFR-005 / RQ-SET-003
@DriftDatabase(
  tables: [
    Items,
    Tags,
    ItemTags,
    ItemCustomProperties,
    MediaAttachments,
    AppSettingsEntries,
  ],
  daos: [ItemsDao, TagsDao, MediaDao, SettingsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  // RQ-DAT-001 / RQ-DAT-002 / RQ-SEC-001 / RQ-NFR-005 / RQ-SET-003
  @override
  int get schemaVersion => AppDatabaseConstants.schemaVersion;

  /// Schema creation and upgrades -- RQ-NFR-005 / DEC-DAT-010.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) => m.createAll(),
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < AppDatabaseConstants.schemaVersionV2) {
        await _migrateToV2(m);
      }
    },
    beforeOpen: (OpeningDetails details) async {
      // RQ-TAG-004: cascades require foreign keys to be enforced.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// v1 -> v2: additive only, no existing data is modified (RQ-NFR-005).
  Future<void> _migrateToV2(Migrator m) async {
    await m.addColumn(items, items.brand);
    await m.addColumn(items, items.model);
    await m.addColumn(items, items.purchasePriceCents);
    await m.addColumn(items, items.replacementValueCents);
    await m.addColumn(items, items.purchasePlace);
    await m.addColumn(items, items.room);
    await m.addColumn(items, items.itemCondition);
    await m.addColumn(items, items.warrantyEndDate);
    await m.addColumn(items, items.notes);
    await m.addColumn(mediaAttachments, mediaAttachments.documentType);
    await m.addColumn(mediaAttachments, mediaAttachments.sortOrder);
    await m.createTable(appSettingsEntries);
    // ISS-007: v1 never enabled foreign keys, so deleted tags / items could
    // leave dangling association rows. Remove only rows whose parent is gone.
    for (final statement in _orphanCleanupStatements) {
      await customStatement(statement);
    }
  }

  static const List<String> _orphanCleanupStatements = [
    'DELETE FROM item_tags WHERE item_id NOT IN (SELECT id FROM items) '
        'OR tag_id NOT IN (SELECT id FROM tags)',
    'DELETE FROM item_custom_properties '
        'WHERE item_id NOT IN (SELECT id FROM items)',
    'DELETE FROM media_attachments '
        'WHERE item_id NOT IN (SELECT id FROM items)',
  ];
}
