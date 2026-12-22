// RQ-SCR-007 / RQ-SCR-004 / RQ-SCR-006 / DEC-NFR-018 / DEC-SCR-006 / RQ-SCR-013 / DEC-SCR-013
// Unit tests of the pure filter function and the summary total.
// Generated with Claude Code

import 'package:flutins/domain/dossier/dossier_status_filter.dart';
import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/value_objects/money.dart';
import 'package:flutins/presentation/home/inventory_filter.dart';
import 'package:flutins/presentation/home/inventory_summary.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/item_factory.dart';

// RQ-SCR-007 / RQ-SCR-004 / RQ-SCR-006
void main() {
  final laptop = makeItem(
    id: 'a',
    name: 'Laptop',
    room: 'Office',
    replacementValue: const Money(100000),
    purchasePrice: const Money(90000),
  ).copyWith(tagIds: ['t1', 't2']);
  final sofa = makeItem(
    id: 'b',
    name: 'Sofa',
    category: 'Furniture',
    room: 'Living',
    purchasePrice: const Money(50000),
  ).copyWith(tagIds: ['t2']);
  final lamp = makeItem(id: 'c', name: 'Lamp', category: 'Furniture');
  final items = <Item>[laptop, sofa, lamp];
  const tagNames = {'t1': 'Work', 't2': 'Insured'};

  List<String> ids(InventoryFilters f, [String q = '']) =>
      applyInventoryFilters(items, q, f, tagNames).map((i) => i.id).toList();

  group('applyInventoryFilters -- RQ-SCR-007 / DEC-SCR-006', () {
    test('Given no filter and no query, When applied, Then all items are '
        'kept in order', () {
      expect(ids(InventoryFilters.none), ['a', 'b', 'c']);
    });

    test('Given two categories, When applied, Then values are OR-ed', () {
      expect(
        ids(const InventoryFilters(categories: {'Electronics', 'Furniture'})),
        ['a', 'b', 'c'],
      );
    });

    test('Given a category and a room, When applied, Then criteria are '
        'AND-ed', () {
      expect(
        ids(
          const InventoryFilters(categories: {'Furniture'}, rooms: {'Living'}),
        ),
        ['b'],
      );
    });

    test('Given a room filter, When an item has no room, Then it is '
        'excluded', () {
      expect(ids(const InventoryFilters(rooms: {'Office', 'Living'})), [
        'a',
        'b',
      ]);
    });

    test('Given two tags, When applied, Then items with any of them match', () {
      expect(ids(const InventoryFilters(tagIds: {'t1'})), ['a']);
      expect(ids(const InventoryFilters(tagIds: {'t1', 't2'})), ['a', 'b']);
    });

    test('Given a text query and a filter, When applied, Then both must '
        'match; query matches tag names', () {
      expect(ids(const InventoryFilters(categories: {'Furniture'}), 'so'), [
        'b',
      ]);
      expect(ids(InventoryFilters.none, 'INSURED'), ['a', 'b']);
    });

    test(
      'Given filters, When isActive is read, Then it reflects emptiness',
      () {
        expect(InventoryFilters.none.isActive, isFalse);
        expect(const InventoryFilters(rooms: {'x'}).isActive, isTrue);
      },
    );
  });

  group('inventoryTotal -- RQ-SCR-006 / DEC-NFR-018', () {
    test('Given items, When totalled, Then replacement beats purchase and '
        'missing counts zero', () {
      expect(inventoryTotal(items), const Money(150000));
    });

    test('Given filtered items only, When totalled, Then only they count', () {
      final shown = applyInventoryFilters(
        items,
        '',
        const InventoryFilters(categories: {'Furniture'}),
        tagNames,
      );
      expect(inventoryTotal(shown), const Money(50000));
    });
  });

  // RQ-SCR-013 / DEC-SCR-013: acceptance criteria items A (justified),
  // B (no document), C (no declared value, in Office), D (incomplete).
  group('dossier status filters -- RQ-SCR-013 / DEC-SCR-013', () {
    final now = DateTime(2026, 6);
    final photo = makeAttachment(id: 'p', isMainPhoto: true);
    final invoice = makeAttachment(
      id: 'i',
      type: MediaType.document,
      documentType: DocumentType.invoice,
    );
    const value = Money(1000);
    final a = makeItem(
      id: 'A',
      name: 'Alpha',
      room: 'Office',
      purchasePrice: value,
      mediaAttachments: [photo, invoice],
    ).copyWith(warrantyEndDate: DateTime(2026, 6, 10));
    final b = makeItem(
      id: 'B',
      name: 'Bravo',
      room: 'Living',
      purchasePrice: value,
      mediaAttachments: [photo],
    );
    final c = makeItem(
      id: 'C',
      name: 'Charlie',
      room: 'Office',
      mediaAttachments: [photo, invoice],
    );
    final d = makeItem(id: 'D', name: 'Delta', room: 'Living');
    final dossierItems = [a, b, c, d];

    List<String> dossierIds(InventoryFilters f, [String q = '']) =>
        applyInventoryFilters(
          dossierItems,
          q,
          f,
          const {},
          now: now,
        ).map((i) => i.id).toList();

    test('Given items A justified, B without document, C without value and '
        'D incomplete, When "not justified" is applied, Then B, C and D are '
        'displayed and A is not', () {
      expect(
        dossierIds(
          const InventoryFilters(
            dossierStatuses: {DossierStatusFilter.notJustified},
          ),
        ),
        ['B', 'C', 'D'],
      );
    });

    test('Given "without value" and the room filter "Office", When applied, '
        'Then only C is displayed', () {
      expect(
        dossierIds(
          const InventoryFilters(
            rooms: {'Office'},
            dossierStatuses: {DossierStatusFilter.withoutValue},
          ),
        ),
        ['C'],
      );
    });

    // RQ-OBJ-023 / DEC-OBJ-015: B and C miss a proof criterion, so they are
    // incomplete too.
    test('Given "incomplete" or "warranty" chosen together, When applied, '
        'Then the values are OR-ed inside the criterion (DEC-SCR-006)', () {
      expect(
        dossierIds(
          const InventoryFilters(
            dossierStatuses: {
              DossierStatusFilter.incomplete,
              DossierStatusFilter.warranty,
            },
          ),
        ),
        ['A', 'B', 'C', 'D'],
      );
    });

    test('Given "not justified" and the text query "char", When applied, '
        'Then only C is displayed (search AND dossier filter)', () {
      expect(
        dossierIds(
          const InventoryFilters(
            dossierStatuses: {DossierStatusFilter.notJustified},
          ),
          'char',
        ),
        ['C'],
      );
    });

    test('Given only a dossier status, When isActive is read, Then it is '
        'true; copyWith keeps the other criteria', () {
      const filters = InventoryFilters(rooms: {'Office'});
      final next = filters.copyWith(
        dossierStatuses: {DossierStatusFilter.incomplete},
      );
      expect(
        const InventoryFilters(
          dossierStatuses: {DossierStatusFilter.incomplete},
        ).isActive,
        isTrue,
      );
      expect(next.rooms, {'Office'});
      expect(next.dossierStatuses, {DossierStatusFilter.incomplete});
    });
  });
}
