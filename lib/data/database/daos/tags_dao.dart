// RQ-TAG-001 / RQ-TAG-002 / RQ-TAG-003 / RQ-TAG-006 / DEC-DAT-005
// Drift DAO for tag rows and item-count queries.
// Scoped to Tags and ItemTags tables (DEC-DAT-005).

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/item_tags_table.dart';
import '../tables/tags_table.dart';

part 'tags_dao.g.dart';

// RQ-TAG-001 / RQ-TAG-002 / RQ-TAG-003 / RQ-TAG-006
@DriftAccessor(tables: [Tags, ItemTags])
class TagsDao extends DatabaseAccessor<AppDatabase> with _$TagsDaoMixin {
  TagsDao(super.db);

  /// Emits the full tag list whenever the tags table changes.
  /// RQ-TAG-001 / RQ-TAG-002 / RQ-TAG-003 / RQ-TAG-006
  Stream<List<TagRow>> watchTagRows() => select(tags).watch();

  /// Inserts or replaces [companion] in the tags table.
  /// RQ-TAG-001 / RQ-TAG-002 / RQ-TAG-003 / RQ-TAG-006
  Future<void> upsertTag(TagsCompanion companion) =>
      into(tags).insertOnConflictUpdate(companion);

  /// Permanently deletes the tag with [id].
  ///
  /// ON DELETE CASCADE on item_tags removes all associations automatically
  /// (RQ-TAG-004).
  Future<void> deleteTag(String id) =>
      (delete(tags)..where((t) => t.id.equals(id))).go();

  /// Emits tagId -> number of items, from one grouped query -- RQ-TAG-006.
  ///
  /// Tags with no item are absent from the map.
  Stream<Map<String, int>> watchTagUsage() {
    final count = itemTags.itemId.count();
    final query = selectOnly(itemTags)
      ..addColumns([itemTags.tagId, count])
      ..groupBy([itemTags.tagId]);
    return query.watch().map(
      (rows) => {
        for (final row in rows) row.read(itemTags.tagId)!: row.read(count) ?? 0,
      },
    );
  }

  /// Returns the number of items that reference the tag [tagId] -- RQ-TAG-003.
  Future<int> getItemCountForTag(String tagId) async {
    final count = itemTags.tagId.count();
    final query = selectOnly(itemTags)
      ..addColumns([count])
      ..where(itemTags.tagId.equals(tagId));
    final result = await query.getSingle();
    return result.read(count) ?? 0;
  }
}
