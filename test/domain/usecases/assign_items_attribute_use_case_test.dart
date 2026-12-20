// RQ-SEL-006 / DEC-SEL-005 / RQ-OBJ-022 / DEC-OBJ-012
// Unit tests for AssignItemsAttributeUseCase with an in-memory database.
// Generated with Claude Code

import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/repositories/item_repository_impl.dart';
import 'package:flutins/data/repositories/tag_repository_impl.dart';
import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/entities/tag.dart';
import 'package:flutins/domain/usecases/assign_items_attribute_use_case.dart';
import 'package:flutins/domain/value_objects/money.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/item_factory.dart';
import '../../helpers/test_database.dart';

final DateTime _fixedNow = DateTime.utc(2026, 12, 19, 10);
const String _office = 'Office';
const String _gift = 'gift';
const String _insured = 'insured';

/// Repository whose read of [deletedOnRead] lets a deferred deletion commit
/// right after it (the deletion lands between the read and the save)
/// -- RQ-SEL-006 / RQ-OBJ-022 / DEC-OBJ-012.
class _DeletingOnReadRepository extends ItemRepositoryImpl {
  _DeletingOnReadRepository(super.db, this.deletedOnRead);

  final String deletedOnRead;

  // RQ-SEL-006 / RQ-OBJ-022
  @override
  Future<Item?> getItemById(String id) async {
    final item = await super.getItemById(id);
    if (id == deletedOnRead) await deleteItems([id]);
    return item;
  }
}

// RQ-SEL-006 / DEC-SEL-005
void main() {
  late AppDatabase db;
  late ItemRepositoryImpl repo;
  late AssignItemsAttributeUseCase useCase;
  late Item camera;
  late Item drill;
  late Item lamp;

  setUp(() async {
    db = createTestDatabase();
    repo = ItemRepositoryImpl(db);
    final tags = TagRepositoryImpl(db);
    await tags.saveTag(const Tag(id: _gift, name: 'Gift'));
    await tags.saveTag(const Tag(id: _insured, name: 'Insured'));
    camera = makeItem(
      id: 'camera',
      name: 'Camera',
      room: 'Garage',
      purchasePrice: const Money(12000),
    ).copyWith(tagIds: const [_gift], notes: 'Kept in its bag');
    drill = makeItem(id: 'drill', name: 'Drill', category: 'Tools');
    lamp = makeItem(id: 'lamp', name: 'Lamp', category: 'Furniture');
    for (final item in [camera, drill, lamp]) {
      await repo.saveItem(item);
    }
    useCase = AssignItemsAttributeUseCase(repo, now: () => _fixedNow);
  });

  tearDown(() => db.close());

  group('RQ-SEL-006 / RQ-OBJ-022 items pending deletion (TASK-NFR-015)', () {
    test('Given "Lamp" pending deletion, When the room "Office" is assigned to '
        'the three items, Then "Lamp" is skipped and the two others are '
        'updated (DEC-OBJ-012)', () async {
      final count = await useCase.call(
        const ['camera', 'drill', 'lamp'],
        const RoomAssignment(_office),
        isPendingDeletion: (id) => id == lamp.id,
      );

      expect(count, 2);
      expect((await repo.getItemById('camera'))!.room, _office);
      expect((await repo.getItemById('lamp'))!.room, lamp.room);
    });

    test('Given the deletion of "Lamp" committing between its read and its '
        'save, When a room is assigned, Then "Lamp" is not re-inserted '
        '(DEC-OBJ-012)', () async {
      final racing = _DeletingOnReadRepository(db, lamp.id);
      final count = await AssignItemsAttributeUseCase(
        racing,
        now: () => _fixedNow,
      ).call(
        const ['drill', 'lamp'],
        const RoomAssignment(_office),
        // Still pending until the deletion has completed (DEC-OBJ-012).
        isPendingDeletion: (id) => id == lamp.id,
      );

      expect(count, 1);
      expect(await repo.getItemById('lamp'), isNull);
    });
  });

  group('RQ-SEL-006 batch attribute assignment', () {
    test('Given three items, one in "Garage" tagged "Gift", When the room '
        '"Office" is assigned, Then the three items have the room "Office" '
        'and their other properties unchanged (DEC-SEL-005)', () async {
      final before = (await repo.getItemById('camera'))!;
      final count = await useCase.call(const [
        'camera',
        'drill',
        'lamp',
      ], const RoomAssignment(_office));

      expect(count, 3);
      final saved = (await repo.getItemById('camera'))!;
      expect(saved.room, _office);
      expect(saved.name, camera.name);
      expect(saved.category, camera.category);
      expect(saved.purchasePrice, camera.purchasePrice);
      expect(saved.notes, camera.notes);
      expect(saved.tagIds, const [_gift]);
      expect(saved.createdAt, before.createdAt);
      expect(saved.updatedAt, _fixedNow);
      expect((await repo.getItemById('drill'))!.room, _office);
      expect((await repo.getItemById('lamp'))!.room, _office);
    });

    test(
      'Given the selection, When the tag "Insured" is assigned, Then each '
      'item has it and the item tagged "Gift" keeps it (DEC-SEL-005)',
      () async {
        await useCase.call(const [
          'camera',
          'drill',
          'lamp',
        ], const TagAssignment(_insured));

        expect(
          (await repo.getItemById('camera'))!.tagIds,
          unorderedEquals(const [_gift, _insured]),
        );
        expect((await repo.getItemById('drill'))!.tagIds, const [_insured]);
        expect((await repo.getItemById('lamp'))!.tagIds, const [_insured]);
      },
    );

    test('Given an item already tagged "Gift", When "Gift" is assigned, Then '
        'the tag is not duplicated (DEC-SEL-005)', () async {
      await useCase.call(const ['camera'], const TagAssignment(_gift));

      expect((await repo.getItemById('camera'))!.tagIds, const [_gift]);
    });

    test(
      'Given two items, When the category "Office supplies" is assigned, '
      'Then only the category of those items changes (DEC-SEL-005)',
      () async {
        const category = 'Office supplies';
        await useCase.call(const [
          'drill',
          'lamp',
        ], const CategoryAssignment(category));

        expect((await repo.getItemById('drill'))!.category, category);
        expect((await repo.getItemById('lamp'))!.category, category);
        expect((await repo.getItemById('camera'))!.category, camera.category);
      },
    );

    test('Given a selection with an unknown id, When a room is assigned, Then '
        'the unknown id is skipped and not counted (DEC-SEL-005)', () async {
      final count = await useCase.call(const [
        'drill',
        'missing',
      ], const RoomAssignment(_office));

      expect(count, 1);
    });
  });

  group('RQ-SEL-006 assignment values', () {
    test('Given an item, When each assignment is applied, Then only its '
        'attribute changes (DEC-SEL-005)', () {
      expect(const RoomAssignment(_office).applyTo(drill).room, _office);
      expect(const CategoryAssignment('Tools').applyTo(lamp).category, 'Tools');
      expect(const TagAssignment(_insured).applyTo(drill).tagIds, const [
        _insured,
      ]);
    });
  });
}
