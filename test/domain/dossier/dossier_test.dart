// RQ-DOS-001 / RQ-DOS-002 / RQ-DOS-003 / RQ-DOS-004 / RQ-SCR-011 / DEC-DOS-001 / RQ-OBJ-021
// Unit tests of the insurance dossier rules.
// Generated with Claude Code

import 'package:flutins/domain/dossier/dossier.dart';
import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/value_objects/money.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/item_factory.dart';

const Money _price = Money(10000);
const Money _high = Money(90000);
final DateTime _now = DateTime(2026, 12, 13);

// RQ-DOS-001 / RQ-DOS-002 / RQ-DOS-003 / RQ-DOS-004 / RQ-SCR-011
MediaAttachment _doc(DocumentType? type, {String id = 'd'}) => makeAttachment(
  id: id,
  type: MediaType.document,
  fileName: 'f.pdf',
  documentType: type,
);

// RQ-DOS-001 / RQ-DOS-002 / RQ-DOS-003 / RQ-DOS-004 / RQ-SCR-011
Item _justified({String id = 'j', Money value = _price}) => makeItem(
  id: id,
  purchasePrice: value,
  mediaAttachments: [_doc(DocumentType.invoice)],
);

// RQ-DOS-001 / RQ-DOS-002 / RQ-DOS-003 / RQ-DOS-004 / RQ-SCR-011
void main() {
  group('isJustified / missingProofOf -- RQ-DOS-001', () {
    test('Given an invoice and a price, When checked, Then justified', () {
      expect(isJustified(_justified()), isTrue);
    });

    test('Given a certificate and only a replacement value, When checked, '
        'Then justified', () {
      final item = makeItem(
        replacementValue: _price,
        mediaAttachments: [_doc(DocumentType.certificate)],
      );
      expect(isJustified(item), isTrue);
    });

    test('Given a manual only, When checked, Then the document is missing', () {
      final item = makeItem(
        purchasePrice: _price,
        mediaAttachments: [_doc(DocumentType.manual)],
      );
      expect(missingProofOf(item), {MissingProof.document});
    });

    test('Given an invoice without value, When checked, Then the value is '
        'missing', () {
      final item = makeItem(mediaAttachments: [_doc(DocumentType.invoice)]);
      expect(missingProofOf(item), {MissingProof.value});
    });

    test('Given nothing, When checked, Then both are missing', () {
      expect(missingProofOf(makeItem()), {
        MissingProof.document,
        MissingProof.value,
      });
    });
  });

  group('DossierSummary -- RQ-DOS-002 / RQ-DOS-003', () {
    test('Given an empty inventory, When summarised, Then zeros and no '
        'action', () {
      final summary = DossierSummary.of(const []);
      expect(summary.itemCount, 0);
      expect(summary.ratio, 0);
      expect(summary.totalValue, Money.zero);
      expect(summary.nextAction, isNull);
    });

    test('Given 3 items of which 2 justified, When summarised, Then 2/3 and '
        'the total of all values', () {
      final summary = DossierSummary.of([
        _justified(id: 'a'),
        _justified(id: 'b'),
        makeItem(id: 'c', purchasePrice: _high),
      ]);
      expect(summary.justifiedCount, 2);
      expect(summary.itemCount, 3);
      expect(summary.ratio, closeTo(2 / 3, 1e-9));
      expect(summary.totalValue, const Money(110000));
    });

    test('Given several unjustified items, When summarised, Then the next '
        'action is the most valuable one with what it lacks', () {
      final summary = DossierSummary.of([
        makeItem(id: 'low', name: 'Low', purchasePrice: _price),
        makeItem(id: 'top', name: 'Top', purchasePrice: _high),
        _justified(id: 'ok', value: const Money(500000)),
      ]);
      expect(summary.nextAction!.item.id, 'top');
      expect(summary.nextAction!.missing, {MissingProof.document});
    });

    test('Given two unjustified items of equal value, When summarised, Then '
        'ties are broken by name', () {
      final summary = DossierSummary.of([
        makeItem(id: 'z', name: 'zèbre'),
        makeItem(id: 'a', name: 'Abat-jour'),
      ]);
      expect(summary.nextAction!.item.id, 'a');
    });

    test('Given every item justified, When summarised, Then ratio 1 and no '
        'action', () {
      final summary = DossierSummary.of([_justified()]);
      expect(summary.ratio, 1);
      expect(summary.nextAction, isNull);
    });
  });

  group('nextWarrantyAlert -- RQ-DOS-004', () {
    Item withWarranty(String id, DateTime end) =>
        makeItem(id: id).copyWith(warrantyEndDate: end);

    test('Given warranties in and out of the window, When checked, Then the '
        'closest one inside the window is returned', () {
      final alert = nextWarrantyAlert([
        withWarranty('far', _now.add(const Duration(days: 31))),
        withWarranty('soon', _now.add(const Duration(days: 20))),
        withWarranty('past', _now.subtract(const Duration(days: 10))),
      ], _now);
      expect(alert!.id, 'past');
    });

    test('Given a warranty exactly 30 days ahead, When checked, Then it is '
        'inside the window', () {
      final alert = nextWarrantyAlert([
        withWarranty('edge', _now.add(warrantyAlertWindow)),
      ], _now);
      expect(alert!.id, 'edge');
    });

    test('Given only distant or missing warranties, When checked, Then '
        'null', () {
      final alert = nextWarrantyAlert([
        makeItem(id: 'none'),
        withWarranty('old', _now.subtract(const Duration(days: 40))),
      ], _now);
      expect(alert, isNull);
    });

    // RQ-DOS-004 tie-break: the first item of the active sort order wins.
    test('Given two warranties equally distant from today, When checked, '
        'Then the item listed first is returned', () {
      const tie = Duration(days: 5);
      final before = withWarranty('before', _now.subtract(tie));
      final after = withWarranty('after', _now.add(tie));
      expect(nextWarrantyAlert([after, before], _now)!.id, 'after');
      expect(nextWarrantyAlert([before, after], _now)!.id, 'before');
    });
  });

  group('roomSummaries -- RQ-SCR-011', () {
    test('Given rooms with different spellings, When grouped, Then one card '
        'per room with count, total and first spelling', () {
      final rooms = roomSummaries([
        makeItem(id: '1', room: 'Salon', purchasePrice: _price),
        makeItem(id: '2', room: ' salon ', purchasePrice: _price),
        makeItem(id: '3', room: 'Bureau', purchasePrice: _high),
        makeItem(id: '4'),
      ]);
      expect(rooms.map((r) => r.room), ['Bureau', 'Salon']);
      expect(rooms.last.itemCount, 2);
      expect(rooms.last.totalValue, const Money(20000));
    });

    test('Given five items with photos in a room, When grouped, Then three '
        'thumbnails at most and only items with a main photo', () {
      final withPhoto = [
        for (var i = 0; i < 5; i++)
          makeItem(
            id: 'p$i',
            room: 'Garage',
            mediaAttachments: [makeAttachment(isMainPhoto: true)],
          ),
      ];
      final rooms = roomSummaries([
        makeItem(id: 'nophoto', room: 'Garage'),
        ...withPhoto,
      ]);
      expect(rooms.single.thumbnails.length, roomThumbnailCount);
      expect(rooms.single.thumbnails.any((i) => i.id == 'nophoto'), isFalse);
    });
  });

  group('Incomplete items -- RQ-OBJ-021 / DEC-OBJ-010', () {
    test('Given a justified item without category nor photo and an empty '
        'one, When the dossier rules run, Then they count both without error '
        'and the room card has no thumbnail', () {
      final incomplete = _justified(
        id: 'drill',
      ).copyWith(category: '', room: 'Garage');
      final bare = makeItem(id: 'bare', category: '', room: 'Garage');

      final summary = DossierSummary.of([incomplete, bare]);
      final rooms = roomSummaries([incomplete, bare]);

      expect(isJustified(incomplete), isTrue);
      expect(summary.itemCount, 2);
      expect(summary.justifiedCount, 1);
      expect(summary.nextAction?.item.id, 'bare');
      expect(rooms.single.itemCount, 2);
      expect(rooms.single.thumbnails, isEmpty);
    });
  });
}
