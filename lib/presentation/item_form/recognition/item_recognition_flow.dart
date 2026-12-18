// RQ-OCR-001 / RQ-OCR-005 / RQ-OCR-006 / RQ-OCR-009 / RQ-OCR-010 / DEC-OCR-007 / DEC-OCR-010 / RQ-DSN-001
// Runs a recognition from the item form: progress, review or empty-result message, application.
// Generated with Claude Code

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/formatting/app_formatters.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../data/providers/media_providers.dart';
import '../../../data/providers/recognition_providers.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../domain/entities/app_settings.dart';
import '../../../domain/entities/media_attachment.dart';
import '../../../domain/recognition/field_candidate.dart';
import '../../../domain/recognition/recognised_field.dart';
import '../../common/l10n_extension.dart';
import '../item_form_controller.dart';
import 'recognisable_document.dart';
import 'recognition_labels.dart';
import 'recognition_review_sheet.dart';

/// Outcome of a recognition: a text to extract, or ready values (barcodes)
/// -- RQ-OCR-004.
class RecognitionOutcome {
  const RecognitionOutcome.text(String this.text) : candidates = const [];

  const RecognitionOutcome.values(this.candidates) : text = null;

  final String? text;
  final List<FieldCandidate> candidates;
}

/// Recognition flow of one item form -- RQ-OCR-005 / DEC-OCR-007.
class ItemRecognitionFlow {
  ItemRecognitionFlow({
    required this.ref,
    required this.notifier,
    required this.currentState,
    required this.onApplied,
  });

  final WidgetRef ref;
  final ItemFormController notifier;
  final ItemFormState Function() currentState;

  /// Called after values were copied into the form, to refresh its fields.
  final VoidCallback onApplied;

  /// Recognises the text of an attached image or PDF document -- RQ-OCR-001.
  Future<void> recogniseDocument(
    BuildContext context,
    MediaAttachment document,
  ) async {
    final kind = RecognisableDocument.kindOf(document.fileName);
    if (kind == null) return;
    final service = ref.read(textRecognitionServiceProvider);
    final store = ref.read(mediaStoreProvider);
    await run(context, () async {
      final Uint8List bytes = await store.read(document.storageKey);
      final text = kind == RecognisableKind.pdf
          ? await service.recognisePdf(bytes)
          : await service.recogniseImage(bytes);
      return RecognitionOutcome.text(text);
    });
  }

  /// Shows the progress while [recognise] runs, then the review or the
  /// empty-result message; a failure counts as no value -- RQ-OCR-005 /
  /// RQ-OCR-006 / RQ-OCR-009.
  Future<void> run(
    BuildContext context,
    Future<RecognitionOutcome> Function() recognise,
  ) async {
    final navigator = Navigator.of(context, rootNavigator: true);
    unawaited(_showProgress(context));
    RecognitionOutcome? outcome;
    try {
      outcome = await recognise();
    } on Object {
      outcome = null;
    } finally {
      navigator.pop();
    }
    if (!context.mounted) return;
    final request = outcome == null ? null : _request(context, outcome);
    final languages = request?.languages;
    final hasCandidates =
        request != null &&
        request
            .candidates(languages!.byCode(request.initialLanguageCode)!)
            .isNotEmpty;
    if (!hasCandidates) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.recognitionNoValueFound)),
      );
      return;
    }
    final confirmed = await showRecognitionReviewSheet(context, request);
    if (confirmed == null || confirmed.isEmpty) return;
    notifier.applyRecognisedValues(confirmed);
    onApplied();
  }

  // RQ-OCR-009 / RQ-DSN-001
  Future<void> _showProgress(BuildContext context) => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: SemanticTokens.spaceDefault),
            Expanded(child: Text(dialogContext.l10n.recognitionInProgress)),
          ],
        ),
      ),
    ),
  );

  /// Review request with the language in effect -- RQ-OCR-010 / DEC-OCR-010.
  RecognitionReviewRequest _request(
    BuildContext context,
    RecognitionOutcome outcome,
  ) {
    final l10n = context.l10n;
    final languages = ref.read(recognitionLanguagesProvider);
    final settings = ref.read(appSettingsProvider).value;
    final effective = languages.effective(
      settingCode: settings?.recognitionLanguageCode,
      appLanguageCode: Localizations.localeOf(context).languageCode,
    );
    return RecognitionReviewRequest(
      text: outcome.text,
      fixedCandidates: outcome.candidates,
      languages: languages,
      initialLanguageCode: effective.languageCode,
      categories: recognitionCategoryOptions(l10n, notifier.existingCategories),
      currentValues: _currentValues(
        currentState(),
        AppFormatters(
          l10n.localeName,
          settings?.currencyCode ?? SupportedCurrencies.defaultCode,
        ),
      ),
    );
  }

  /// Displayed value of every non-empty form field -- RQ-OCR-005.
  static Map<RecognisedField, String> _currentValues(
    ItemFormState s,
    AppFormatters formatters,
  ) {
    final values = <RecognisedField, String?>{
      RecognisedField.name: s.name,
      RecognisedField.category: s.category,
      RecognisedField.brand: s.brand,
      RecognisedField.model: s.model,
      RecognisedField.serialNumber: s.serialNumber,
      RecognisedField.purchasePlace: s.purchasePlace,
      RecognisedField.purchasePrice: s.purchasePriceText,
      RecognisedField.purchaseDate: formatters.date(s.acquisitionDate),
      RecognisedField.warrantyEndDate: s.warrantyEndDate == null
          ? null
          : formatters.date(s.warrantyEndDate!),
    };
    return {
      for (final e in values.entries)
        if (e.value != null && e.value!.trim().isNotEmpty) e.key: e.value!,
    };
  }
}
