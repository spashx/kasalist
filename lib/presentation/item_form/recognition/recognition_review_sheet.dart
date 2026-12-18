// RQ-OCR-005 / RQ-OCR-011 / RQ-OCR-012 / DEC-OCR-007 / DEC-OCR-009 / RQ-DSN-001 / RQ-LNG-001
// Modal sheet reviewing recognised values before they pre-fill the item form.
// Generated with Claude Code

import 'package:flutter/material.dart';

import '../../../core/formatting/app_formatters.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../domain/entities/app_settings.dart';
import '../../../domain/recognition/category_option.dart';
import '../../../domain/recognition/field_candidate.dart';
import '../../../domain/recognition/item_field_extractor.dart';
import '../../../domain/recognition/recognised_field.dart';
import '../../../domain/recognition/recognition_language_rules.dart';
import '../../../domain/recognition/recognition_languages.dart';
import '../../common/l10n_extension.dart';
import 'recognition_labels.dart';

/// What the review shows -- RQ-OCR-005 / RQ-OCR-011.
///
/// [text] is the recognised text, extracted again when the language changes;
/// null for a barcode reading, whose values are [fixedCandidates].
/// [currentValues] holds the displayed value of every non-empty form field.
class RecognitionReviewRequest {
  const RecognitionReviewRequest({
    this.text,
    this.fixedCandidates = const [],
    required this.languages,
    required this.initialLanguageCode,
    required this.categories,
    required this.currentValues,
  });

  final String? text;
  final List<FieldCandidate> fixedCandidates;
  final RecognitionLanguages languages;
  final String initialLanguageCode;
  final List<CategoryOption> categories;
  final Map<RecognisedField, String> currentValues;

  /// Candidates with the rules of [rules] -- RQ-OCR-004 / RQ-OCR-011.
  List<FieldCandidate> candidates(RecognitionLanguageRules rules) => [
    ...fixedCandidates,
    if (text != null)
      ...const ItemFieldExtractor().extract(text!, rules, categories),
  ];
}

/// Opens the review; returns the confirmed values, or null when cancelled --
/// RQ-OCR-005.
Future<List<FieldCandidate>?> showRecognitionReviewSheet(
  BuildContext context,
  RecognitionReviewRequest request,
) => showModalBottomSheet<List<FieldCandidate>>(
  context: context,
  isScrollControlled: true,
  builder: (_) => RecognitionReviewSheet(request: request),
);

/// Candidate review sheet -- RQ-OCR-005 / RQ-OCR-011 / DEC-OCR-007.
class RecognitionReviewSheet extends StatefulWidget {
  const RecognitionReviewSheet({super.key, required this.request});

  final RecognitionReviewRequest request;

  /// Key of the language selector -- RQ-OCR-011.
  static const Key languageKey = ValueKey('recognition-language');

  static const String _checkboxPrefix = 'recognition-check';
  static const String _valuePrefix = 'recognition-value';

  /// Key of the selection box of the [index]-th candidate of [field] --
  /// RQ-OCR-005.
  static Key checkboxKey(RecognisedField field, int index) =>
      ValueKey('$_checkboxPrefix-${field.name}-$index');

  /// Key of the value editor of the [index]-th candidate of [field] --
  /// RQ-OCR-005.
  static Key valueKey(RecognisedField field, int index) =>
      ValueKey('$_valuePrefix-${field.name}-$index');

  @override
  State<RecognitionReviewSheet> createState() => _RecognitionReviewSheetState();
}

/// One reviewed candidate -- RQ-OCR-005.
class _Row {
  _Row(this.candidate, this.index, {required this.selected})
    : controller = TextEditingController(text: candidate.value),
      date = candidate.date;

  final FieldCandidate candidate;
  final int index;
  final TextEditingController controller;
  DateTime? date;
  bool selected;

  RecognisedField get field => candidate.field;
}

// RQ-OCR-005 / RQ-OCR-011
class _RecognitionReviewSheetState extends State<RecognitionReviewSheet> {
  static final DateTime _firstDate = DateTime(1900);
  static final DateTime _lastDate = DateTime(2100);

  late RecognitionLanguageRules _rules;
  List<_Row> _rows = const [];

  RecognitionReviewRequest get _request => widget.request;

  // RQ-OCR-005 / RQ-OCR-011
  @override
  void initState() {
    super.initState();
    _rules = _request.languages.effective(
      settingCode: _request.initialLanguageCode,
      appLanguageCode: null,
    );
    _derive();
  }

  // RQ-OCR-005
  @override
  void dispose() {
    for (final r in _rows) {
      r.controller.dispose();
    }
    super.dispose();
  }

  /// Builds the rows from the candidates of the current rules; a row is
  /// preselected only when its form field is empty and no earlier row of the
  /// same field is selected -- RQ-OCR-005 / RQ-OCR-011.
  void _derive() {
    for (final r in _rows) {
      r.controller.dispose();
    }
    final counts = <RecognisedField, int>{};
    final selectedFields = <RecognisedField>{};
    _rows = [
      for (final c in _request.candidates(_rules))
        _Row(
          c,
          counts.update(c.field, (n) => n + 1, ifAbsent: () => 0),
          selected:
              !_request.currentValues.containsKey(c.field) &&
              selectedFields.add(c.field),
        ),
    ];
  }

  // RQ-OCR-011
  void _changeLanguage(String? code) {
    final rules = _request.languages.byCode(code);
    if (rules == null) return;
    setState(() {
      _rules = rules;
      _derive();
    });
  }

  /// Selects [row] alone among the rows of its field -- RQ-OCR-005.
  void _toggle(_Row row, bool selected) {
    setState(() {
      if (selected) {
        for (final r in _rows) {
          if (r.field == row.field) r.selected = false;
        }
      }
      row.selected = selected;
    });
  }

  // RQ-OCR-005
  Future<void> _pickDate(_Row row) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: row.date ?? DateTime.now(),
      firstDate: _firstDate,
      lastDate: _lastDate,
    );
    if (picked != null) setState(() => row.date = picked);
  }

  /// Confirmed values, edited by the user -- RQ-OCR-005.
  List<FieldCandidate> _result() => [
    for (final r in _rows)
      if (r.selected) ?_confirmed(r),
  ];

  /// Edited value of [row], or null when it was emptied -- RQ-OCR-005.
  FieldCandidate? _confirmed(_Row row) {
    if (row.field.isDate) {
      final date = row.date;
      return date == null ? null : FieldCandidate.forDate(row.field, date);
    }
    final text = row.controller.text.trim();
    return text.isEmpty ? null : FieldCandidate(row.field, text);
  }

  // RQ-OCR-005 / RQ-OCR-011 / RQ-DSN-001
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final formatters = AppFormatters(
      l10n.localeName,
      SupportedCurrencies.defaultCode,
    );
    final anySelected = _rows.any((r) => r.selected);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: SemanticTokens.spaceDefault,
          right: SemanticTokens.spaceDefault,
          top: SemanticTokens.spaceDefault,
          bottom:
              MediaQuery.viewInsetsOf(context).bottom +
              SemanticTokens.spaceDefault,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.recognitionReviewTitle,
              style: theme.textTheme.titleMedium,
            ),
            if (_request.text != null)
              Row(
                children: [
                  Expanded(child: Text(l10n.recognitionReviewLanguage)),
                  DropdownButton<String>(
                    key: RecognitionReviewSheet.languageKey,
                    value: _rules.languageCode,
                    onChanged: _changeLanguage,
                    items: [
                      for (final code in _request.languages.codes)
                        DropdownMenuItem(
                          value: code,
                          child: Text(recognitionLanguageName(l10n, code)),
                        ),
                    ],
                  ),
                ],
              ),
            const SizedBox(height: SemanticTokens.spaceSmall),
            if (_rows.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: SemanticTokens.spaceDefault,
                ),
                child: Text(l10n.recognitionNoValueFound),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final r in _rows) _buildRow(context, r, formatters),
                  ],
                ),
              ),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              spacing: SemanticTokens.spaceSmall,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.commonCancel),
                ),
                FilledButton(
                  onPressed: anySelected
                      ? () => Navigator.of(context).pop(_result())
                      : null,
                  child: Text(l10n.recognitionReviewApply),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // RQ-OCR-005 / RQ-DSN-001
  Widget _buildRow(BuildContext context, _Row row, AppFormatters formatters) {
    final l10n = context.l10n;
    final current = _request.currentValues[row.field];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Checkbox(
        key: RecognitionReviewSheet.checkboxKey(row.field, row.index),
        value: row.selected,
        onChanged: (v) => _toggle(row, v ?? false),
      ),
      title: Text(recognisedFieldLabel(l10n, row.field)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (row.field.isDate)
            TextButton.icon(
              key: RecognitionReviewSheet.valueKey(row.field, row.index),
              onPressed: () => _pickDate(row),
              icon: const Icon(Icons.event_outlined),
              label: Text(row.date == null ? '' : formatters.date(row.date!)),
            )
          else
            TextField(
              key: RecognitionReviewSheet.valueKey(row.field, row.index),
              controller: row.controller,
            ),
          if (current != null)
            Text(l10n.recognitionReviewCurrentValue(current)),
        ],
      ),
    );
  }
}
