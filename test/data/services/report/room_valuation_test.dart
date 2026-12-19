// RQ-EXP-013 / DEC-EXP-019 / DEC-NFR-018
// Unit tests for buildRoomValuation: grouping, order, subtotals, grand total.
// Generated with Claude Code

import 'package:flutins/data/services/report/room_valuation.dart';
import 'package:flutins/domain/value_objects/money.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/item_factory.dart';

const String _noRoom = 'No room';

// RQ-EXP-013 / DEC-EXP-019
void main() {
  group('buildRoomValuation -- RQ-EXP-013 / DEC-EXP-019', () {
    final laptop = makeItem(
      id: 'laptop',
      name: 'Laptop',
      room: 'Office',
      purchasePrice: const Money(120000),
      replacementValue: const Money(165000),
    );
    final bike = makeItem(
      id: 'bike',
      name: 'Bike',
      replacementValue: const Money(229900),
    );
    final desk = makeItem(
      id: 'desk',
      name: 'Desk',
      room: 'Office',
      purchasePrice: const Money(30000),
    );
    final sofa = makeItem(
      id: 'sofa',
      name: 'Sofa',
      room: 'Living room',
      purchasePrice: const Money(124000),
    );

    test('Given the items of the RQ-EXP-013 example, When valued, Then '
        'rooms are listed in order of first appearance, No room last, with '
        'declared values, subtotals and a grand total of 5489', () {
      final valuation = buildRoomValuation([
        bike,
        laptop,
        desk,
        sofa,
      ], noRoomLabel: _noRoom);

      expect(valuation.groups.map((g) => g.room), [
        'Office',
        'Living room',
        _noRoom,
      ]);
      final office = valuation.groups.first;
      expect(office.items.map((i) => i.name), ['Laptop', 'Desk']);
      expect(office.items.map((i) => i.value), const [
        Money(165000),
        Money(30000),
      ]);
      expect(office.subtotal, const Money(195000));
      expect(valuation.groups[1].subtotal, const Money(124000));
      expect(valuation.groups.last.items.single.name, 'Bike');
      expect(valuation.groups.last.subtotal, const Money(229900));
      expect(valuation.grandTotal, const Money(548900));
    });

    test('Given a blank room and a padded room name, When valued, Then the '
        'blank one is grouped under No room and the padded one with its '
        'trimmed room', () {
      final blank = makeItem(id: 'blank', name: 'Lamp', room: '  ');
      final padded = makeItem(id: 'padded', name: 'Chair', room: ' Office ');

      final valuation = buildRoomValuation([
        laptop,
        blank,
        padded,
      ], noRoomLabel: _noRoom);

      expect(valuation.groups.map((g) => g.room), ['Office', _noRoom]);
      expect(valuation.groups.first.items.map((i) => i.name), [
        'Laptop',
        'Chair',
      ]);
      expect(valuation.groups.last.subtotal, Money.zero);
    });

    test('Given no item, When valued, Then there is no group and the grand '
        'total is zero', () {
      final valuation = buildRoomValuation(const [], noRoomLabel: _noRoom);

      expect(valuation.groups, isEmpty);
      expect(valuation.grandTotal, Money.zero);
    });
  });
}
