// RQ-OCR-010 / RQ-OCR-011 / RQ-OCR-012 / DEC-OCR-009 / DEC-OCR-010
// Registry of the recognition languages and resolution of the language in effect.
// Pure Dart -- no dependency on Flutter or any infrastructure package.
// Generated with Claude Code

import 'english_recognition_rules.dart';
import 'french_recognition_rules.dart';
import 'recognition_language_rules.dart';

/// The only list of recognition languages -- RQ-OCR-012 / DEC-OCR-009.
///
/// The extractor, the settings screen and the review read it; tests inject
/// another instance.
class RecognitionLanguages {
  const RecognitionLanguages(this.languages);

  /// Languages shipped with the application -- RQ-OCR-010.
  static const RecognitionLanguages standard = RecognitionLanguages([
    EnglishRecognitionRules(),
    FrenchRecognitionRules(),
  ]);

  final List<RecognitionLanguageRules> languages;

  /// Codes of the registered languages, in registry order -- RQ-OCR-012.
  List<String> get codes => [for (final l in languages) l.languageCode];

  /// Rule set of [code], or null if no language has this code -- RQ-OCR-010.
  RecognitionLanguageRules? byCode(String? code) {
    for (final l in languages) {
      if (l.languageCode == code) return l;
    }
    return null;
  }

  /// Language in effect -- RQ-OCR-010 / DEC-OCR-010: the setting when it names
  /// a registered language, else the application language, else English.
  RecognitionLanguageRules effective({
    required String? settingCode,
    required String? appLanguageCode,
  }) =>
      byCode(settingCode) ??
      byCode(appLanguageCode) ??
      byCode(EnglishRecognitionRules.code) ??
      languages.first;
}
