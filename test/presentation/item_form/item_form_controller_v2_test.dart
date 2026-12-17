// RQ-OBJ-001 / RQ-OBJ-012 / RQ-OBJ-013 / RQ-OBJ-014 / RQ-OBJ-015 / RQ-OBJ-018
// RQ-OBJ-019 / RQ-MED-006 / RQ-MED-009 / RQ-MED-010
// Unit tests for the v2 item form controller behaviour.
// Generated with Claude Code

import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/providers/media_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/entities/item_condition.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/validation/item_validation.dart';
import 'package:flutins/domain/value_objects/money.dart';
import 'package:flutins/presentation/item_form/item_form_controller.dart';
import 'package:flutins/presentation/item_form/services/media_picker_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_media_store.dart';
import '../../helpers/test_database.dart';

// RQ-OBJ-001 / RQ-OBJ-012 / RQ-OBJ-013 / RQ-OBJ-014 / RQ-OBJ-015 / RQ-OBJ-018
// RQ-OBJ-019 / RQ-MED-006 / RQ-MED-009 / RQ-MED-010
MediaAttachment _photo(String id, String itemId, {bool main = false}) =>
    MediaAttachment(
      id: id,
      itemId: itemId,
      type: MediaType.photo,
      fileName: '$id.jpg',
      storageKey: '$itemId/$id.jpg',
      isMainPhoto: main,
      createdAt: DateTime.utc(2024),
    );

// RQ-OBJ-001 / RQ-OBJ-012 / RQ-OBJ-013 / RQ-OBJ-014 / RQ-OBJ-015 / RQ-OBJ-018
// RQ-OBJ-019 / RQ-MED-006 / RQ-MED-009 / RQ-MED-010
void main() {
  late AppDatabase db;
  late FakeMediaStore store;
  late ProviderContainer container;

  Future<ItemFormController> open({String? itemId}) async {
    final provider = itemFormControllerProvider(itemId: itemId);
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    return container.read(provider.notifier);
  }

  ItemFormState current({String? itemId}) =>
      container.read(itemFormControllerProvider(itemId: itemId)).requireValue;

  Future<void> fillMandatory(ItemFormController n) async {
    n.setName('Camera');
    n.setCategory('Electronics');
    n.addMediaAttachment(_photo('p1', current().id, main: true));
  }

  setUp(() {
    db = createTestDatabase();
    store = FakeMediaStore();
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        mediaStoreProvider.overrideWithValue(store),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  group('RQ-OBJ-001 -- v2 fields round trip', () {
    test('Given every v2 field set, When saved and reloaded in edit mode, '
        'Then all fields are restored', () async {
      final n = await open();
      await fillMandatory(n);
      n.setBrand('Canon');
      n.setModel('R5');
      n.setPurchasePrice('1 299,50');
      n.setReplacementValue('1500');
      n.setPurchasePlace('Fnac');
      n.setRoom('Office');
      n.setCondition(ItemCondition.veryGood);
      n.setWarrantyEndDate(DateTime.utc(2027, 5, 2));
      n.setNotes('Line 1\nLine 2');
      final id = current().id;

      final result = await n.save();
      expect(result, isA<ItemSaveSuccess>());

      final reloaded = await container
          .read(itemRepositoryProvider)
          .getItemById(id);
      expect(reloaded!.brand, 'Canon');
      expect(reloaded.model, 'R5');
      expect(reloaded.purchasePrice, const Money(129950));
      expect(reloaded.replacementValue, const Money(150000));
      expect(reloaded.purchasePlace, 'Fnac');
      expect(reloaded.room, 'Office');
      expect(reloaded.condition, ItemCondition.veryGood);
      expect(reloaded.warrantyEndDate, DateTime.utc(2027, 5, 2));
      expect(reloaded.notes, 'Line 1\nLine 2');

      final edit = await open(itemId: id);
      final state = current(itemId: id);
      expect(state.purchasePrice, const Money(129950));
      expect(state.brand, 'Canon');
      expect(edit.isDirty, isFalse);
    });
  });

  group('RQ-OBJ-013 -- dirty tracking', () {
    test(
      'Given a fresh form, When nothing changes, Then it is not dirty',
      () async {
        final n = await open();
        expect(n.isDirty, isFalse);
      },
    );

    test('Given a fresh form, When a field changes and reverts, '
        'Then dirty follows the draft', () async {
      final n = await open();
      n.setName('A');
      expect(n.isDirty, isTrue);
      n.setName('');
      expect(n.isDirty, isFalse);
    });

    test('Given a fresh form, When media or a custom property is added, '
        'Then it is dirty', () async {
      final n = await open();
      n.setCustomProperty('Color', 'Black');
      expect(n.isDirty, isTrue);
      n.removeCustomProperty('Color');
      expect(n.isDirty, isFalse);
      n.addMediaAttachment(_photo('p1', current().id, main: true));
      expect(n.isDirty, isTrue);
    });

    test('Given a pending property row, Then the form is dirty', () async {
      final n = await open();
      n.setHasPendingProperty(true);
      expect(n.isDirty, isTrue);
    });
  });

  group('RQ-OBJ-012 -- visible errors', () {
    test('Given an untouched invalid form, Then no error is visible', () async {
      final n = await open();
      expect(n.errors, isNotEmpty);
      expect(n.visibleErrors, isEmpty);
    });

    test('Given a touched field, Then only its error is visible', () async {
      final n = await open();
      n.markTouched(ItemMandatoryFields.name);
      expect(n.visibleErrors.keys, [ItemMandatoryFields.name]);
    });

    test('Given a failed save, Then every error is visible', () async {
      final n = await open();
      final result = await n.save();
      expect(result, isA<ItemSaveFailure>());
      expect(n.visibleErrors.keys, containsAll(n.errors.keys));
      expect(current().submitAttempted, isTrue);
    });
  });

  group('RQ-OBJ-019 -- amounts', () {
    test('Given an invalid amount text, Then save is refused with '
        'invalidAmount', () async {
      final n = await open();
      await fillMandatory(n);
      n.setPurchasePrice('12,345');
      final result = await n.save();
      expect(result, isA<ItemSaveFailure>());
      expect(
        n.errors[ItemFormFields.purchasePrice],
        ItemValidationError.invalidAmount,
      );
    });

    test(
      'Given an empty or valid amount, Then there is no amount error',
      () async {
        final n = await open();
        n.setPurchasePrice('');
        n.setReplacementValue('12,5');
        expect(n.errors.keys, isNot(contains(ItemFormFields.purchasePrice)));
        expect(n.errors.keys, isNot(contains(ItemFormFields.replacementValue)));
      },
    );
  });

  group('RQ-MED-009 / RQ-MED-010 -- media edits', () {
    test('Given a main photo and an extra one, When the extra is set as '
        'main, Then the flags are swapped', () async {
      final n = await open();
      final id = current().id;
      n.addMediaAttachment(_photo('p1', id, main: true));
      n.addMediaAttachment(_photo('p2', id));
      n.setMainPhoto('p2');
      final byId = {for (final a in current().mediaAttachments) a.id: a};
      expect(byId['p2']!.isMainPhoto, isTrue);
      expect(byId['p1']!.isMainPhoto, isFalse);
    });

    test('Given a document, When its type is set, Then it is stored', () async {
      final n = await open();
      final id = current().id;
      n.addMediaAttachment(
        MediaAttachment(
          id: 'd1',
          itemId: id,
          type: MediaType.document,
          fileName: 'a.pdf',
          storageKey: '$id/a.pdf',
          isMainPhoto: false,
          createdAt: DateTime.utc(2024),
          documentType: DocumentType.other,
        ),
      );
      n.setDocumentType('d1', DocumentType.invoice);
      expect(
        current().mediaAttachments.single.documentType,
        DocumentType.invoice,
      );
    });

    test('Given an imported main photo replaced then saved, Then the '
        'replaced file is deleted from the store', () async {
      final n = await open();
      await fillMandatory(n);
      final first = await n.importPickedMedia(
        const PickedFile(fileName: 'a.jpg', filePath: '/a.jpg'),
        MediaType.photo,
        isMainPhoto: true,
      );
      n.replaceMainPhoto(first);
      final second = await n.importPickedMedia(
        const PickedFile(fileName: 'b.jpg', filePath: '/b.jpg'),
        MediaType.photo,
        isMainPhoto: true,
      );
      n.replaceMainPhoto(second);
      await n.save();
      expect(store.deletedKeys, contains(first.storageKey));
      expect(store.files.keys, contains(second.storageKey));
    });

    test('Given an imported photo, When the form is disposed without save, '
        'Then the imported file is deleted', () async {
      final n = await open();
      final photo = await n.importPickedMedia(
        const PickedFile(fileName: 'a.jpg', filePath: '/a.jpg'),
        MediaType.photo,
        isMainPhoto: true,
      );
      container.dispose();
      await Future<void>.delayed(Duration.zero);
      expect(store.deletedKeys, contains(photo.storageKey));
      // tearDown disposes again; recreate a container to keep it harmless.
      container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
    });
  });

  group('RQ-OBJ-014 / RQ-OBJ-015 -- custom properties', () {
    test(
      'Given a property, When renamed, Then value and order are kept',
      () async {
        final n = await open();
        n.setCustomProperty('A', '1');
        n.setCustomProperty('B', '2');
        expect(n.renameCustomProperty('A', 'C'), isNull);
        expect(
          current().customProperties.entries.map((e) => '${e.key}=${e.value}'),
          ['C=1', 'B=2'],
        );
      },
    );

    test('Given two properties, When renaming to an existing key or empty, '
        'Then it is rejected and nothing changes', () async {
      final n = await open();
      n.setCustomProperty('A', '1');
      n.setCustomProperty('B', '2');
      expect(
        n.renameCustomProperty('A', 'b'),
        ItemValidationError.duplicatePropertyKey,
      );
      expect(
        n.renameCustomProperty('A', ' '),
        ItemValidationError.propertyKeyRequired,
      );
      expect(current().customProperties.keys, ['A', 'B']);
    });

    test(
      'Given a pending row, When committed, Then it joins the properties',
      () async {
        final n = await open();
        expect(n.commitPendingProperty('Color', 'Red'), isNull);
        expect(current().customProperties, {'Color': 'Red'});
        expect(
          n.commitPendingProperty('color', 'x'),
          ItemValidationError.duplicatePropertyKey,
        );
      },
    );
  });

  group('RQ-OBJ-018 -- suggestions', () {
    test('Given saved items, Then categories and rooms are distinct and '
        'sorted', () async {
      final repo = container.read(itemRepositoryProvider);
      Item make(String id, String category, String? room) => Item(
        id: id,
        name: id,
        category: category,
        acquisitionDate: DateTime.utc(2024),
        tagIds: const [],
        customProperties: const {},
        mediaAttachments: const [],
        createdAt: DateTime.utc(2024),
        updatedAt: DateTime.utc(2024),
        room: room,
      );
      await repo.saveItem(make('1', 'Tools', 'Garage'));
      await repo.saveItem(make('2', 'art', 'Attic'));
      await repo.saveItem(make('3', 'Tools', null));
      final n = await open();
      expect(n.existingCategories, ['art', 'Tools']);
      expect(n.existingRooms, ['Attic', 'Garage']);
    });
  });
}
