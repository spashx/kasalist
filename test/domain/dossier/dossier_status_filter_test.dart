// RQ-SCR-013 / DEC-SCR-013 / RQ-DOS-001 / RQ-OBJ-019 / RQ-OBJ-020 / RQ-OBJ-021
// Unit tests of the dossier status predicate used by the main screen filter.
// Generated with Claude Code

import 'package:flutins/domain/dossier/dossier_status_filter.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/value_objects/money.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/item_factory.dart';

const Money _value = Money(10000);
const String _unknownName = 'unknown';

// RQ-SCR-013 / DEC-SCR-013
void main() {
  final now = DateTime(2026, 6);
  final mainPhoto = makeAttachment(id: 'main', isMainPhoto: true);
  final invoice = makeAttachment(
    id: 'inv',
    type: MediaType.document,
    documentType: DocumentType.invoice,
  );
  final justified = makeItem(
    id: 'a',
    purchasePrice: _value,
    mediaAttachments: [mainPhoto, invoice],
  );
  final noDocument = makeItem(
    id: 'b',
    purchasePrice: _value,
    mediaAttachments: [mainPhoto],
  );
  final noValue = makeItem(id: 'c', mediaAttachments: [mainPhoto, invoice]);
  final incomplete = makeItem(id: 'd', replacementValue: _value);

  group('matchesDossierStatus -- RQ-SCR-013 / DEC-SCR-013', () {
    test('Given a justified item and three unjustified ones, When matched '
        'with notJustified, Then only the unjustified ones match', () {
      bool m(item) =>
          matchesDossierStatus(item, DossierStatusFilter.notJustified, now);
      expect(m(justified), isFalse);
      expect(m(noDocument), isTrue);
      expect(m(noValue), isTrue);
      expect(m(incomplete), isTrue);
    });

    test('Given items with and without declared value, When matched with '
        'withoutValue, Then only the item without purchase price nor '
        'replacement value matches (RQ-OBJ-019)', () {
      bool m(item) =>
          matchesDossierStatus(item, DossierStatusFilter.withoutValue, now);
      expect(m(noValue), isTrue);
      expect(m(justified), isFalse);
      expect(m(incomplete), isFalse);
    });

    test('Given a complete and an incomplete item, When matched with '
        'incomplete, Then only the incomplete one matches (RQ-OBJ-021)', () {
      bool m(item) =>
          matchesDossierStatus(item, DossierStatusFilter.incomplete, now);
      expect(m(incomplete), isTrue);
      expect(m(justified), isFalse);
    });

    test('Given warranties expiring soon, expired, valid later and absent, '
        'When matched with warranty, Then only the first two match '
        '(RQ-OBJ-020)', () {
      bool m(DateTime? end) => matchesDossierStatus(
        justified.copyWith(warrantyEndDate: end),
        DossierStatusFilter.warranty,
        now,
      );
      expect(m(DateTime(2026, 6, 20)), isTrue);
      expect(m(DateTime(2026, 5)), isTrue);
      expect(m(DateTime(2026, 9)), isFalse);
      expect(m(null), isFalse);
    });
  });

  group('DossierStatusFilter.fromName -- RQ-SCR-014 / DEC-SCR-016', () {
    test('Given every stored name, When parsed, Then the value is returned; '
        'Given an unknown name, Then null', () {
      for (final status in DossierStatusFilter.values) {
        expect(DossierStatusFilter.fromName(status.name), status);
      }
      expect(DossierStatusFilter.fromName(_unknownName), isNull);
      expect(DossierStatusFilter.fromName(null), isNull);
    });
  });
}
