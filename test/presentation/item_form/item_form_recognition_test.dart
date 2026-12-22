// RQ-OCR-005 / DEC-OCR-007
// Unit tests for the application of confirmed recognition values to the item form draft.
// Generated with Claude Code

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/providers/media_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/domain/recognition/field_candidate.dart';
import 'package:flutins/domain/recognition/recognised_field.dart';
import 'package:flutins/presentation/item_form/item_form_controller.dart';

import '../../helpers/fake_media_store.dart';
import '../../helpers/test_database.dart';

final _createProvider = itemFormControllerProvider();

const String _existingBrand = 'Samsung';
const String _recognisedBrand = 'Sony';
const String _serial = 'SN-42';
const String _price = '1299.99';
const String _name = 'Téléviseur';
const String _category = 'Électronique';
const String _model = 'QE55';
const String _place = 'Darty';

// RQ-OCR-005
void main() {
  group(
    'ItemFormController.applyRecognisedValues -- RQ-OCR-005 / DEC-OCR-007',
    () {
      late AppDatabase db;
      late ProviderContainer container;
      late ItemFormController notifier;

      setUp(() async {
        db = createTestDatabase();
        container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            mediaStoreProvider.overrideWithValue(FakeMediaStore()),
          ],
        );
        container.listen(_createProvider, (_, next) {});
        await container.read(_createProvider.future);
        notifier = container.read(_createProvider.notifier);
      });

      tearDown(() async {
        container.dispose();
        await db.close();
      });

      test('Given a form draft with a filled brand, When a serial number and a '
          'purchase price candidate are applied, Then the draft holds both '
          'values, the brand is unchanged and nothing is saved', () async {
        notifier.setBrand(_existingBrand);
        notifier.applyRecognisedValues(const [
          FieldCandidate(RecognisedField.serialNumber, _serial),
          FieldCandidate(RecognisedField.purchasePrice, _price),
        ]);
        final state = container.read(_createProvider).requireValue;
        expect(state.serialNumber, _serial);
        expect(state.purchasePriceText, _price);
        expect(state.brand, _existingBrand);
        final items = await container
            .read(itemRepositoryProvider)
            .watchItems()
            .first;
        expect(items, isEmpty);
      });

      test('Given candidates for every field, When applied, '
          'Then each field of the draft holds its value', () {
        final purchase = DateTime(2026, 3, 14);
        final warranty = DateTime(2028, 3, 14);
        notifier.applyRecognisedValues([
          const FieldCandidate(RecognisedField.name, _name),
          const FieldCandidate(RecognisedField.category, _category),
          const FieldCandidate(RecognisedField.brand, _recognisedBrand),
          const FieldCandidate(RecognisedField.model, _model),
          const FieldCandidate(RecognisedField.purchasePlace, _place),
          FieldCandidate.forDate(RecognisedField.purchaseDate, purchase),
          FieldCandidate.forDate(RecognisedField.warrantyEndDate, warranty),
        ]);
        final state = container.read(_createProvider).requireValue;
        expect(state.name, _name);
        expect(state.category, _category);
        expect(state.brand, _recognisedBrand);
        expect(state.model, _model);
        expect(state.purchasePlace, _place);
        expect(state.acquisitionDate, purchase);
        expect(state.warrantyEndDate, warranty);
      });
    },
  );
}
