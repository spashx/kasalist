// RQ-OCR-004 / RQ-OCR-011 / RQ-OCR-012 / DEC-OCR-006 / DEC-OCR-009
// Rule-based derivation of item field candidates from a recognised text.
// Pure Dart -- no dependency on Flutter or any infrastructure package.
// Generated with Claude Code

import 'dart:math' as math;

import '../value_objects/money.dart';
import 'category_option.dart';
import 'field_candidate.dart';
import 'recognised_field.dart';
import 'recognition_language_rules.dart';

/// Derives item field candidates from a recognised text with the words and
/// formats of one [RecognitionLanguageRules] -- RQ-OCR-004 / DEC-OCR-006.
///
/// The extractor holds the algorithm only; every word comes from the rule set
/// (RQ-OCR-012). The same text can be extracted again with another rule set
/// (RQ-OCR-011).
class ItemFieldExtractor {
  const ItemFieldExtractor();

  static const String _lineBreak = '\n';
  static const int _monthsPerYear = 12;
  static const int _century = 2000;
  static const int _twoDigitYearLength = 2;
  static const int _maxMonth = 12;
  static const int _maxDay = 31;
  static final RegExp _wordChar = RegExp('[a-z0-9]');
  static final RegExp _letter = RegExp('[a-z]');
  static final RegExp _leadingSeparators = RegExp(r'^[\s:#.\-–°]*');
  static final RegExp _token = RegExp(r'[A-Za-z0-9][A-Za-z0-9\-/.]{2,}');
  static final RegExp _isoDate = RegExp(
    r'(?<!\d)(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})(?!\d)',
  );
  static final RegExp _numericDate = RegExp(
    r'(?<!\d)(\d{1,2})[/.\-](\d{1,2})[/.\-](\d{4}|\d{2})(?!\d)',
  );
  static final RegExp _textualDayFirst = RegExp(
    r'(?<!\d)(\d{1,2})(?:er|st|nd|rd|th)?\s+([a-z]+)\.?\s+(\d{4})(?!\d)',
  );
  static final RegExp _textualMonthFirst = RegExp(
    r'(?<![a-z])([a-z]+)\.?\s+(\d{1,2})(?:st|nd|rd|th)?,?\s+(\d{4})(?!\d)',
  );
  static final RegExp _duration = RegExp(r'(?<!\d)(\d{1,2})\s*([a-z]+)');

  /// Accented characters and their unaccented form -- RQ-OCR-004.
  static const Map<String, String> _accents = {
    'à': 'a',
    'â': 'a',
    'ä': 'a',
    'á': 'a',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'î': 'i',
    'ï': 'i',
    'í': 'i',
    'ô': 'o',
    'ö': 'o',
    'ó': 'o',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ú': 'u',
    'ç': 'c',
    'ñ': 'n',
    'ÿ': 'y',
  };

  /// Candidates found in [text], at most one per field, in field order --
  /// RQ-OCR-004. The category is taken only among [categories].
  List<FieldCandidate> extract(
    String text,
    RecognitionLanguageRules rules,
    List<CategoryOption> categories,
  ) {
    final doc = _Document(text, rules);
    final brand = _textAfterLabel(doc, RecognisedField.brand);
    final model = _firstToken(_textAfterLabel(doc, RecognisedField.model));
    final serial = _firstToken(
      _textAfterLabel(doc, RecognisedField.serialNumber),
    );
    final price = _purchasePrice(doc);
    final purchaseDate = _purchaseDate(doc);
    final warrantyEnd = _warrantyEnd(doc, purchaseDate);
    final name =
        _textAfterLabel(doc, RecognisedField.name) ??
        (brand != null && model != null ? '$brand $model' : null);
    final place =
        _textAfterLabel(doc, RecognisedField.purchasePlace) ??
        (price != null || purchaseDate != null ? _headerLine(doc) : null);
    final category = _category(doc, name, categories);

    return [
      if (name != null) FieldCandidate(RecognisedField.name, name),
      if (category != null) FieldCandidate(RecognisedField.category, category),
      if (brand != null) FieldCandidate(RecognisedField.brand, brand),
      if (model != null) FieldCandidate(RecognisedField.model, model),
      if (serial != null) FieldCandidate(RecognisedField.serialNumber, serial),
      if (place != null) FieldCandidate(RecognisedField.purchasePlace, place),
      if (price != null) FieldCandidate(RecognisedField.purchasePrice, price),
      if (purchaseDate != null)
        FieldCandidate.forDate(RecognisedField.purchaseDate, purchaseDate),
      if (warrantyEnd != null)
        FieldCandidate.forDate(RecognisedField.warrantyEndDate, warrantyEnd),
    ];
  }

  /// Lower-case, unaccented copy of [s] of the same length -- RQ-OCR-004.
  static String normalise(String s) {
    final out = StringBuffer();
    for (final c in s.split('')) {
      final lower = c.toLowerCase();
      final single = lower.length == 1 ? lower : c;
      out.write(_accents[single] ?? single);
    }
    return out.toString();
  }

  /// Index of [word] in [text] at word boundaries, or -1 -- RQ-OCR-004.
  static int _findWord(String text, String word) {
    if (word.isEmpty) return -1;
    var from = 0;
    while (true) {
      final i = text.indexOf(word, from);
      if (i < 0) return -1;
      final end = i + word.length;
      final startOk = i == 0 || !_wordChar.hasMatch(text[i - 1]);
      final endOk = end == text.length || !_wordChar.hasMatch(text[end]);
      if (startOk && endOk) return i;
      from = i + 1;
    }
  }

  /// Text following the first label of [field] found, by label priority, or
  /// the next line when nothing follows the label -- RQ-OCR-004.
  String? _textAfterLabel(_Document doc, RecognisedField field) {
    final hit = doc.findLabel(field);
    if (hit == null) return null;
    var rest = doc.lines[hit.line]
        .substring(hit.end)
        .replaceFirst(_leadingSeparators, '')
        .trim();
    if (rest.isEmpty && hit.line + 1 < doc.lines.length) {
      rest = doc.lines[hit.line + 1];
    }
    return rest.isEmpty ? null : rest;
  }

  // RQ-OCR-004
  String? _firstToken(String? text) =>
      text == null ? null : _token.firstMatch(text)?.group(0);

  /// Last amount of the first total line, as a plain decimal -- RQ-OCR-004.
  String? _purchasePrice(_Document doc) {
    final hit = doc.findLabel(RecognisedField.purchasePrice);
    if (hit == null) return null;
    var amounts = doc.amounts(doc.lines[hit.line].substring(hit.end));
    if (amounts.isEmpty && hit.line + 1 < doc.lines.length) {
      amounts = doc.amounts(doc.lines[hit.line + 1]);
    }
    return amounts.isEmpty ? null : amounts.last;
  }

  /// Date of the first date label, else the first date outside warranty
  /// lines -- RQ-OCR-004.
  DateTime? _purchaseDate(_Document doc) {
    final hit = doc.findLabel(RecognisedField.purchaseDate);
    if (hit != null) {
      final date =
          _firstDate(doc, doc.normalised[hit.line].substring(hit.end)) ??
          (hit.line + 1 < doc.lines.length
              ? _firstDate(doc, doc.normalised[hit.line + 1])
              : null);
      if (date != null) return date;
    }
    for (var i = 0; i < doc.lines.length; i++) {
      if (doc.hasLabel(i, RecognisedField.warrantyEndDate)) continue;
      final date = _firstDate(doc, doc.normalised[i]);
      if (date != null) return date;
    }
    return null;
  }

  /// Date of the warranty line, else purchase date plus its duration --
  /// RQ-OCR-004.
  DateTime? _warrantyEnd(_Document doc, DateTime? purchaseDate) {
    final hit = doc.findLabel(RecognisedField.warrantyEndDate);
    if (hit == null) return null;
    final rest = doc.normalised[hit.line].substring(hit.end);
    final date = _firstDate(doc, rest);
    if (date != null || purchaseDate == null) return date;
    for (final m in _duration.allMatches(rest)) {
      final months = doc.durationUnits[m.group(2)];
      if (months != null) {
        return _addMonths(purchaseDate, int.parse(m.group(1)!) * months);
      }
    }
    return null;
  }

  /// First line with letters and no date, amount or label: the seller name at
  /// the top of an invoice -- RQ-OCR-004.
  String? _headerLine(_Document doc) {
    for (var i = 0; i < doc.lines.length; i++) {
      final n = doc.normalised[i];
      if (!_letter.hasMatch(n)) continue;
      if (_firstDate(doc, n) != null || doc.amounts(doc.lines[i]).isNotEmpty) {
        continue;
      }
      if (RecognisedField.values.any((f) => doc.hasLabel(i, f))) continue;
      return doc.lines[i];
    }
    return null;
  }

  /// Proposed category named by a keyword or its label, searched in the name
  /// first, then in the whole text -- RQ-OCR-004.
  String? _category(
    _Document doc,
    String? name,
    List<CategoryOption> categories,
  ) {
    final texts = [if (name != null) normalise(name), doc.normalisedText];
    for (final t in texts) {
      for (final option in categories) {
        final keywords = option.predefined == null
            ? const <String>[]
            : doc.rules.categoryKeywords[option.predefined] ?? const [];
        for (final k in keywords) {
          if (_findWord(t, normalise(k)) >= 0) return option.label;
        }
        if (_findWord(t, normalise(option.label)) >= 0) return option.label;
      }
    }
    return null;
  }

  /// First valid date of the normalised [text], by position -- RQ-OCR-004.
  DateTime? _firstDate(_Document doc, String text) {
    final found = <int, DateTime>{};
    void keep(int start, DateTime? d) {
      if (d != null && !found.containsKey(start)) found[start] = d;
    }

    for (final m in _isoDate.allMatches(text)) {
      keep(m.start, _date(m.group(1)!, m.group(2)!, m.group(3)!));
    }
    for (final m in _numericDate.allMatches(text)) {
      final dayFirst = doc.rules.dateOrder == DateOrder.dayMonthYear;
      final day = dayFirst ? m.group(1)! : m.group(2)!;
      final month = dayFirst ? m.group(2)! : m.group(1)!;
      keep(m.start, _date(m.group(3)!, month, day));
    }
    for (final m in _textualDayFirst.allMatches(text)) {
      final month = doc.months[m.group(2)];
      if (month != null) {
        keep(m.start, _date(m.group(3)!, '$month', m.group(1)!));
      }
    }
    for (final m in _textualMonthFirst.allMatches(text)) {
      final month = doc.months[m.group(1)];
      if (month != null) {
        keep(m.start, _date(m.group(3)!, '$month', m.group(2)!));
      }
    }
    if (found.isEmpty) return null;
    return found[found.keys.reduce(math.min)];
  }

  /// Valid calendar date, or null (31/02 is rejected) -- RQ-OCR-004.
  static DateTime? _date(String year, String month, String day) {
    var y = int.parse(year);
    if (year.length == _twoDigitYearLength) y += _century;
    final m = int.parse(month);
    final d = int.parse(day);
    if (m < 1 || m > _maxMonth || d < 1 || d > _maxDay) return null;
    final date = DateTime(y, m, d);
    return date.month == m && date.day == d ? date : null;
  }

  /// [date] plus [months], the day clamped to the month length -- RQ-OCR-004.
  static DateTime _addMonths(DateTime date, int months) {
    final total = date.month - 1 + months;
    final year = date.year + total ~/ _monthsPerYear;
    final month = total % _monthsPerYear + 1;
    final lastDay = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, math.min(date.day, lastDay));
  }
}

/// Position of a label in a line -- RQ-OCR-004.
class _LabelHit {
  const _LabelHit(this.line, this.end);

  final int line;
  final int end;
}

/// Recognised text split in lines, with the normalised words of one rule set
/// -- RQ-OCR-004.
class _Document {
  _Document(String text, this.rules)
    : lines = [
        for (final l in text.split(ItemFieldExtractor._lineBreak))
          if (l.trim().isNotEmpty) l.trim(),
      ] {
    normalised = [for (final l in lines) ItemFieldExtractor.normalise(l)];
    normalisedText = normalised.join(ItemFieldExtractor._lineBreak);
    months = {
      for (final e in rules.monthNames.entries)
        ItemFieldExtractor.normalise(e.key): e.value,
    };
    durationUnits = {
      for (final e in rules.durationUnitsInMonths.entries)
        ItemFieldExtractor.normalise(e.key): e.value,
    };
    final groups = rules.thousandsSeparators.split('').map(RegExp.escape);
    final group = '[${groups.join()}]';
    final decimal = RegExp.escape(rules.decimalSeparator);
    _amount = RegExp(
      '(?<!\\d)(?:\\d{1,3}(?:$group\\d{3})+|\\d+)$decimal\\d{2}(?!\\d)',
    );
    _groupChars = RegExp(group);
  }

  static const String _plainDecimal = '.';

  final RecognitionLanguageRules rules;
  final List<String> lines;
  late final List<String> normalised;
  late final String normalisedText;
  late final Map<String, int> months;
  late final Map<String, int> durationUnits;
  late final RegExp _amount;
  late final RegExp _groupChars;

  // RQ-OCR-004
  List<String> _labels(RecognisedField field) => [
    for (final l in rules.fieldLabels[field] ?? const <String>[])
      ItemFieldExtractor.normalise(l),
  ];

  /// First label of [field] found, labels by priority then lines in order --
  /// RQ-OCR-004.
  _LabelHit? findLabel(RecognisedField field) {
    for (final label in _labels(field)) {
      for (var i = 0; i < lines.length; i++) {
        final at = ItemFieldExtractor._findWord(normalised[i], label);
        if (at >= 0) return _LabelHit(i, at + label.length);
      }
    }
    return null;
  }

  /// Whether line [i] holds a label of [field] -- RQ-OCR-004.
  bool hasLabel(int i, RecognisedField field) => _labels(
    field,
  ).any((l) => ItemFieldExtractor._findWord(normalised[i], l) >= 0);

  /// Amounts of [text] as plain decimals (`1299.99`) -- RQ-OCR-004.
  List<String> amounts(String text) => [
    for (final m in _amount.allMatches(text))
      ?Money.tryParse(
        m
            .group(0)!
            .replaceAll(_groupChars, '')
            .replaceAll(rules.decimalSeparator, _plainDecimal),
      )?.toDecimalString(),
  ];
}
