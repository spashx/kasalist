// RQ-OCR-004 / RQ-OCR-012 / DEC-OCR-009
// Words and formats of one recognition language, read by the field extractor.
// Pure Dart -- no dependency on Flutter or any infrastructure package.
// Generated with Claude Code

import 'predefined_category.dart';
import 'recognised_field.dart';

/// Order of the day, month and year in a numeric date -- RQ-OCR-004.
enum DateOrder { dayMonthYear, monthDayYear }

/// Rule set of one recognition language -- RQ-OCR-012 / DEC-OCR-009.
///
/// A new language is added by one implementation registered in
/// `RecognitionLanguages`; the extractor holds no language-specific word.
/// Words are written naturally: the extractor compares them case- and
/// accent-insensitively.
abstract class RecognitionLanguageRules {
  const RecognitionLanguageRules();

  static const String _comma = ',';
  static const String _spaces = ' \u00a0\u202f';

  /// ISO 639-1 code of the language (`en`, `fr`) -- RQ-OCR-010.
  String get languageCode;

  /// Labels announcing the value of a field, by priority -- RQ-OCR-004.
  Map<RecognisedField, List<String>> get fieldLabels;

  /// Order of the components of a numeric date -- RQ-OCR-004.
  DateOrder get dateOrder;

  /// Decimal separator of amounts -- RQ-OCR-004.
  String get decimalSeparator;

  /// Thousands separators of amounts -- RQ-OCR-004.
  String get thousandsSeparators =>
      decimalSeparator == _comma ? '.$_spaces' : '$_comma$_spaces';

  /// Month names and abbreviations, to month number -- RQ-OCR-004.
  Map<String, int> get monthNames;

  /// Warranty duration units, to number of months -- RQ-OCR-004.
  Map<String, int> get durationUnitsInMonths;

  /// Keywords of each predefined category -- RQ-OCR-004.
  Map<PredefinedCategory, List<String>> get categoryKeywords;
}
