// RQ-OCR-005 / RQ-OCR-011 / RQ-OCR-012 / DEC-OCR-007 / DEC-OCR-009
// Widget tests for the candidate review sheet and its language selector.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/domain/recognition/english_recognition_rules.dart';
import 'package:flutins/domain/recognition/field_candidate.dart';
import 'package:flutins/domain/recognition/french_recognition_rules.dart';
import 'package:flutins/domain/recognition/predefined_category.dart';
import 'package:flutins/domain/recognition/recognised_field.dart';
import 'package:flutins/domain/recognition/recognition_language_rules.dart';
import 'package:flutins/domain/recognition/recognition_languages.dart';
import 'package:flutins/presentation/item_form/recognition/recognition_review_sheet.dart';

import '../../../helpers/pump_app.dart';

const String _open = 'open';
const String _serial = 'SN-42';
const String _corrected = 'SN-99';
const String _brand = 'Sony';
const String _currentBrand = 'Samsung';
const String _dateText = 'Date: 12/03/2026';
const String _germanCode = 'de';
const String _germanName = 'DE';

/// Third language used to check extensibility -- RQ-OCR-012.
class _GermanTestRules extends RecognitionLanguageRules {
  const _GermanTestRules();

  @override
  String get languageCode => _germanCode;

  @override
  Map<RecognisedField, List<String>> get fieldLabels => const {};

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

/// Pumps a button opening the sheet; `onResult` receives its outcome.
Future<void> _pumpSheet(
  WidgetTester tester,
  RecognitionReviewRequest request,
  void Function(List<FieldCandidate>?) onResult,
) async {
  await tester.pumpWidget(
    localizedApp(
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async =>
                onResult(await showRecognitionReviewSheet(context, request)),
            child: const Text(_open),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text(_open));
  await tester.pumpAndSettle();
}

bool _checked(WidgetTester tester, RecognisedField field) => tester
    .widget<Checkbox>(find.byKey(RecognitionReviewSheet.checkboxKey(field, 0)))
    .value!;

// RQ-OCR-005 / RQ-OCR-011 / RQ-OCR-012
void main() {
  group('RecognitionReviewSheet -- RQ-OCR-005 / DEC-OCR-007', () {
    RecognitionReviewRequest barcodeRequest() => const RecognitionReviewRequest(
      fixedCandidates: [
        FieldCandidate(RecognisedField.serialNumber, _serial),
        FieldCandidate(RecognisedField.brand, _brand),
      ],
      languages: RecognitionLanguages.standard,
      initialLanguageCode: FrenchRecognitionRules.code,
      categories: [],
      currentValues: {RecognisedField.brand: _currentBrand},
    );

    testWidgets('Given candidates for an empty serial number and a filled '
        'brand, When the sheet opens, Then the serial number is selected and '
        'the brand is not', (tester) async {
      await _pumpSheet(tester, barcodeRequest(), (_) {});
      expect(_checked(tester, RecognisedField.serialNumber), isTrue);
      expect(_checked(tester, RecognisedField.brand), isFalse);
      expect(find.textContaining(_currentBrand), findsOneWidget);
    });

    testWidgets('Given the open sheet, When the user corrects the serial '
        'number and confirms, Then the sheet returns only the corrected '
        'serial number', (tester) async {
      List<FieldCandidate>? result;
      await _pumpSheet(tester, barcodeRequest(), (r) => result = r);
      await tester.enterText(
        find.byKey(
          RecognitionReviewSheet.valueKey(RecognisedField.serialNumber, 0),
        ),
        _corrected,
      );
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(result, [
        const FieldCandidate(RecognisedField.serialNumber, _corrected),
      ]);
    });

    testWidgets('Given the open sheet, When the user cancels, '
        'Then the sheet returns nothing', (tester) async {
      List<FieldCandidate>? result = const [];
      await _pumpSheet(tester, barcodeRequest(), (r) => result = r);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(result, isNull);
    });

    testWidgets('Given candidates without recognised text, When the sheet '
        'opens, Then no language selector is shown', (tester) async {
      await _pumpSheet(tester, barcodeRequest(), (_) {});
      expect(find.text('Document language'), findsNothing);
    });
  });

  group('Language change in review -- RQ-OCR-011 / RQ-OCR-012', () {
    testWidgets('Given a sheet opened with the French rules, When the user '
        'selects English, Then the candidates are derived again from the same '
        'text with the English rules', (tester) async {
      List<FieldCandidate>? result;
      await _pumpSheet(
        tester,
        const RecognitionReviewRequest(
          text: _dateText,
          languages: RecognitionLanguages.standard,
          initialLanguageCode: FrenchRecognitionRules.code,
          categories: [],
          currentValues: {},
        ),
        (r) => result = r,
      );
      expect(find.text('Mar 12, 2026'), findsOneWidget);
      await tester.tap(find.byKey(RecognitionReviewSheet.languageKey));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English').last);
      await tester.pumpAndSettle();
      expect(find.text('Dec 3, 2026'), findsOneWidget);
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(result, [
        FieldCandidate.forDate(
          RecognisedField.purchaseDate,
          DateTime(2026, 12, 3),
        ),
      ]);
    });

    testWidgets('Given a test rule set registered for a third language, When '
        'the sheet opens, Then the selector offers the third language', (
      tester,
    ) async {
      await _pumpSheet(
        tester,
        const RecognitionReviewRequest(
          text: _dateText,
          languages: RecognitionLanguages([
            EnglishRecognitionRules(),
            FrenchRecognitionRules(),
            _GermanTestRules(),
          ]),
          initialLanguageCode: EnglishRecognitionRules.code,
          categories: [],
          currentValues: {},
        ),
        (_) {},
      );
      await tester.tap(find.byKey(RecognitionReviewSheet.languageKey));
      await tester.pumpAndSettle();
      expect(find.text(_germanName), findsWidgets);
    });
  });
}
