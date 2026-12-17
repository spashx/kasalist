// RQ-EXP-001 / RQ-EXP-007 / RQ-EXP-008 / RQ-SEC-004 / DEC-NFR-018 / DEC-MED-011 / DEC-EXP-012 / DEC-EXP-013 / DEC-EXP-014
// Concrete PDF report implementation using the `pdf` package: cover page,
// summary table with totals, one section per item, page footer.
// Generated with Claude Code (v2.0 changes)

import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/formatting/app_formatters.dart';
import '../../domain/entities/item.dart';
import '../../domain/entities/media_attachment.dart';
import '../../domain/services/media_store.dart';
import '../../domain/services/pdf_export_service.dart';
import '../../domain/services/pdf_report_request.dart';
import '../../domain/value_objects/money.dart';
import '../media/photo_processor.dart';

// ---------------------------------------------------------------------------
// Constants
// ---------------------------------------------------------------------------

// RQ-EXP-001 / RQ-EXP-007 / RQ-EXP-008 / RQ-SEC-004
abstract final class _PdfNames {
  _PdfNames._();

  static const String filePrefix = 'flutins_report_';
  static const String fileExtension = '.pdf';
}

// RQ-EXP-001 / RQ-EXP-007 / RQ-EXP-008 / RQ-SEC-004
abstract final class _PdfLayout {
  _PdfLayout._();

  static const double coverTitleFontSize = 26.0;
  static const double coverLineFontSize = 13.0;
  static const double sectionTitleFontSize = 18.0;
  static const double labelFontSize = 10.0;
  static const double valueFontSize = 11.0;
  static const double tableFontSize = 9.0;
  static const double footerFontSize = 8.0;
  static const double mainPhotoMaxHeight = 220.0;
  static const double gridCellWidth = 165.0;
  static const double gridCellHeight = 125.0;
  static const int gridColumns = 3;
  static const double labelColumnWidth = 130.0;
  static const double sectionSpacing = 12.0;
  static const double fieldSpacing = 4.0;
  static const double pageMargin = 36.0;
  static const double gridGap = 8.0;
  static const PdfColor tableHeaderColor = PdfColors.grey300;
}

/// Roboto font files embedded in the report -- DEC-EXP-013.
/// RQ-EXP-001 / RQ-EXP-007 / RQ-EXP-008 / RQ-SEC-004
class PdfFontData {
  const PdfFontData({required this.regular, required this.bold});

  final ByteData regular;
  final ByteData bold;
}

// ---------------------------------------------------------------------------
// Implementation
// ---------------------------------------------------------------------------

/// Generates the insurance report -- RQ-EXP-001 / RQ-EXP-007 / DEC-EXP-012.
class PdfExportServiceImpl implements PdfExportService {
  /// [_fontLoader] supplies the embedded Roboto fonts (DEC-EXP-013); without it the
  /// PDF standard fonts are used (tests). [compress] and [clock] are
  /// injectable for tests.
  PdfExportServiceImpl(
    this._media, {
    Future<PdfFontData> Function()? fontLoader,
    this.compress = true,
    DateTime Function()? clock,
  }) : _fontLoader = fontLoader,
       _clock = clock ?? DateTime.now;

  final MediaStore _media;
  final Future<PdfFontData> Function()? _fontLoader;
  final bool compress;
  final DateTime Function() _clock;

  // RQ-EXP-001 / RQ-EXP-007
  @override
  Future<String> exportToPdf(PdfReportRequest request) async {
    final now = _clock();
    final fmt = AppFormatters(
      request.texts.localeName,
      request.settings.currencyCode,
    );
    final photos = await _loadPhotos(request.items);

    final loader = _fontLoader;
    final fonts = loader == null ? null : await loader();
    final theme = fonts == null
        ? pw.ThemeData()
        : pw.ThemeData.withFont(
            base: pw.Font.ttf(fonts.regular),
            bold: pw.Font.ttf(fonts.bold),
          );

    final doc = pw.Document(compress: compress, theme: theme);
    final ctx = _ReportContext(request, fmt, now, photos);
    doc.addPage(_coverPage(ctx));
    doc.addPage(_summaryPage(ctx));
    for (final item in request.items) {
      doc.addPage(_itemPage(ctx, item));
    }
    return _writeFile(await doc.save(), now);
  }

  /// Reads and downscales every photo (RQ-EXP-008); unreadable photos are
  /// skipped in the report.
  Future<Map<String, pw.MemoryImage>> _loadPhotos(List<Item> items) async {
    const processor = PhotoProcessor();
    final images = <String, pw.MemoryImage>{};
    for (final item in items) {
      for (final a in item.mediaAttachments) {
        if (a.type != MediaType.photo || images.containsKey(a.storageKey)) {
          continue;
        }
        try {
          final bytes = await processor.forReport(
            await _media.read(a.storageKey),
          );
          images[a.storageKey] = pw.MemoryImage(bytes);
        } on Object {
          // Missing or undecodable photo: skipped in the report.
        }
      }
    }
    return images;
  }

  // -----------------------------------------------------------------------
  // Pages
  // -----------------------------------------------------------------------

  // RQ-EXP-001 / RQ-EXP-007
  pw.MultiPage _page(
    _ReportContext c,
    List<pw.Widget> Function(pw.Context) build,
  ) => pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(_PdfLayout.pageMargin),
    footer: (context) => _footer(c, context),
    build: build,
  );

  // RQ-EXP-001 / RQ-EXP-007
  pw.Widget _footer(_ReportContext c, pw.Context context) => pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: [
      pw.Text(
        c.texts.page(context.pageNumber, context.pagesCount),
        style: const pw.TextStyle(fontSize: _PdfLayout.footerFontSize),
      ),
      pw.Text(
        c.generated,
        style: const pw.TextStyle(fontSize: _PdfLayout.footerFontSize),
      ),
    ],
  );

  // RQ-EXP-001 / RQ-EXP-007
  pw.MultiPage _coverPage(_ReportContext c) {
    final s = c.request.settings;
    final owner = <(String, String?)>[
      (c.texts.owner, s.ownerName),
      (c.texts.address, s.ownerAddress),
      (c.texts.insurer, s.insurerName),
      (c.texts.policyNumber, s.policyNumber),
    ];
    final total = c.request.items.fold<Money>(
      Money.zero,
      (a, i) => a + i.value,
    );
    pw.Widget line(String text) => pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: _PdfLayout.fieldSpacing),
      child: pw.Text(
        text,
        style: const pw.TextStyle(fontSize: _PdfLayout.coverLineFontSize),
      ),
    );
    return _page(
      c,
      (_) => [
        pw.Text(
          c.texts.title,
          style: pw.TextStyle(
            fontSize: _PdfLayout.coverTitleFontSize,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: _PdfLayout.sectionSpacing),
        line(c.texts.generatedOn(c.generated)),
        pw.SizedBox(height: _PdfLayout.sectionSpacing),
        for (final (label, value) in owner)
          if (value != null && value.trim().isNotEmpty)
            line('$label: ${value.trim()}'),
        pw.SizedBox(height: _PdfLayout.sectionSpacing),
        line('${c.texts.itemCount}: ${c.request.items.length}'),
        line('${c.texts.totalValue}: ${c.fmt.money(total)}'),
      ],
    );
  }

  // RQ-EXP-001 / RQ-EXP-007
  pw.MultiPage _summaryPage(_ReportContext c) {
    final t = c.texts;
    final items = c.request.items;
    final purchase = items.fold<Money>(
      Money.zero,
      (a, i) => a + (i.purchasePrice ?? Money.zero),
    );
    final replacement = items.fold<Money>(
      Money.zero,
      (a, i) => a + (i.replacementValue ?? Money.zero),
    );
    String moneyOrEmpty(Money? m) => m == null ? '' : c.fmt.money(m);
    final data = <List<String>>[
      for (final i in items)
        [
          i.name,
          i.category,
          i.room ?? '',
          c.fmt.date(i.acquisitionDate),
          moneyOrEmpty(i.purchasePrice),
          moneyOrEmpty(i.replacementValue),
        ],
      [t.total, '', '', '', c.fmt.money(purchase), c.fmt.money(replacement)],
    ];
    final totalRow = data.length - 1;
    return _page(
      c,
      (_) => [
        pw.Text(
          t.summary,
          style: pw.TextStyle(
            fontSize: _PdfLayout.sectionTitleFontSize,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: _PdfLayout.sectionSpacing),
        pw.TableHelper.fromTextArray(
          headers: [
            t.fieldName,
            t.fieldCategory,
            t.fieldRoom,
            t.fieldAcquisitionDate,
            t.fieldPurchasePrice,
            t.fieldReplacementValue,
          ],
          data: data,
          headerStyle: pw.TextStyle(
            fontSize: _PdfLayout.tableFontSize,
            fontWeight: pw.FontWeight.bold,
          ),
          cellStyle: const pw.TextStyle(fontSize: _PdfLayout.tableFontSize),
          headerDecoration: const pw.BoxDecoration(
            color: _PdfLayout.tableHeaderColor,
          ),
          cellDecoration: (index, _, row) => row == totalRow + 1
              ? const pw.BoxDecoration(color: _PdfLayout.tableHeaderColor)
              : const pw.BoxDecoration(),
          cellAlignments: {
            4: pw.Alignment.centerRight,
            5: pw.Alignment.centerRight,
          },
        ),
      ],
    );
  }

  // RQ-EXP-001 / RQ-EXP-007
  pw.MultiPage _itemPage(_ReportContext c, Item item) {
    final t = c.texts;
    final rows = <(String, String?)>[
      (t.fieldCategory, item.category),
      (t.fieldAcquisitionDate, c.fmt.date(item.acquisitionDate)),
      (t.fieldSerialNumber, item.serialNumber),
      (t.fieldBrand, item.brand),
      (t.fieldModel, item.model),
      (
        t.fieldPurchasePrice,
        item.purchasePrice == null ? null : c.fmt.money(item.purchasePrice!),
      ),
      (
        t.fieldReplacementValue,
        item.replacementValue == null
            ? null
            : c.fmt.money(item.replacementValue!),
      ),
      (t.fieldPurchasePlace, item.purchasePlace),
      (t.fieldRoom, item.room),
      (
        t.fieldCondition,
        item.condition == null ? null : t.conditionLabels[item.condition],
      ),
      (
        t.fieldWarrantyEnd,
        item.warrantyEndDate == null ? null : c.fmt.date(item.warrantyEndDate!),
      ),
      (
        t.fieldTags,
        item.tagIds.isEmpty
            ? null
            : item.tagIds.map((id) => c.request.tagNames[id] ?? id).join(', '),
      ),
      (t.fieldNotes, item.notes),
    ];
    final mainImage = item.mainPhoto == null
        ? null
        : c.photos[item.mainPhoto!.storageKey];
    final extra = [
      for (final a in item.mediaAttachments)
        if (a.type == MediaType.photo &&
            !a.isMainPhoto &&
            c.photos[a.storageKey] != null)
          c.photos[a.storageKey]!,
    ];
    final docs = item.mediaAttachments
        .where((a) => a.type == MediaType.document)
        .toList();

    return _page(
      c,
      (_) => [
        pw.Header(
          level: 0,
          text: item.name,
          textStyle: pw.TextStyle(
            fontSize: _PdfLayout.sectionTitleFontSize,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        for (final (label, value) in rows)
          if (value != null && value.trim().isNotEmpty)
            _propertyRow(label, value.trim()),
        if (item.customProperties.isNotEmpty) ...[
          pw.SizedBox(height: _PdfLayout.sectionSpacing),
          _subtitle(t.customProperties),
          for (final e in item.customProperties.entries)
            _propertyRow(e.key, e.value),
        ],
        if (mainImage != null) ...[
          pw.SizedBox(height: _PdfLayout.sectionSpacing),
          pw.Image(mainImage, height: _PdfLayout.mainPhotoMaxHeight),
        ],
        if (extra.isNotEmpty) ...[
          pw.SizedBox(height: _PdfLayout.sectionSpacing),
          _subtitle(t.photos),
          ..._photoGrid(extra),
        ],
        if (docs.isNotEmpty) ...[
          pw.SizedBox(height: _PdfLayout.sectionSpacing),
          _subtitle(t.documents),
          for (final d in docs)
            pw.Bullet(
              text: d.documentType == null
                  ? d.fileName
                  : '${d.fileName} (${t.documentTypeLabels[d.documentType]})',
              style: const pw.TextStyle(fontSize: _PdfLayout.valueFontSize),
            ),
        ],
      ],
    );
  }

  // -----------------------------------------------------------------------
  // Helpers
  // -----------------------------------------------------------------------

  // RQ-EXP-001 / RQ-EXP-007
  pw.Widget _subtitle(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: _PdfLayout.fieldSpacing),
    child: pw.Text(
      text,
      style: pw.TextStyle(
        fontSize: _PdfLayout.valueFontSize,
        fontWeight: pw.FontWeight.bold,
      ),
    ),
  );

  // RQ-EXP-001 / RQ-EXP-007
  pw.Widget _propertyRow(String label, String value) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: _PdfLayout.fieldSpacing),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: _PdfLayout.labelColumnWidth,
          child: pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: _PdfLayout.labelFontSize,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
        pw.Expanded(
          child: pw.Text(
            value,
            style: const pw.TextStyle(fontSize: _PdfLayout.valueFontSize),
          ),
        ),
      ],
    ),
  );

  // RQ-EXP-001 / RQ-EXP-007
  List<pw.Widget> _photoGrid(List<pw.MemoryImage> images) => [
    for (var i = 0; i < images.length; i += _PdfLayout.gridColumns)
      pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: _PdfLayout.gridGap),
        child: pw.Row(
          children: [
            for (final image in images.skip(i).take(_PdfLayout.gridColumns))
              pw.Padding(
                padding: const pw.EdgeInsets.only(right: _PdfLayout.gridGap),
                child: pw.SizedBox(
                  width: _PdfLayout.gridCellWidth,
                  height: _PdfLayout.gridCellHeight,
                  child: pw.Image(image),
                ),
              ),
          ],
        ),
      ),
  ];

  // RQ-EXP-001 / RQ-EXP-007
  Future<String> _writeFile(Uint8List bytes, DateTime now) async {
    final dir = Directory(await _media.tempDirectoryPath());
    await dir.create(recursive: true);
    String two(int n) => n.toString().padLeft(2, '0');
    final stamp =
        '${now.year}-${two(now.month)}-${two(now.day)}'
        '_${two(now.hour)}${two(now.minute)}${two(now.second)}';
    final path = p.join(
      dir.path,
      '${_PdfNames.filePrefix}$stamp${_PdfNames.fileExtension}',
    );
    await File(path).writeAsBytes(bytes);
    return path;
  }
}

/// Values shared by the page builders of one report.
/// RQ-EXP-001 / RQ-EXP-007 / RQ-EXP-008 / RQ-SEC-004
class _ReportContext {
  _ReportContext(this.request, this.fmt, DateTime now, this.photos)
    : generated = fmt.date(now);

  final PdfReportRequest request;
  final AppFormatters fmt;
  final Map<String, pw.MemoryImage> photos;

  /// Formatted generation date.
  final String generated;

  // RQ-EXP-001 / RQ-EXP-007 / RQ-EXP-008 / RQ-SEC-004
  ReportTexts get texts => request.texts;
}
