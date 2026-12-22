// RQ-OBJ-004 / RQ-OBJ-006 / RQ-OBJ-014 / RQ-OBJ-021 / DEC-LNG-003 / DEC-OBJ-009
// Unit tests for ItemValidator -- verifies mandatory-field enforcement.
// Generated with Claude Code

import 'package:flutter_test/flutter_test.dart';
import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/validation/item_validation.dart';

// ---------------------------------------------------------------------------
// Test fixtures
// ---------------------------------------------------------------------------

final _mainPhoto = MediaAttachment(
  id: 'photo-1',
  itemId: 'item-1',
  type: MediaType.photo,
  fileName: 'cover.jpg',
  storageKey: '/photos/cover.jpg',
  isMainPhoto: true,
  createdAt: DateTime.utc(2024),
);

/// A fully-valid Item that satisfies every mandatory-field constraint.
final _validItem = Item(
  id: 'item-1',
  name: 'MacBook Pro',
  category: 'Electronics',
  acquisitionDate: DateTime.utc(2024),
  tagIds: const [],
  customProperties: const {},
  mediaAttachments: [_mainPhoto],
  createdAt: DateTime.utc(2024),
  updatedAt: DateTime.utc(2024),
);

const String _keyColor = 'Color';
const String _keyWarranty = 'Warranty';

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

// RQ-OBJ-004 / RQ-OBJ-006 / RQ-OBJ-014 / RQ-OBJ-021 / DEC-OBJ-009
void main() {
  group('ItemValidator.validate -- RQ-OBJ-004', () {
    // -----------------------------------------------------------------------
    // Happy path
    // -----------------------------------------------------------------------

    test('Given a valid item with name, category, and a main photo, '
        'When validate is called, '
        'Then the error map is empty', () {
      // When
      final errors = ItemValidator.validate(_validItem);

      // Then
      expect(errors, isEmpty);
      expect(ItemValidator.isValid(_validItem), isTrue);
    });

    // -----------------------------------------------------------------------
    // Mandatory: name
    // -----------------------------------------------------------------------

    test('Given an item with a blank name, '
        'When validate is called, '
        'Then errors contain a name entry', () {
      // Given
      final item = _validItem.copyWith(name: '');

      // When
      final errors = ItemValidator.validate(item);

      // Then
      expect(errors.containsKey(ItemMandatoryFields.name), isTrue);
    });

    test('Given an item whose name is only whitespace, '
        'When validate is called, '
        'Then errors contain a name entry', () {
      // Given
      final item = _validItem.copyWith(name: '   ');

      // When
      final errors = ItemValidator.validate(item);

      // Then
      expect(errors.containsKey(ItemMandatoryFields.name), isTrue);
    });

    // -----------------------------------------------------------------------
    // Optional at save time: category and main photo (RQ-OBJ-006 amended,
    // RQ-OBJ-021 / DEC-OBJ-009)
    // -----------------------------------------------------------------------

    test('Given an item with a blank category, '
        'When validate is called, '
        'Then no error is reported (RQ-OBJ-021 / DEC-OBJ-009)', () {
      // Given
      final item = _validItem.copyWith(category: '');

      // When
      final errors = ItemValidator.validate(item);

      // Then
      expect(errors, isEmpty);
    });

    test('Given an item with no media attachments, '
        'When validate is called, '
        'Then no error is reported (RQ-OBJ-021 / DEC-OBJ-009)', () {
      // Given
      final item = _validItem.copyWith(mediaAttachments: []);

      // When
      final errors = ItemValidator.validate(item);

      // Then
      expect(errors, isEmpty);
      expect(ItemValidator.isValid(item), isTrue);
    });

    // -----------------------------------------------------------------------
    // Multiple gaps
    // -----------------------------------------------------------------------

    test('Given an item with blank name, blank category, and no main photo, '
        'When validate is called, '
        'Then only the name entry is reported (DEC-OBJ-009)', () {
      // Given
      final item = _validItem.copyWith(
        name: '',
        category: '',
        mediaAttachments: [],
      );

      // When
      final errors = ItemValidator.validate(item);

      // Then
      expect(errors.keys, [ItemMandatoryFields.name]);
    });
  });

  // -------------------------------------------------------------------------
  // ItemMandatoryFields helpers
  // -------------------------------------------------------------------------

  group('ItemMandatoryFields.isMandatory --', () {
    test(
      'Given a mandatory field key, When isMandatory is called, Then true',
      () {
        for (final key in ItemMandatoryFields.all) {
          expect(ItemMandatoryFields.isMandatory(key), isTrue, reason: key);
        }
      },
    );

    test(
      'Given an arbitrary non-mandatory key, When isMandatory is called, Then false',
      () {
        expect(ItemMandatoryFields.isMandatory('notes'), isFalse);
        expect(ItemMandatoryFields.isMandatory('serialNumber'), isFalse);
      },
    );
  });

  group(
    'ItemValidator error codes -- RQ-OBJ-006 / DEC-LNG-003 / DEC-OBJ-009',
    () {
      test('Given a blank item, When validate, Then only the name code is '
          'reported', () {
        final bad = _validItem.copyWith(
          name: ' ',
          category: '',
          mediaAttachments: const [],
        );
        final errors = ItemValidator.validate(bad);
        expect(errors, {
          ItemMandatoryFields.name: ItemValidationError.nameRequired,
        });
      });
    },
  );

  group('ItemValidator.validatePropertyKey -- RQ-OBJ-014', () {
    test('Given an empty key, When validated, Then key required', () {
      expect(
        ItemValidator.validatePropertyKey('', const []),
        ItemValidationError.propertyKeyRequired,
      );
    });

    test('Given a whitespace key, When validated, Then key required', () {
      expect(
        ItemValidator.validatePropertyKey('   ', const [_keyColor]),
        ItemValidationError.propertyKeyRequired,
      );
    });

    test('Given a case-insensitive duplicate, When validated, Then error', () {
      expect(
        ItemValidator.validatePropertyKey(' color ', const [_keyColor]),
        ItemValidationError.duplicatePropertyKey,
      );
    });

    test('Given a distinct key, When validated, Then null', () {
      expect(
        ItemValidator.validatePropertyKey(_keyWarranty, const [_keyColor]),
        isNull,
      );
    });
  });
}
