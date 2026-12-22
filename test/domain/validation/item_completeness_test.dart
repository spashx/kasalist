// RQ-OBJ-021 / DEC-OBJ-010
// Unit tests for the item completeness predicate.
// Generated with Claude Code

import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/validation/item_completeness.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/item_factory.dart';

const String _blank = '   ';

// RQ-OBJ-021 / DEC-OBJ-010
void main() {
  final mainPhoto = makeAttachment(id: 'main', isMainPhoto: true);

  group('incompleteFieldsOf / isIncomplete -- RQ-OBJ-021 / DEC-OBJ-010', () {
    test('Given an item with a category and a main photo, When checked, '
        'Then it is complete', () {
      final item = makeItem(mediaAttachments: [mainPhoto]);

      expect(incompleteFieldsOf(item), isEmpty);
      expect(isIncomplete(item), isFalse);
    });

    test('Given an item with a blank category, When checked, Then the '
        'category is reported missing', () {
      final item = makeItem(category: _blank, mediaAttachments: [mainPhoto]);

      expect(incompleteFieldsOf(item), {IncompleteField.category});
      expect(isIncomplete(item), isTrue);
    });

    test('Given an item without main photo, When checked, Then the main '
        'photo is reported missing', () {
      final item = makeItem();

      expect(incompleteFieldsOf(item), {IncompleteField.mainPhoto});
      expect(isIncomplete(item), isTrue);
    });

    test('Given an item whose only photo is not the main one and a document, '
        'When checked, Then the main photo is reported missing', () {
      final item = makeItem(
        mediaAttachments: [
          makeAttachment(id: 'extra'),
          makeAttachment(id: 'doc', type: MediaType.document),
        ],
      );

      expect(incompleteFieldsOf(item), {IncompleteField.mainPhoto});
    });

    test('Given an item with neither category nor main photo, When checked, '
        'Then both fields are reported missing', () {
      final item = makeItem(category: '');

      expect(incompleteFieldsOf(item), {
        IncompleteField.category,
        IncompleteField.mainPhoto,
      });
      expect(isIncomplete(item), isTrue);
    });
  });
}
