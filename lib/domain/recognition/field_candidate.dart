// RQ-OCR-003 / RQ-OCR-004 / RQ-OCR-005 / DEC-OCR-006
// One value proposed by a recognition for one item form field.
// Pure Dart -- no dependency on Flutter or any infrastructure package.
// Generated with Claude Code

import 'recognised_field.dart';

/// Value proposed for [field] -- RQ-OCR-004 / RQ-OCR-005.
///
/// [value] is the text shown to the user: free text for text fields, a plain
/// decimal amount (`1299.99`) for the purchase price, an ISO date
/// (`2026-03-14`) for date fields, which also carry [date].
class FieldCandidate {
  const FieldCandidate(this.field, this.value, {this.date});

  /// Builds a date candidate whose [value] is the ISO date -- RQ-OCR-004.
  factory FieldCandidate.forDate(RecognisedField field, DateTime date) =>
      FieldCandidate(field, isoDate(date), date: date);

  static const int _monthDigits = 2;
  static const int _yearDigits = 4;
  static const String _isoSeparator = '-';
  static const String _padding = '0';

  final RecognisedField field;
  final String value;
  final DateTime? date;

  /// `yyyy-MM-dd` text of [date] -- RQ-OCR-004.
  static String isoDate(DateTime date) => [
    date.year.toString().padLeft(_yearDigits, _padding),
    date.month.toString().padLeft(_monthDigits, _padding),
    date.day.toString().padLeft(_monthDigits, _padding),
  ].join(_isoSeparator);

  // RQ-OCR-005
  @override
  bool operator ==(Object other) =>
      other is FieldCandidate &&
      other.field == field &&
      other.value == value &&
      other.date == date;

  // RQ-OCR-005
  @override
  int get hashCode => Object.hash(field, value, date);

  // RQ-OCR-005
  @override
  String toString() => 'FieldCandidate(${field.name}: $value)';
}
