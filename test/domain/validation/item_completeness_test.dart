// RQ-OBJ-021 / RQ-OBJ-023 / DEC-OBJ-010 / DEC-OBJ-015
// Unit tests for the item completeness predicate.
// Generated with Claude Code

import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/value_objects/money.dart';
import 'package:flutins/domain/validation/item_completeness.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/item_factory.dart';

const String _blank = '   ';
const Money _price = Money(10000);

// RQ-OBJ-021 / RQ-OBJ-023 / DEC-OBJ-010 / DEC-OBJ-015
void main() {
  final mainPhoto = makeAttachment(id: 'main', isMainPhoto: true);
  final invoice = makeAttachment(
    id: 'invoice',
    type: MediaType.document,
    documentType: DocumentType.invoice,
  );
  final warranty = makeAttachment(
    id: 'warranty',
    type: MediaType.document,
    documentType: DocumentType.warranty,
  );

  group('incompleteFieldsOf / isIncomplete -- RQ-OBJ-023 / DEC-OBJ-015', () {
    test('Given an item with a category, a main photo, an invoice and a '
        'purchase price, When checked, Then it is complete with 4 criteria '
        'met', () {
      final item = makeItem(
        mediaAttachments: [mainPhoto, invoice],
        purchasePrice: _price,
      );

      expect(incompleteFieldsOf(item), isEmpty);
      expect(isIncomplete(item), isFalse);
      expect(metCriteriaOf(item), completenessCriteriaCount);
    });

    test('Given an item with a category, a main photo, a warranty document '
        'and no amount, When checked, Then proof document and declared value '
        'are missing and 2 criteria are met', () {
      final item = makeItem(mediaAttachments: [mainPhoto, warranty]);

      expect(incompleteFieldsOf(item), {
        IncompleteField.proofDocument,
        IncompleteField.declaredValue,
      });
      expect(isIncomplete(item), isTrue);
      expect(metCriteriaOf(item), 2);
    });

    test('Given a justified item with a blank category, When checked, Then '
        'only the category is reported missing', () {
      final item = makeItem(
        category: _blank,
        mediaAttachments: [mainPhoto, invoice],
        replacementValue: _price,
      );

      expect(incompleteFieldsOf(item), {IncompleteField.category});
    });

    test('Given a justified item whose only photo is not the main one, When '
        'checked, Then the main photo is reported missing', () {
      final item = makeItem(
        mediaAttachments: [makeAttachment(id: 'extra'), invoice],
        purchasePrice: _price,
      );

      expect(incompleteFieldsOf(item), {IncompleteField.mainPhoto});
    });

    test('Given an item with nothing but a name, When checked, Then the four '
        'criteria are reported missing and none is met', () {
      final item = makeItem(category: '');

      expect(incompleteFieldsOf(item), IncompleteField.values.toSet());
      expect(metCriteriaOf(item), 0);
    });
  });
}
