// RQ-EXP-007 / RQ-EXP-010 / RQ-EXP-011 / RQ-EXP-012 / RQ-EXP-013 / RQ-EXP-014 / RQ-LNG-001 / DEC-EXP-014
// Unit tests for buildReportTexts: report strings resolved in English and
// French, including the layout, room valuation and annex texts.
// Generated with Claude Code

import 'package:flutins/l10n/generated/app_localizations.dart';
import 'package:flutins/presentation/export/report_texts_builder.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';

// RQ-EXP-010 / RQ-EXP-011 / RQ-EXP-012 / RQ-EXP-013 / RQ-EXP-014
void main() {
  group('buildReportTexts -- RQ-EXP-010 to RQ-EXP-014 / RQ-LNG-001', () {
    test('Given French, When the report texts are built, Then the layout, '
        'room valuation and annex texts are in French', () {
      final t = buildReportTexts(lookupAppLocalizations(const Locale('fr')));

      expect(t.localeName, 'fr');
      expect(t.tableOfContents, 'Sommaire');
      expect(t.itemPosition(1, 3), 'Bien 1 sur 3');
      expect(t.roomSummary, 'Valorisation par pièce');
      expect(t.noRoom, 'Sans pièce');
      expect(t.grandTotal, 'Total général');
      expect(t.annexTitle(t.annexCode(1)), 'Annexe A1');
      expect(
        t.documentAnnexReference('facture.pdf', t.annexCode(1), 9),
        'facture.pdf - Annexe A1, page 9',
      );
      expect(
        t.annexEntry('A1', 'facture.pdf', 'Ordinateur'),
        'Annexe A1 : facture.pdf (Ordinateur)',
      );
      expect(t.annexDocumentPage(2, 3), 'Page 2 sur 3 du document');
      expect(t.annexUnreadable, contains("n'a pas pu être inclus"));
    });

    test('Given English and French, When the report texts are built, Then '
        'the short summary column labels are resolved -- TASK-EXP-012', () {
      final en = buildReportTexts(lookupAppLocalizations(const Locale('en')));
      final fr = buildReportTexts(lookupAppLocalizations(const Locale('fr')));

      expect(
        [en.columnRoom, en.columnAcquired, en.columnReplacement],
        ['Room', 'Acquired', 'Replacement'],
      );
      expect(
        [fr.columnRoom, fr.columnAcquired, fr.columnReplacement],
        ['Pièce', 'Acquis le', 'Remplacement'],
      );
    });

    test('Given English, When the report texts are built, Then the RQ-EXP-012 '
        'reference reads "invoice.pdf - Annex A1, page 9"', () {
      final t = buildReportTexts(lookupAppLocalizations(const Locale('en')));

      // RQ-NFR-008: product name KasaList (DEC-NFR-026 / DEC-NFR-029)
      expect(t.appName, 'KasaList');
      expect(
        t.documentAnnexReference('invoice.pdf', t.annexCode(1), 9),
        'invoice.pdf - Annex A1, page 9',
      );
      expect(
        t.annexEntry('A1', 'invoice.pdf', 'Laptop'),
        'Annex A1: invoice.pdf (Laptop)',
      );
      expect(t.subtotal, 'Subtotal');
      expect(t.declaredValue, 'Declared value');
      expect(t.coverSubtitle, 'Report for the insurer');
    });
  });
}
