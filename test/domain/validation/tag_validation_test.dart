// RQ-TAG-005 / DEC-SCR-012
// Unit tests for isTagNameAvailable and sortTagsByName.
// Generated with Claude Code

import 'package:flutins/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

const _tags = [
  Tag(id: 'a', name: 'Electronics'),
  Tag(id: 'b', name: 'furniture'),
];

// RQ-TAG-005
void main() {
  group('RQ-TAG-005 -- isTagNameAvailable', () {
    test('Given a blank name, When checked, Then it is not available', () {
      expect(isTagNameAvailable('   ', _tags), isFalse);
      expect(isTagNameAvailable('', const []), isFalse);
    });

    test('Given an unused name, When checked, Then it is available', () {
      expect(isTagNameAvailable('Jewelry', _tags), isTrue);
    });

    test('Given a name differing by case and spaces, When checked, '
        'Then it is a duplicate', () {
      expect(isTagNameAvailable('  ELECTRONICS ', _tags), isFalse);
      expect(isTagNameAvailable('Furniture', _tags), isFalse);
    });

    test('Given a rename excluding the tag itself, When the name is '
        'unchanged, Then it stays available', () {
      expect(isTagNameAvailable('electronics', _tags, excludeId: 'a'), isTrue);
      expect(isTagNameAvailable('Furniture', _tags, excludeId: 'a'), isFalse);
    });
  });

  group('RQ-TAG-001 -- sortTagsByName', () {
    test('Given mixed-case names, When sorted, Then order is '
        'case-insensitive', () {
      final sorted = sortTagsByName(const [
        Tag(id: '1', name: 'banana'),
        Tag(id: '2', name: 'Cherry'),
        Tag(id: '3', name: 'Apple'),
      ]);
      expect(sorted.map((t) => t.name), ['Apple', 'banana', 'Cherry']);
    });
  });
}
