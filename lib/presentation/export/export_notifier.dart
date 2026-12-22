// RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / RQ-EXP-004 / RQ-EXP-006 / DEC-SCR-008
// Riverpod notifier driving the export flow: generation (PDF / ZIP) and the
// actions on the generated file (share, save as, open).
// Generated with Claude Code (v2.0 changes)

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/providers/export_providers.dart';
import '../../data/providers/repository_providers.dart';
import '../../domain/entities/item.dart';
import '../../domain/services/pdf_report_request.dart';

part 'export_notifier.g.dart';

/// Error codes of the export flow, mapped to localized messages in the
/// presentation layer (RQ-LNG-001 / RQ-EXP-004).
enum ExportErrorCode { noItemsFound, noFile }

/// Internal export failure carrying a localizable [code].
/// RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / RQ-EXP-004 / RQ-EXP-006
class ExportException implements Exception {
  const ExportException(this.code);

  final ExportErrorCode code;

  // RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / RQ-EXP-004 / RQ-EXP-006
  @override
  String toString() => 'ExportException(${code.name})';
}

/// Kind of generated file -- RQ-EXP-001 / RQ-EXP-002.
enum ExportFormat { pdf, zip }

/// State of the export flow -- DEC-SCR-008.
/// RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / RQ-EXP-004 / RQ-EXP-006
sealed class ExportState {
  const ExportState();
}

/// Nothing generated.
/// RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / RQ-EXP-004 / RQ-EXP-006
class ExportIdle extends ExportState {
  const ExportIdle();
}

/// A file is being generated.
/// RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / RQ-EXP-004 / RQ-EXP-006
class ExportGenerating extends ExportState {
  const ExportGenerating();
}

/// A file was generated and is ready for share / save / open.
/// RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / RQ-EXP-004 / RQ-EXP-006
class ExportReady extends ExportState {
  const ExportReady(this.path, this.format);

  final String path;
  final ExportFormat format;

  /// File name shown in the result sheet.
  /// RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / RQ-EXP-004 / RQ-EXP-006
  String get fileName => p.basename(path);
}

/// Generation failed: [code] is set for known failures (localized by the
/// UI), otherwise [details] holds the technical error text.
/// RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003 / RQ-EXP-004 / RQ-EXP-006
class ExportError extends ExportState {
  const ExportError({this.code, this.details = ''});

  final ExportErrorCode? code;
  final String details;
}

/// Controller of the export flow -- RQ-EXP-004 / DEC-SCR-008.
@riverpod
class ExportNotifier extends _$ExportNotifier {
  // RQ-EXP-004
  @override
  ExportState build() => const ExportIdle();

  /// Generates the PDF report of [itemIds] -- RQ-EXP-001.
  Future<void> exportPdf(List<String> itemIds, ReportTexts texts) =>
      _generate(ExportFormat.pdf, itemIds, texts);

  /// Generates a ZIP archive (own PDF plus media) of [itemIds]
  /// -- RQ-EXP-002.
  Future<void> exportZip(List<String> itemIds, ReportTexts texts) =>
      _generate(ExportFormat.zip, itemIds, texts);

  /// Shares the generated file through the OS -- RQ-EXP-003.
  Future<void> share({String subject = ''}) async {
    final ready = _ready;
    await ref
        .read(shareServiceProvider)
        .shareFile(ready.path, subject: subject);
  }

  /// Copies the generated file to a user-chosen place -- RQ-EXP-004.
  /// Returns the saved path, or null when the user cancels.
  Future<String?> saveAs() async {
    final ready = _ready;
    return ref
        .read(saveLocationServiceProvider)
        .saveCopy(ready.path, suggestedName: ready.fileName);
  }

  /// Opens the generated file with the OS default application -- RQ-EXP-006.
  Future<void> open() async =>
      ref.read(documentOpenerProvider).open(_ready.path);

  /// Back to idle (flow finished).
  /// RQ-EXP-004
  void reset() => state = const ExportIdle();

  // RQ-EXP-004
  ExportReady get _ready {
    final current = state;
    if (current is! ExportReady) {
      throw const ExportException(ExportErrorCode.noFile);
    }
    return current;
  }

  // RQ-EXP-004
  Future<void> _generate(
    ExportFormat format,
    List<String> itemIds,
    ReportTexts texts,
  ) async {
    state = const ExportGenerating();
    try {
      final items = await _loadItems(itemIds);
      final tags = await ref.read(tagRepositoryProvider).watchTags().first;
      final settings = await ref.read(settingsRepositoryProvider).load();
      final request = PdfReportRequest(
        items: items,
        tagNames: {for (final t in tags) t.id: t.name},
        settings: settings,
        texts: texts,
      );
      final pdfPath = await ref
          .read(pdfExportServiceProvider)
          .exportToPdf(request);
      if (format == ExportFormat.pdf) {
        state = ExportReady(pdfPath, format);
        return;
      }
      final zipPath = await ref
          .read(zipExportServiceProvider)
          .exportToZip(pdfPath, items);
      await _deleteQuietly(pdfPath);
      state = ExportReady(zipPath, format);
    } on ExportException catch (e) {
      state = ExportError(code: e.code);
    } on Object catch (e) {
      state = ExportError(details: '$e');
    }
  }

  // RQ-EXP-004
  Future<List<Item>> _loadItems(List<String> itemIds) async {
    final repo = ref.read(itemRepositoryProvider);
    final items = <Item>[];
    for (final id in itemIds) {
      final item = await repo.getItemById(id);
      if (item != null) items.add(item);
    }
    if (items.isEmpty) {
      throw const ExportException(ExportErrorCode.noItemsFound);
    }
    return items;
  }

  /// The intermediate PDF of a ZIP export is an unencrypted temp file
  /// (RQ-SEC-004): remove it as soon as it is archived.
  Future<void> _deleteQuietly(String path) async {
    try {
      await File(path).delete();
    } on Object {
      // Left to the temp purge at the next start.
    }
  }
}
