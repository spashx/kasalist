// RQ-OCR-010 / RQ-OCR-012 / DEC-OCR-009 / DEC-OCR-010
// Unit tests for the recognition language registry and the language in effect.
// Generated with Claude Code

import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/domain/recognition/recognition_languages.dart';

const _english = 'en';
const _french = 'fr';
const _unsupported = 'xx';

// RQ-OCR-010 / RQ-OCR-012
void main() {
  group('RecognitionLanguages -- RQ-OCR-012 / DEC-OCR-009', () {
    const registry = RecognitionLanguages.standard;

    test('Given the standard registry, When listed, '
        'Then English and French are registered', () {
      expect(registry.codes, [_english, _french]);
    });

    test('Given the setting "application language" and the application in '
        'French, When resolved, Then the French rules are in effect', () {
      expect(
        registry
            .effective(settingCode: null, appLanguageCode: _french)
            .languageCode,
        _french,
      );
    });

    test('Given the setting English and the application in French, '
        'When resolved, Then the English rules are in effect', () {
      expect(
        registry
            .effective(settingCode: _english, appLanguageCode: _french)
            .languageCode,
        _english,
      );
    });

    test('Given a setting naming no registered language and an application '
        'language without rule set, When resolved, '
        'Then the English rules are in effect', () {
      expect(
        registry
            .effective(settingCode: _unsupported, appLanguageCode: _unsupported)
            .languageCode,
        _english,
      );
    });
  });
}
