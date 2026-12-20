// RQ-EXP-001 / RQ-EXP-007 / RQ-EXP-008 / RQ-EXP-010 / RQ-EXP-011 / RQ-EXP-012 / RQ-EXP-013 / RQ-EXP-014 / RQ-SEC-004 / DEC-NFR-018 / DEC-MED-011 / DEC-EXP-014 / DEC-EXP-015 / DEC-EXP-016 / DEC-EXP-017 / DEC-EXP-020
// Concrete PDF report implementation using the `pdf` package: loads photos
// and invoice annexes, lays the report out in passes until the page numbers
// of the table of contents and annex references are stable, writes the file.
// Generated with Claude Code (v2.0 changes)

import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:pdf/widgets.dart' as pw;

import '../../core/formatting/app_formatters.dart';
import '../../domain/entities/item.dart';
import '../../domain/entities/media_attachment.dart';
import '../../domain/services/media_store.dart';
import '../../domain/services/pdf_export_service.dart';
import '../../domain/services/pdf_report_request.dart';
import '../media/photo_processor.dart';
import '../recognition/pdf_page_rasteriser.dart';
import 'report/report_annexes.dart';
import 'report/report_pages.dart';
import 'report/report_style.dart';

export 'report/report_style.dart' show PdfFontData;

// ---------------------------------------------------------------------------
// Constants
// ---------------------------------------------------------------------------

// RQ-EXP-001 / RQ-EXP-007 / RQ-EXP-008 / RQ-SEC-004
abstract final class _PdfNames {
  _PdfNames._();

  // RQ-NFR-008 / DEC-NFR-029: file name starts with the product name.
  static const String filePrefix = 'kasalist_report_';
  static const String fileExtension = '.pdf';
}

// RQ-EXP-010 / RQ-EXP-012 / DEC-EXP-016
abstract final class _PdfLayout {
  _PdfLayout._();

  /// Layout passes before the page numbers are taken as stable.
  static const int maxPasses = 3;
}

// ---------------------------------------------------------------------------
// Implementation
// ---------------------------------------------------------------------------

/// Generates the insurance report -- RQ-EXP-001 / RQ-EXP-007 / RQ-EXP-010 /
/// DEC-EXP-015.
class PdfExportServiceImpl implements PdfExportService {
  /// [_rasteriser] renders the pages of PDF invoices (DEC-EXP-020);
  /// [_fontLoader] supplies the embedded fonts (DEC-EXP-017), without it the
  /// PDF standard fonts are used (tests). [compress] and [clock] are
  /// injectable for tests.
  PdfExportServiceImpl(
    this._media, {
    required this._rasteriser,
    this._fontLoader,
    this.compress = true,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final MediaStore _media;
  final PdfPageRasteriser _rasteriser;
  final Future<PdfFontData> Function()? _fontLoader;
  final bool compress;
  final DateTime Function() _clock;

  // RQ-EXP-001 / RQ-EXP-007 / RQ-EXP-010 / RQ-EXP-011
  @override
  Future<String> exportToPdf(PdfReportRequest request) async {
    final now = _clock();
    final fmt = AppFormatters(
      request.texts.localeName,
      request.settings.currencyCode,
    );
    final photos = await _loadPhotos(request.items);
    final annexes = await ReportAnnexLoader(
      _media,
      _rasteriser,
    ).load(request.items);
    final loader = _fontLoader;
    final style = ReportStyle(loader == null ? null : await loader());

    var pages = const <String, int>{};
    late pw.Document doc;
    for (var pass = 0; pass < _PdfLayout.maxPasses; pass++) {
      doc = pw.Document(compress: compress, theme: style.theme);
      final found = _layout(
        doc,
        ReportPages(
          ReportContext(
            request: request,
            fmt: fmt,
            now: now,
            photos: photos,
            annexes: annexes,
            style: style,
            pages: pages,
          ),
        ),
        request.items.length,
        annexes,
      );
      final stable = _samePages(found, pages);
      pages = found;
      if (stable) break;
    }
    return _writeFile(await doc.save(), now);
  }

  /// Adds every section to [doc], each starting on a new page, and returns
  /// the first page of each by anchor -- RQ-EXP-010 / DEC-EXP-015 /
  /// DEC-EXP-016.
  Map<String, int> _layout(
    pw.Document doc,
    ReportPages build,
    int itemCount,
    List<ReportAnnex> annexes,
  ) {
    final starts = <String, int>{};
    void add(String? anchor, pw.Page page) {
      final first = doc.document.pdfPageList.pages.length + 1;
      doc.addPage(page);
      if (anchor != null) starts[anchor] = first;
    }

    add(null, build.cover());
    add(ReportAnchors.contents, build.contents());
    add(ReportAnchors.summary, build.summary());
    for (var i = 0; i < itemCount; i++) {
      add(ReportAnchors.item(i), build.item(i));
    }
    add(ReportAnchors.rooms, build.rooms());
    for (final annex in annexes) {
      final pages = build.annex(annex);
      add(ReportAnchors.annex(annex.number), pages.first);
      pages.skip(1).forEach((page) => add(null, page));
    }
    return starts;
  }

  /// True when both passes found the same first pages -- DEC-EXP-016.
  bool _samePages(Map<String, int> a, Map<String, int> b) =>
      a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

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
