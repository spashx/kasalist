// RQ-EXP-011 / RQ-EXP-014 / DEC-EXP-020 / DEC-OCR-005 / DEC-OCR-012
// Test helper: PdfPageRasteriser rendering blank PNG pages and recording calls.
// Generated with Claude Code

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutins/data/recognition/pdf_page_rasteriser.dart';

import 'image_factory.dart';

/// Size of a rendered fake page, in pixels.
const int fakePageWidth = 30;
const int fakePageHeight = 42;

/// Bytes of a fake PDF: the `%PDF` signature followed by [marker].
/// RQ-EXP-011
Uint8List fakePdfBytes([String marker = '-1.7 fake']) =>
    Uint8List.fromList(ascii.encode('%PDF$marker'));

/// Opened fake document of [pageCount] pages -- DEC-OCR-005.
class FakePdfDocument implements PdfDocumentSource {
  FakePdfDocument(this.pageCount, this._owner);

  final FakePdfRasteriser _owner;

  // DEC-OCR-005
  @override
  final int pageCount;

  // RQ-EXP-011 / DEC-OCR-005
  @override
  Future<Uint8List> renderPage(int pageNumber, int longestEdge) async {
    _owner.renderedEdges.add(longestEdge);
    return makePng(fakePageWidth, fakePageHeight);
  }

  // DEC-OCR-005
  @override
  Future<void> close() async => _owner.closed++;
}

/// Rasteriser of fake documents; [failingMarker] in the bytes makes `open`
/// throw, as a damaged PDF would -- RQ-EXP-014 / DEC-OCR-012.
class FakePdfRasteriser implements PdfPageRasteriser {
  FakePdfRasteriser({this.pageCount = 2, this.failingMarker = 'BROKEN'});

  final int pageCount;
  final String failingMarker;
  final List<int> renderedEdges = [];
  int opened = 0;
  int closed = 0;
  int cleanUps = 0;

  // RQ-EXP-011 / RQ-EXP-014 / DEC-OCR-005
  @override
  Future<PdfDocumentSource> open(Uint8List pdf) async {
    opened++;
    if (latin1.decode(pdf, allowInvalid: true).contains(failingMarker)) {
      throw StateError('damaged PDF');
    }
    return FakePdfDocument(pageCount, this);
  }

  // RQ-SEC-004 / DEC-OCR-012
  @override
  Future<void> cleanUp() async => cleanUps++;
}
