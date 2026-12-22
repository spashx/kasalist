// RQ-OBJ-001 / RQ-OBJ-002 / RQ-OBJ-003 / RQ-OBJ-019 / RQ-SCR-006 / DEC-NFR-018
// Unit tests for the Item domain entity.
// Generated with Claude Code

import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/entities/item_condition.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/value_objects/money.dart';

import '../../helpers/item_factory.dart';

// RQ-OBJ-001 / RQ-OBJ-002 / RQ-OBJ-003 / RQ-OBJ-019 / RQ-SCR-006
void main() {
  group('Item entity -- RQ-OBJ-001 / RQ-OBJ-002 / RQ-OBJ-003', () {
    final baseItem = Item(
      id: 'item-1',
      name: 'MacBook Pro',
      category: 'Electronics',
      acquisitionDate: DateTime(2024, 1, 15),
      tagIds: const [],
      customProperties: const {},
      mediaAttachments: const [],
      createdAt: DateTime(2024, 1, 15),
      updatedAt: DateTime(2024, 1, 15),
    );

    test(
      // Given two Items with the same id
      // When equality is evaluated
      // Then they are considered equal regardless of other field values
      'Items with the same id are equal -- RQ-OBJ-001',
      () {
        final other = baseItem.copyWith(name: 'Different Name');
        expect(baseItem, equals(other));
        expect(baseItem.hashCode, equals(other.hashCode));
      },
    );

    test(
      // Given two Items with different ids
      // When equality is evaluated
      // Then they are not equal
      'Items with different ids are not equal',
      () {
        final other = baseItem.copyWith(id: 'item-2');
        expect(baseItem, isNot(equals(other)));
      },
    );

    test(
      // Given an Item
      // When copyWith is called with a new name
      // Then the copy has the new name and all other fields unchanged
      'copyWith replaces only the specified fields',
      () {
        final updated = baseItem.copyWith(name: 'MacBook Air');
        expect(updated.name, 'MacBook Air');
        expect(updated.id, baseItem.id);
        expect(updated.category, baseItem.category);
        expect(updated.acquisitionDate, baseItem.acquisitionDate);
      },
    );

    test(
      // Given an Item created without a serialNumber
      // When serialNumber is read
      // Then it is null (RQ-OBJ-001: serialNumber is optional)
      'serialNumber is null when not provided -- RQ-OBJ-001',
      () {
        expect(baseItem.serialNumber, isNull);
      },
    );

    test(
      // Given an Item
      // When custom properties are set with two key/value pairs
      // Then both pairs are accessible via customProperties -- RQ-OBJ-003
      'customProperties stores per-item key/value pairs -- RQ-OBJ-003',
      () {
        final item = baseItem.copyWith(
          customProperties: {'Color': 'Space Gray', 'Warranty': '2 years'},
        );
        expect(item.customProperties['Color'], 'Space Gray');
        expect(item.customProperties['Warranty'], '2 years');
        expect(item.customProperties.length, 2);
      },
    );

    test(
      // Given an Item
      // When tagIds are set to two tag identifiers
      // Then both identifiers are present and the list length is 2 -- RQ-OBJ-002
      'tagIds associates reusable tags with an item -- RQ-OBJ-002',
      () {
        final item = baseItem.copyWith(
          tagIds: ['tag-electronics', 'tag-apple'],
        );
        expect(item.tagIds, contains('tag-electronics'));
        expect(item.tagIds, contains('tag-apple'));
        expect(item.tagIds.length, 2);
      },
    );

    test(
      // Given an Item
      // When a MediaAttachment is added to mediaAttachments
      // Then it is accessible through the item
      'mediaAttachments are accessible on the item -- RQ-OBJ-001',
      () {
        final attachment = MediaAttachment(
          id: 'att-1',
          itemId: 'item-1',
          type: MediaType.photo,
          fileName: 'photo.jpg',
          storageKey: '/storage/photo.jpg',
          isMainPhoto: true,
          createdAt: DateTime(2024, 1, 15),
        );
        final item = baseItem.copyWith(mediaAttachments: [attachment]);
        expect(item.mediaAttachments.length, 1);
        expect(item.mediaAttachments.first.isMainPhoto, isTrue);
      },
    );
  });

  _v2Tests();
}

// ---------------------------------------------------------------------------
// v2.0 fields -- RQ-OBJ-001 / RQ-OBJ-019 / RQ-SCR-006 / DEC-NFR-018
// ---------------------------------------------------------------------------

const _purchaseCents = 10000;
const _replacementCents = 25000;
const _brandName = 'Apple';
const _roomName = 'Office';

// RQ-OBJ-001 / RQ-OBJ-002 / RQ-OBJ-003 / RQ-OBJ-019 / RQ-SCR-006
void _v2Tests() {
  final base = makeItem();

  group('Item v2 value rule -- RQ-SCR-006 / DEC-NFR-018', () {
    test(
      'Given replacement and purchase, When value read, Then replacement',
      () {
        final item = makeItem(
          purchasePrice: const Money(_purchaseCents),
          replacementValue: const Money(_replacementCents),
        );
        expect(item.value, const Money(_replacementCents));
      },
    );

    test('Given only purchase, When value read, Then purchase', () {
      final item = makeItem(purchasePrice: const Money(_purchaseCents));
      expect(item.value, const Money(_purchaseCents));
    });

    test('Given no amounts, When value read, Then zero', () {
      expect(base.value, Money.zero);
    });
  });

  group('Item.mainPhoto -- RQ-OBJ-001', () {
    test('Given no attachments, When mainPhoto read, Then null', () {
      expect(base.mainPhoto, isNull);
    });

    test('Given a flagged photo, When mainPhoto read, Then returns it', () {
      final main = makeAttachment(id: 'main', isMainPhoto: true);
      final item = makeItem(
        mediaAttachments: [
          makeAttachment(id: 'other'),
          main,
        ],
      );
      expect(item.mainPhoto, main);
    });

    test('Given a flagged document, When mainPhoto read, Then null', () {
      final doc = makeAttachment(
        id: 'doc',
        type: MediaType.document,
        isMainPhoto: true,
      );
      expect(makeItem(mediaAttachments: [doc]).mainPhoto, isNull);
    });
  });

  group('Item.copyWith v2 nullable fields -- RQ-OBJ-001', () {
    final full = base.copyWith(
      brand: _brandName,
      model: 'M3',
      purchasePrice: const Money(_purchaseCents),
      replacementValue: const Money(_replacementCents),
      purchasePlace: 'Store',
      room: _roomName,
      condition: ItemCondition.good,
      warrantyEndDate: DateTime(2026),
      notes: 'note',
      serialNumber: 'SN1',
    );

    test('Given a full item, When fields omitted, Then all are kept', () {
      final copy = full.copyWith(name: 'Other');
      expect(copy.brand, _brandName);
      expect(copy.model, 'M3');
      expect(copy.purchasePrice, const Money(_purchaseCents));
      expect(copy.replacementValue, const Money(_replacementCents));
      expect(copy.purchasePlace, 'Store');
      expect(copy.room, _roomName);
      expect(copy.condition, ItemCondition.good);
      expect(copy.warrantyEndDate, DateTime(2026));
      expect(copy.notes, 'note');
      expect(copy.serialNumber, 'SN1');
    });

    test('Given a full item, When null passed, Then fields are cleared', () {
      final copy = full.copyWith(
        brand: null,
        model: null,
        purchasePrice: null,
        replacementValue: null,
        purchasePlace: null,
        room: null,
        condition: null,
        warrantyEndDate: null,
        notes: null,
        serialNumber: null,
      );
      expect(copy.brand, isNull);
      expect(copy.model, isNull);
      expect(copy.purchasePrice, isNull);
      expect(copy.replacementValue, isNull);
      expect(copy.purchasePlace, isNull);
      expect(copy.room, isNull);
      expect(copy.condition, isNull);
      expect(copy.warrantyEndDate, isNull);
      expect(copy.notes, isNull);
      expect(copy.serialNumber, isNull);
    });
  });
}
