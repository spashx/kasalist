// RQ-OCR-010 / RQ-OCR-012 / DEC-OCR-009 / DEC-OCR-010
// Widget tests of the recognition language choice of the settings screen.
// Generated with Claude Code

import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/providers/recognition_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/domain/recognition/english_recognition_rules.dart';
import 'package:flutins/domain/recognition/french_recognition_rules.dart';
import 'package:flutins/domain/recognition/predefined_category.dart';
import 'package:flutins/domain/recognition/recognised_field.dart';
import 'package:flutins/domain/recognition/recognition_language_rules.dart';
import 'package:flutins/domain/recognition/recognition_languages.dart';
import 'package:flutins/l10n/generated/app_localizations.dart';
import 'package:flutins/presentation/settings/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_database.dart';

const Key _dropdown = Key('settingsRecognitionLanguageDropdown');
const String _germanCode = 'de';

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

// RQ-OCR-010 / RQ-OCR-012
void main() {
  late AppDatabase db;

  setUp(() => db = createTestDatabase());
  tearDown(() async => db.close());

  Future<ProviderContainer> pump(
    WidgetTester tester, {
    RecognitionLanguages languages = RecognitionLanguages.standard,
  }) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        recognitionLanguagesProvider.overrideWithValue(languages),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          locale: Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  group('Recognition language setting -- RQ-OCR-010 / DEC-OCR-010', () {
    testWidgets('Given default settings, When the settings open, Then the '
        'recognition language shows "Application language"', (tester) async {
      await pump(tester);
      expect(
        find.descendant(
          of: find.byKey(_dropdown),
          matching: find.text('Application language'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Given the settings, When the user selects English, '
        'Then English is stored as recognition language', (tester) async {
      final container = await pump(tester);
      await tester.tap(find.byKey(_dropdown));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English').last);
      await tester.pumpAndSettle();
      final saved = await tester.runAsync(
        () => container.read(settingsRepositoryProvider).load(),
      );
      expect(saved!.recognitionLanguageCode, EnglishRecognitionRules.code);
    });

    testWidgets('Given a test rule set registered for a third language, When '
        'the settings open, Then the third language is offered', (
      tester,
    ) async {
      await pump(
        tester,
        languages: const RecognitionLanguages([
          EnglishRecognitionRules(),
          FrenchRecognitionRules(),
          _GermanTestRules(),
        ]),
      );
      await tester.tap(find.byKey(_dropdown));
      await tester.pumpAndSettle();
      expect(find.text('DE'), findsWidgets);
    });
  });
}
