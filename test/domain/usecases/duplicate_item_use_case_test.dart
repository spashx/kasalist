// RQ-OBJ-017 / DEC-NFR-021
// Unit tests for DuplicateItemUseCase with an in-memory database.
// Generated with Claude Code

import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/repositories/item_repository_impl.dart';
import 'package:flutins/data/repositories/tag_repository_impl.dart';
import 'package:flutins/domain/entities/tag.dart';
import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/entities/item_condition.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/usecases/duplicate_item_use_case.dart';
import 'package:flutins/domain/value_objects/money.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_media_store.dart';
import '../../helpers/test_database.dart';

const String _copyName = 'Lamp (copy)';
final DateTime _fixedNow = DateTime(2026, 3, 1, 10);

// RQ-OBJ-017
void main() {
  late AppDatabase db;
  late ItemRepositoryImpl repo;
  late FakeMediaStore media;
  late Item original;
  var counter = 0;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = createTestDatabase();
    repo = ItemRepositoryImpl(db);
    media = FakeMediaStore();
    counter = 0;
    media.files['orig/main.jpg'] = Uint8List.fromList([1]);
    media.files['orig/inv.pdf'] = Uint8List.fromList([2]);
    original = Item(
      id: 'orig',
      name: 'Lamp',
      category: 'Furniture',
      acquisitionDate: DateTime(2024, 5, 2),
      serialNumber: 'SN-1',
      tagIds: const ['t1'],
      customProperties: const {'Color': 'Red'},
      mediaAttachments: [
        MediaAttachment(
          id: 'a1',
          itemId: 'orig',
          type: MediaType.photo,
          fileName: 'main.jpg',
          storageKey: 'orig/main.jpg',
          isMainPhoto: true,
          createdAt: DateTime(2024),
        ),
        MediaAttachment(
          id: 'a2',
          itemId: 'orig',
          type: MediaType.document,
          fileName: 'inv.pdf',
          storageKey: 'orig/inv.pdf',
          isMainPhoto: false,
          createdAt: DateTime(2024),
          documentType: DocumentType.invoice,
          sortOrder: 3,
        ),
      ],
      createdAt: DateTime(2024),
      updatedAt: DateTime(2024),
      brand: 'Ikea',
      model: 'M1',
      purchasePrice: const Money(1500),
      replacementValue: const Money(2500),
      purchasePlace: 'Store',
      room: 'Salon',
      condition: ItemCondition.good,
      warrantyEndDate: DateTime(2027),
      notes: 'note',
    );
    await TagRepositoryImpl(db).saveTag(const Tag(id: 't1', name: 'Home'));
    await repo.saveItem(original);
  });

  tearDown(() => db.close());

  DuplicateItemUseCase useCase() => DuplicateItemUseCase(
    repo,
    media,
    newId: () => 'new-${counter++}',
    now: () => _fixedNow,
  );

  group('DuplicateItemUseCase -- RQ-OBJ-017', () {
    test('Given an item, When duplicating, Then fields are copied, serial '
        'cleared and name set', () async {
      final copy = await useCase()(original, copyName: _copyName);
      final saved = await repo.getItemById(copy.id);

      expect(saved, isNotNull);
      expect(saved!.id, isNot(original.id));
      expect(saved.name, _copyName);
      expect(saved.serialNumber, isNull);
      expect(saved.category, original.category);
      expect(saved.brand, 'Ikea');
      expect(saved.model, 'M1');
      expect(saved.purchasePrice, const Money(1500));
      expect(saved.replacementValue, const Money(2500));
      expect(saved.room, 'Salon');
      expect(saved.condition, ItemCondition.good);
      expect(saved.notes, 'note');
      expect(saved.tagIds, ['t1']);
      expect(saved.customProperties, {'Color': 'Red'});
      expect(saved.createdAt.isAtSameMomentAs(_fixedNow), isTrue);
      expect(saved.updatedAt.isAtSameMomentAs(_fixedNow), isTrue);
      expect((await repo.getItemById('orig'))!.serialNumber, 'SN-1');
    });

    test('Given media, When duplicating, Then files are copied into the new '
        'item folder with new attachment ids', () async {
      final copy = await useCase()(original, copyName: _copyName);
      final saved = (await repo.getItemById(copy.id))!;

      expect(saved.mediaAttachments, hasLength(2));
      for (final a in saved.mediaAttachments) {
        expect(a.itemId, copy.id);
        expect(a.storageKey, startsWith('${copy.id}/'));
        expect(media.files.containsKey(a.storageKey), isTrue);
        expect(['a1', 'a2'], isNot(contains(a.id)));
      }
      final doc = saved.mediaAttachments.firstWhere(
        (a) => a.type == MediaType.document,
      );
      expect(doc.fileName, 'inv.pdf');
      expect(doc.documentType, DocumentType.invoice);
      expect(doc.sortOrder, 3);
      expect(saved.mainPhoto, isNotNull);
      expect(media.files.containsKey('orig/main.jpg'), isTrue);
    });
  });
}
