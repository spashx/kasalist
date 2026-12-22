// RQ-OCR-001 / RQ-OCR-008 / DEC-OCR-005 / DEC-OCR-012
// PDF page rendering for recognition, and its pdfx implementation.
// Generated with Claude Code

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:pdfx/pdfx.dart';

import 'pdf_renderer_cache_cleaner.dart';

/// Opened PDF document -- DEC-OCR-005.
abstract interface class PdfDocumentSource {
  /// Number of pages -- DEC-OCR-005.
  int get pageCount;

  /// Encoded image of page [pageNumber] (from 1), longest edge
  /// [longestEdge] pixels -- DEC-OCR-005.
  Future<Uint8List> renderPage(int pageNumber, int longestEdge);

  /// Releases the document -- DEC-OCR-005.
  Future<void> close();
}

/// Opens PDF documents for rendering -- DEC-OCR-005 / DEC-OCR-012.
abstract interface class PdfPageRasteriser {
  /// Opens [pdf] -- DEC-OCR-005.
  Future<PdfDocumentSource> open(Uint8List pdf);

  /// Deletes the files the renderer left on disk -- DEC-OCR-012.
  Future<void> cleanUp();
}

/// pdfx-based rasteriser -- DEC-OCR-005 / DEC-OCR-012.
class PdfxPageRasteriser implements PdfPageRasteriser {
  PdfxPageRasteriser({PdfRendererCacheCleaner? cleaner})
    : _cleaner = cleaner ?? PdfRendererCacheCleaner();

  final PdfRendererCacheCleaner _cleaner;

  // RQ-OCR-001 / DEC-OCR-005
  @override
  Future<PdfDocumentSource> open(Uint8List pdf) async =>
      _PdfxDocumentSource(await PdfDocument.openData(pdf));

  // RQ-OCR-008 / DEC-OCR-012
  @override
  Future<void> cleanUp() => _cleaner.clean();
}

/// pdfx document adapter -- DEC-OCR-005.
class _PdfxDocumentSource implements PdfDocumentSource {
  _PdfxDocumentSource(this._document);

  static const String _white = '#FFFFFF';

  final PdfDocument _document;

  // DEC-OCR-005
  @override
  int get pageCount => _document.pagesCount;

  // RQ-OCR-001 / DEC-OCR-005
  @override
  Future<Uint8List> renderPage(int pageNumber, int longestEdge) async {
    final page = await _document.getPage(pageNumber);
    try {
      final scale = longestEdge / math.max(page.width, page.height);
      final image = await page.render(
        width: page.width * scale,
        height: page.height * scale,
        format: PdfPageImageFormat.png,
        backgroundColor: _white,
      );
      if (image == null) {
        throw StateError('Page $pageNumber could not be rendered');
      }
      return image.bytes;
    } finally {
      await page.close();
    }
  }

  // DEC-OCR-005
  @override
  Future<void> close() => _document.close();
}
