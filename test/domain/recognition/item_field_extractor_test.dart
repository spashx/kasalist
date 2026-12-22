// RQ-OCR-004 / RQ-OCR-011 / RQ-OCR-012 / DEC-OCR-006 / DEC-OCR-009
// Unit tests for the rule-based item field extractor and its language rule sets.
// Generated with Claude Code

import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/domain/recognition/category_option.dart';
import 'package:flutins/domain/recognition/english_recognition_rules.dart';
import 'package:flutins/domain/recognition/field_candidate.dart';
import 'package:flutins/domain/recognition/french_recognition_rules.dart';
import 'package:flutins/domain/recognition/item_field_extractor.dart';
import 'package:flutins/domain/recognition/predefined_category.dart';
import 'package:flutins/domain/recognition/recognised_field.dart';
import 'package:flutins/domain/recognition/recognition_language_rules.dart';

const _frenchInvoice = '''
DARTY Paris Wagram
12 avenue de Wagram 75017 Paris
Facture n° F-2026-0042
Date : 14/03/2026
Désignation : Téléviseur OLED 55 pouces
Marque : Samsung
Modèle : QE55S90D
N° de série : 0B7K3HAX600123
Total TTC 1 299,99 €
Garantie 2 ans
''';

const _englishLabel = '''
SAMSUNG
Model: RB34T675DSA
S/N: 0A1B2C3D4E5F
220-240V 50Hz
''';

const _englishInvoice = '''
Best Electronics Store
Invoice date: 12/03/2026
Item: Kitchen knife set
Total: 1,249.50
Warranty until 12/03/2028
''';

const _unrelatedText = 'Lorem ipsum dolor sit amet';
const _ambiguousDate = 'Date: 12/03/2026';

const _electronicsFr = 'Électronique';
const _kitchenFr = 'Cuisine et arts de la table';
const _customCategory = 'Bricolage maison';

const _categories = [
  CategoryOption(_electronicsFr, predefined: PredefinedCategory.electronics),
  CategoryOption(_kitchenFr, predefined: PredefinedCategory.kitchen),
  CategoryOption(_customCategory),
];

const _extractor = ItemFieldExtractor();
const _french = FrenchRecognitionRules();
const _english = EnglishRecognitionRules();

String? _value(List<FieldCandidate> candidates, RecognisedField field) {
  for (final c in candidates) {
    if (c.field == field) return c.value;
  }
  return null;
}

DateTime? _date(List<FieldCandidate> candidates, RecognisedField field) {
  for (final c in candidates) {
    if (c.field == field) return c.date;
  }
  return null;
}

/// Third language used to check extensibility -- RQ-OCR-012.
class _GermanTestRules extends RecognitionLanguageRules {
  const _GermanTestRules();

  static const String _code = 'de';
  static const String _brandLabel = 'hersteller';

  @override
  String get languageCode => _code;

  @override
  Map<RecognisedField, List<String>> get fieldLabels => const {
    RecognisedField.brand: [_brandLabel],
  };

  @override
  DateOrder get dateOrder => DateOrder.dayMonthYear;

  @override
  String get decimalSeparator => ',';

  @override
  Map<String, int> get monthNames => const {};

  @override
  Map<String, int> get durationUnitsInMonths => const {};

  @override
  Map<PredefinedCategory, List<String>> get categoryKeywords => const {};
}

// RQ-OCR-004 / RQ-OCR-011 / RQ-OCR-012
void main() {
  group('ItemFieldExtractor -- RQ-OCR-004 / DEC-OCR-006', () {
    test('Given a French invoice, When extracted with the French rules, '
        'Then every field has the expected candidate', () {
      final c = _extractor.extract(_frenchInvoice, _french, _categories);
      expect(_value(c, RecognisedField.purchasePlace), 'DARTY Paris Wagram');
      expect(_date(c, RecognisedField.purchaseDate), DateTime(2026, 3, 14));
      expect(_value(c, RecognisedField.purchasePrice), '1299.99');
      expect(_value(c, RecognisedField.name), 'Téléviseur OLED 55 pouces');
      expect(_value(c, RecognisedField.brand), 'Samsung');
      expect(_value(c, RecognisedField.model), 'QE55S90D');
      expect(_value(c, RecognisedField.serialNumber), '0B7K3HAX600123');
      expect(_date(c, RecognisedField.warrantyEndDate), DateTime(2028, 3, 14));
      expect(_value(c, RecognisedField.category), _electronicsFr);
    });

    test(
      'Given an English rating label, When extracted with the English rules, '
      'Then the model and serial number hold the label values',
      () {
        final c = _extractor.extract(_englishLabel, _english, _categories);
        expect(_value(c, RecognisedField.model), 'RB34T675DSA');
        expect(_value(c, RecognisedField.serialNumber), '0A1B2C3D4E5F');
        expect(_value(c, RecognisedField.purchasePlace), isNull);
      },
    );

    test('Given an English invoice, When extracted with the English rules, '
        'Then the price, dates, name, place and category are found', () {
      final c = _extractor.extract(_englishInvoice, _english, _categories);
      expect(_value(c, RecognisedField.purchasePrice), '1249.50');
      expect(_date(c, RecognisedField.purchaseDate), DateTime(2026, 12, 3));
      expect(_date(c, RecognisedField.warrantyEndDate), DateTime(2028, 12, 3));
      expect(_value(c, RecognisedField.name), 'Kitchen knife set');
      expect(
        _value(c, RecognisedField.purchasePlace),
        'Best Electronics Store',
      );
      expect(_value(c, RecognisedField.category), _kitchenFr);
    });

    test('Given a text with no keyword of any proposed category, '
        'When extracted, Then no category candidate is produced', () {
      final c = _extractor.extract(_unrelatedText, _french, _categories);
      expect(_value(c, RecognisedField.category), isNull);
      expect(c, isEmpty);
    });

    test('Given a text holding the name of a custom category, '
        'When extracted, Then this category is the candidate', () {
      final c = _extractor.extract(
        'Rangement $_customCategory',
        _french,
        _categories,
      );
      expect(_value(c, RecognisedField.category), _customCategory);
    });

    test('Given the date "12/03/2026", When extracted, Then the French rules '
        'give 12 March 2026 and the English rules give 3 December 2026', () {
      final fr = _extractor.extract(_ambiguousDate, _french, _categories);
      final en = _extractor.extract(_ambiguousDate, _english, _categories);
      expect(_date(fr, RecognisedField.purchaseDate), DateTime(2026, 3, 12));
      expect(_date(en, RecognisedField.purchaseDate), DateTime(2026, 12, 3));
    });

    test('Given a textual French date, When extracted, Then it is parsed', () {
      final c = _extractor.extract('Le 5 mars 2026', _french, _categories);
      expect(_date(c, RecognisedField.purchaseDate), DateTime(2026, 3, 5));
    });

    test('Given an impossible date, When extracted, Then it is ignored', () {
      final c = _extractor.extract('Date : 31/02/2026', _french, _categories);
      expect(_date(c, RecognisedField.purchaseDate), isNull);
    });
  });

  group('Language extensibility -- RQ-OCR-012 / DEC-OCR-009', () {
    test('Given a test rule set registered for a third language, '
        'When extracted, Then the extractor applies its labels', () {
      final c = _extractor.extract(
        'Hersteller: Miele',
        const _GermanTestRules(),
        _categories,
      );
      expect(_value(c, RecognisedField.brand), 'Miele');
    });
  });
}
