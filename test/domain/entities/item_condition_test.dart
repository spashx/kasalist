// RQ-OBJ-001 / RQ-MED-010 / DEC-DAT-014
// Unit tests for ItemCondition, DocumentType and MediaAttachment.copyWith.
// Generated with Claude Code

import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/domain/entities/item_condition.dart';
import 'package:flutins/domain/entities/media_attachment.dart';

import '../../helpers/item_factory.dart';

const String _unknownName = 'unknown-value';

// RQ-OBJ-001 / RQ-MED-010
void main() {
  group('ItemCondition.fromName -- RQ-OBJ-001', () {
    for (final condition in ItemCondition.values) {
      test(
        'Given ${condition.name}, When fromName, Then the value is returned',
        () => expect(ItemCondition.fromName(condition.name), condition),
      );
    }

    test('Given an unknown name, When fromName, Then null', () {
      expect(ItemCondition.fromName(_unknownName), isNull);
    });

    test('Given null, When fromName, Then null', () {
      expect(ItemCondition.fromName(null), isNull);
    });
  });

  group('DocumentType.fromName -- RQ-MED-010', () {
    for (final type in DocumentType.values) {
      test(
        'Given ${type.name}, When fromName, Then the value is returned',
        () => expect(DocumentType.fromName(type.name), type),
      );
    }

    test('Given an unknown name, When fromName, Then null', () {
      expect(DocumentType.fromName(_unknownName), isNull);
    });

    test('Given null, When fromName, Then null', () {
      expect(DocumentType.fromName(null), isNull);
    });

    test('Given the default type, When read, Then it is other', () {
      expect(DocumentType.defaultType, DocumentType.other);
    });
  });

  group('MediaAttachment.copyWith documentType -- RQ-MED-010', () {
    final doc = makeAttachment(
      type: MediaType.document,
      documentType: DocumentType.invoice,
    );

    test('Given a typed document, When omitted, Then type is kept', () {
      expect(
        doc.copyWith(fileName: 'b.pdf').documentType,
        DocumentType.invoice,
      );
    });

    test('Given a typed document, When null passed, Then type cleared', () {
      expect(doc.copyWith(documentType: null).documentType, isNull);
    });

    test('Given a typed document, When new type passed, Then replaced', () {
      expect(
        doc.copyWith(documentType: DocumentType.manual).documentType,
        DocumentType.manual,
      );
    });
  });
}
