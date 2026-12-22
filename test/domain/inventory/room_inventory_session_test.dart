// RQ-INV-002 / RQ-INV-003 / DEC-INV-001 / DEC-INV-004 / RQ-OBJ-023 / DEC-OBJ-015
// Unit tests of the room inventory session and its summary.
// Generated with Claude Code

import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/inventory/room_inventory.dart';
import 'package:flutins/domain/value_objects/money.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/item_factory.dart';

const String _kitchen = 'Kitchen';

// RQ-INV-003 / RQ-OBJ-023: complete = category, main photo and proof document
// present; complete once a declared value is given.
Item _complete(String id, {Money? purchase, Money? replacement}) => makeItem(
  id: id,
  name: id,
  room: _kitchen,
  purchasePrice: purchase,
  replacementValue: replacement,
  mediaAttachments: [
    makeAttachment(id: 'p-$id', itemId: id, isMainPhoto: true),
    makeAttachment(
      id: 'd-$id',
      itemId: id,
      type: MediaType.document,
      documentType: DocumentType.invoice,
    ),
  ],
);

// RQ-INV-002 / RQ-INV-003 / DEC-INV-001 / DEC-INV-004
void main() {
  group('RoomInventorySession -- RQ-INV-002 / DEC-INV-001', () {
    test('Given a new session of "Kitchen", When created, Then it holds the '
        'room and no saved item', () {
      const session = RoomInventorySession(_kitchen);
      expect(session.room, _kitchen);
      expect(session.items, isEmpty);
    });

    test('Given a session, When an item is recorded, Then a new session holds '
        'it and the original is unchanged', () {
      const session = RoomInventorySession(_kitchen);
      final next = session.record(_complete('kettle'));
      expect(next.room, _kitchen);
      expect(next.items.map((i) => i.id), ['kettle']);
      expect(session.items, isEmpty);
    });
  });

  group('RoomInventorySummary -- RQ-INV-003 / DEC-INV-004', () {
    test(
      'Given three saved items, one incomplete, with declared values 20 EUR '
      'and 30 EUR, When summarised, Then 3 items, 1 incomplete and 50 EUR',
      () {
        final session = const RoomInventorySession(_kitchen)
            .record(_complete('kettle', purchase: const Money(2000)))
            .record(_complete('toaster', replacement: const Money(3000)))
            .record(
              makeItem(id: 'mug', name: 'Mug', category: '', room: _kitchen),
            );

        final summary = session.summary;

        expect(summary.itemCount, 3);
        expect(summary.incompleteCount, 1);
        expect(summary.totalValue, const Money(5000));
      },
    );

    test('Given an item with replacement value and purchase price, When '
        'summarised, Then the replacement value is counted (DEC-NFR-018)', () {
      final summary = RoomInventorySummary.of([
        _complete(
          'tv',
          purchase: const Money(10000),
          replacement: const Money(8000),
        ),
      ]);
      expect(summary.totalValue, const Money(8000));
      expect(summary.incompleteCount, 0);
    });

    test('Given no saved item, When summarised, Then every figure is zero', () {
      final summary = const RoomInventorySession(_kitchen).summary;
      expect(summary.itemCount, 0);
      expect(summary.incompleteCount, 0);
      expect(summary.totalValue, Money.zero);
    });
  });
}
