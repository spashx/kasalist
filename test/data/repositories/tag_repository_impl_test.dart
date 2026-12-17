// RQ-TAG-006 / RQ-TAG-004 / DEC-SCR-012
// Tests for TagRepositoryImpl.watchTagUsage against an in-memory database.
// Generated with Claude Code

import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/repositories/item_repository_impl.dart';
import 'package:flutins/data/repositories/tag_repository_impl.dart';
import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/entities/tag.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_database.dart';

// RQ-TAG-006 / RQ-TAG-004
Item _item(String id, List<String> tagIds) => Item(
  id: id,
  name: 'Item $id',
  category: 'Electronics',
  acquisitionDate: DateTime.utc(2024, 6),
  tagIds: tagIds,
  mediaAttachments: const [],
  customProperties: const {},
  createdAt: DateTime.utc(2024, 6),
  updatedAt: DateTime.utc(2024, 6),
);

// RQ-TAG-006 / RQ-TAG-004
void main() {
  group('RQ-TAG-006 -- TagRepositoryImpl.watchTagUsage', () {
    late AppDatabase db;
    late TagRepositoryImpl tags;
    late ItemRepositoryImpl items;

    setUp(() async {
      db = createTestDatabase();
      tags = TagRepositoryImpl(db);
      items = ItemRepositoryImpl(db);
      await tags.saveTag(const Tag(id: 't1', name: 'One'));
      await tags.saveTag(const Tag(id: 't2', name: 'Two'));
      await tags.saveTag(const Tag(id: 't3', name: 'Unused'));
    });

    tearDown(() => db.close());

    test('Given items with tags, When watched, Then counts are per tag and '
        'unused tags are absent', () async {
      await items.saveItem(_item('i1', ['t1', 't2']));
      await items.saveItem(_item('i2', ['t1']));

      expect(await tags.watchTagUsage().first, {'t1': 2, 't2': 1});
    });

    test('Given a watched usage, When an association is removed, '
        'Then the map updates', () async {
      await items.saveItem(_item('i1', ['t1']));
      await items.saveItem(_item('i2', ['t1']));
      final expectation = expectLater(
        tags.watchTagUsage(),
        emitsInOrder([
          {'t1': 2},
          {'t1': 1},
        ]),
      );
      await Future<void>.delayed(Duration.zero);
      await items.saveItem(_item('i2', const []));
      await expectation;
    });

    test('Given a used tag, When the tag is deleted, Then it leaves the '
        'map (cascade, RQ-TAG-004)', () async {
      await items.saveItem(_item('i1', ['t1', 't2']));
      await tags.deleteTag('t1');

      expect(await tags.watchTagUsage().first, {'t2': 1});
    });
  });
}
