// RQ-EXP-011 / RQ-EXP-014 / RQ-SEC-004 / DEC-EXP-020 / DEC-MED-011 / DEC-OCR-005 / DEC-OCR-012
// Invoice annexes of the PDF report: invoices read through the media store,
// PDF pages rasterised, images downscaled, unreadable files kept as empty
// annexes.
// Generated with Claude Code

import 'dart:convert';
import 'dart:typed_data';

import 'package:pdf/widgets.dart' as pw;

import '../../../domain/entities/item.dart';
import '../../../domain/entities/media_attachment.dart';
import '../../../domain/services/media_store.dart';
import '../../media/photo_processor.dart';
import '../../recognition/pdf_page_rasteriser.dart';

/// One invoice appended to the report -- RQ-EXP-011 / DEC-EXP-020.
class ReportAnnex {
  const ReportAnnex({
    required this.number,
    required this.item,
    required this.document,
    required this.pages,
  });

  /// Annex number, from 1 (printed "A1").
  final int number;
  final Item item;
  final MediaAttachment document;

  /// Rendered pages; empty when the document could not be read (RQ-EXP-014).
  final List<pw.MemoryImage> pages;

  /// False for an invoice that could not be read or rendered -- RQ-EXP-014.
  bool get isReadable => pages.isNotEmpty;
}

/// Builds the invoice annexes of a report -- RQ-EXP-011 / RQ-EXP-014 /
/// DEC-EXP-020.
class ReportAnnexLoader {
  ReportAnnexLoader(
    this._media,
    this._rasteriser, {
    this._processor = const PhotoProcessor(),
  });

  /// Leading bytes of every PDF file.
  static const String pdfSignature = '%PDF';

  /// Longest edge of a rasterised invoice page: the photo bound of
  /// RQ-EXP-008, about 145 dpi on an A4 page.
  static const int pageLongestEdge = PhotoProcessor.reportMaxEdge;

  final MediaStore _media;
  final PdfPageRasteriser _rasteriser;
  final PhotoProcessor _processor;

  /// Annexes of the invoices of [items], numbered in item order then document
  /// order -- RQ-EXP-011. The renderer cache is cleaned once a PDF has been
  /// opened (RQ-SEC-004, DEC-OCR-012).
  Future<List<ReportAnnex>> load(List<Item> items) async {
    final annexes = <ReportAnnex>[];
    var rasterised = false;
    try {
      for (final item in items) {
        for (final document in item.mediaAttachments) {
          if (document.type != MediaType.document ||
              document.documentType != DocumentType.invoice) {
            continue;
          }
          final (pages, opened) = await _render(document);
          rasterised |= opened;
          annexes.add(
            ReportAnnex(
              number: annexes.length + 1,
              item: item,
              document: document,
              pages: pages,
            ),
          );
        }
      }
    } finally {
      if (rasterised) await _rasteriser.cleanUp();
    }
    return annexes;
  }

  /// Pages of [document] and whether the rasteriser was used; no page when
  /// the file cannot be read or rendered -- RQ-EXP-011 / RQ-EXP-014.
  Future<(List<pw.MemoryImage>, bool)> _render(MediaAttachment document) async {
    Uint8List bytes;
    try {
      bytes = await _media.read(document.storageKey);
    } on Object {
      return (const <pw.MemoryImage>[], false);
    }
    if (!_isPdf(bytes)) return (await _image(bytes), false);
    try {
      return (await _pdfPages(bytes), true);
    } on Object {
      return (const <pw.MemoryImage>[], true);
    }
  }

  // RQ-EXP-011 / DEC-EXP-020
  bool _isPdf(Uint8List bytes) =>
      bytes.length >= pdfSignature.length &&
      ascii.decode(bytes.sublist(0, pdfSignature.length), allowInvalid: true) ==
          pdfSignature;

  /// Every page of a PDF invoice -- RQ-EXP-011 / DEC-OCR-005.
  Future<List<pw.MemoryImage>> _pdfPages(Uint8List bytes) async {
    final source = await _rasteriser.open(bytes);
    try {
      return [
        for (var page = 1; page <= source.pageCount; page++)
          pw.MemoryImage(await source.renderPage(page, pageLongestEdge)),
      ];
    } finally {
      await source.close();
    }
  }

  /// An image invoice downscaled like a photo; no page when undecodable
  /// -- RQ-EXP-011 / RQ-EXP-014.
  Future<List<pw.MemoryImage>> _image(Uint8List bytes) async {
    try {
      return [pw.MemoryImage(await _processor.forReport(bytes))];
    } on Object {
      return const [];
    }
  }
}
