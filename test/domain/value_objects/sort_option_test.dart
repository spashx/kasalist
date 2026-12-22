// RQ-SCR-002 / RQ-SCR-003 / RQ-SCR-005 / DEC-OBJ-001 / DEC-NFR-019
// Unit tests for SortOption comparison and enum (de)serialisation.
// Generated with Claude Code

import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/value_objects/money.dart';
import 'package:flutins/domain/value_objects/sort_option.dart';

import '../../helpers/item_factory.dart';

const String _alpha = 'alpha';
const String _beta = 'Beta';
const String _gamma = 'gamma';
const String _unknown = 'nope';

// RQ-SCR-002 / RQ-SCR-003 / RQ-SCR-005
SortOption _asc(ItemSortField f) =>
    SortOption(field: f, direction: SortDirection.ascending);
// RQ-SCR-002 / RQ-SCR-003 / RQ-SCR-005
SortOption _desc(ItemSortField f) =>
    SortOption(field: f, direction: SortDirection.descending);

// RQ-SCR-002 / RQ-SCR-003 / RQ-SCR-005
List<String> _ids(SortOption o, List<Item> items) =>
    o.sorted(items).map((i) => i.id).toList();

// RQ-SCR-002 / RQ-SCR-003 / RQ-SCR-005
void main() {
  // Three items ordered a < b < c on every field.
  final a = makeItem(
    id: 'a',
    name: _alpha,
    category: 'A',
    acquisitionDate: DateTime(2020),
    createdAt: DateTime(2020),
    purchasePrice: const Money(100),
    replacementValue: const Money(100),
    room: 'Attic',
  );
  final b = makeItem(
    id: 'b',
    name: _beta,
    category: 'b',
    acquisitionDate: DateTime(2021),
    createdAt: DateTime(2021),
    purchasePrice: const Money(200),
    replacementValue: const Money(200),
    room: 'Bath',
  );
  final c = makeItem(
    id: 'c',
    name: _gamma,
    category: 'C',
    acquisitionDate: DateTime(2022),
    createdAt: DateTime(2022),
    purchasePrice: const Money(300),
    replacementValue: const Money(300),
    room: 'Cellar',
  );
  final shuffled = [c, a, b];

  group('SortOption.sorted every field -- RQ-SCR-002', () {
    for (final field in ItemSortField.values) {
      test('Given ${field.name} ascending, When sorted, Then a,b,c', () {
        expect(_ids(_asc(field), shuffled), ['a', 'b', 'c']);
      });
      test('Given ${field.name} descending, When sorted, Then c,b,a', () {
        expect(_ids(_desc(field), shuffled), ['c', 'b', 'a']);
      });
    }

    test('Given an input list, When sorted, Then it is not mutated', () {
      final input = [c, a];
      SortOption.defaultSort.sorted(input);
      expect(input, [c, a]);
    });
  });

  group('SortOption missing values -- DEC-NFR-019', () {
    final noPrice = makeItem(id: 'n', name: 'zzz');
    final blankRoom = makeItem(id: 'r', name: 'zzz', room: '   ');

    for (final direction in SortDirection.values) {
      test('Given null price and ${direction.name}, Then missing is last', () {
        final option = SortOption(
          field: ItemSortField.purchasePrice,
          direction: direction,
        );
        expect(_ids(option, [noPrice, a, b]).last, 'n');
        expect(_ids(option, [a, noPrice, b]).last, 'n');
      });

      test('Given blank room and ${direction.name}, Then missing is last', () {
        final option = SortOption(
          field: ItemSortField.room,
          direction: direction,
        );
        expect(_ids(option, [blankRoom, a, b]).last, 'r');
      });
    }
  });

  group('SortOption tie-breaking -- DEC-NFR-019', () {
    test('Given equal categories, When sorted, Then ordered by name', () {
      final x = makeItem(id: 'x', name: 'Zed', category: 'same');
      final y = makeItem(id: 'y', name: 'abe', category: 'same');
      expect(_ids(_asc(ItemSortField.category), [x, y]), ['y', 'x']);
      expect(_ids(_desc(ItemSortField.category), [x, y]), ['y', 'x']);
    });

    test('Given equal names, When sorted, Then ordered by id', () {
      final x = makeItem(id: '2', name: 'same');
      final y = makeItem(id: '1', name: 'same');
      expect(_ids(SortOption.defaultSort, [x, y]), ['1', '2']);
    });

    test('Given two missing prices, When compared, Then by name', () {
      final x = makeItem(id: 'x', name: 'b');
      final y = makeItem(id: 'y', name: 'a');
      expect(_ids(_asc(ItemSortField.purchasePrice), [x, y]), ['y', 'x']);
    });
  });

  group('SortOption helpers -- RQ-SCR-003', () {
    test('Given the default, When read, Then name ascending', () {
      expect(SortOption.defaultSort, _asc(ItemSortField.name));
    });

    test('Given ascending, When toggled twice, Then back to ascending', () {
      final toggled = SortOption.defaultSort.toggleDirection();
      expect(toggled.direction, SortDirection.descending);
      expect(toggled.toggleDirection(), SortOption.defaultSort);
    });

    test('Given descending, When field changed, Then ascending', () {
      final next = _desc(ItemSortField.room).withField(ItemSortField.category);
      expect(next, _asc(ItemSortField.category));
      expect(next.hashCode, _asc(ItemSortField.category).hashCode);
    });
  });

  group('Sort enums fromName -- RQ-SCR-005', () {
    for (final f in ItemSortField.values) {
      test('Given ${f.name}, When fromName, Then the field', () {
        expect(ItemSortField.fromName(f.name), f);
      });
    }
    for (final d in SortDirection.values) {
      test('Given ${d.name}, When fromName, Then the direction', () {
        expect(SortDirection.fromName(d.name), d);
      });
    }
    test('Given unknown or null, When fromName, Then null', () {
      expect(ItemSortField.fromName(_unknown), isNull);
      expect(ItemSortField.fromName(null), isNull);
      expect(SortDirection.fromName(_unknown), isNull);
      expect(SortDirection.fromName(null), isNull);
    });
  });
}
