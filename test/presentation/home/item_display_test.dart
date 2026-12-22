// RQ-SCR-001 / RQ-OBJ-021 / DEC-OBJ-010
// Unit tests of the list subtitle text of an item.
// Generated with Claude Code

import 'package:flutins/presentation/home/widgets/item_display.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/item_factory.dart';

// RQ-SCR-001 / RQ-OBJ-021
void main() {
  group('itemSubtitle -- RQ-SCR-001 / RQ-OBJ-021', () {
    test(
      'Given a category and a room, When formatted, Then both are joined',
      () {
        expect(
          itemSubtitle(makeItem(category: 'Tools', room: 'Garage')),
          'Tools · Garage',
        );
      },
    );

    test('Given a category without room, When formatted, Then the category '
        'only', () {
      expect(itemSubtitle(makeItem(category: 'Tools')), 'Tools');
    });

    test('Given an empty category and a room, When formatted, Then the room '
        'only, without separator (RQ-OBJ-021)', () {
      expect(itemSubtitle(makeItem(category: ' ', room: 'Garage')), 'Garage');
    });

    test('Given neither category nor room, When formatted, Then empty', () {
      expect(itemSubtitle(makeItem(category: '')), isEmpty);
    });
  });
}
