// RQ-OCR-001 / RQ-OCR-002 / RQ-OCR-008 / DEC-OCR-004 / DEC-OCR-005 / DEC-OCR-012
// Unit tests for the ML Kit text recognition service, with fake engine and PDF rasteriser.
// Generated with Claude Code

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:flutins/data/recognition/ml_kit_text_recognition_service.dart';
import 'package:flutins/data/recognition/pdf_page_rasteriser.dart';
import 'package:flutins/data/recognition/raw_bitmap.dart';
import 'package:flutins/data/recognition/text_recognition_engine.dart';
import 'package:flutins/domain/services/text_recognition_service.dart';

const int _pdfPages = 5;
const int _expectedPages = 3;
const int _expectedEdge = 2000;
const int _imageWidth = 4;
const int _imageHeight = 2;
const int _rgbaChannels = 4;
const int _full = 255;
const String _pageText = 'page';
const String _lineBreak = '\n';

Uint8List _png() {
  final image = img.Image(width: _imageWidth, height: _imageHeight);
  img.fill(image, color: img.ColorRgb8(0, 0, _full));
  image.setPixelRgb(0, 0, _full, 0, 0);
  return img.encodePng(image);
}

/// Engine recording the bitmaps it receives -- RQ-OCR-001.
class _FakeEngine implements TextRecognitionEngine {
  final List<RawBitmap> received = [];

  @override
  Future<String> recognise(RawBitmap bitmap) async {
    received.add(bitmap);
    return '$_pageText${received.length}';
  }

  @override
  Future<void> close() async {}
}

/// PDF document of [_pdfPages] pages recording the rendered pages -- DEC-OCR-005.
class _FakeDocument implements PdfDocumentSource {
  final List<int> rendered = [];
  final List<int> edges = [];
  bool closed = false;

  @override
  int get pageCount => _pdfPages;

  @override
  Future<Uint8List> renderPage(int pageNumber, int longestEdge) async {
    rendered.add(pageNumber);
    edges.add(longestEdge);
    return _png();
  }

  @override
  Future<void> close() async => closed = true;
}

/// Rasteriser returning [_FakeDocument] and recording the cleanup -- DEC-OCR-012.
class _FakeRasteriser implements PdfPageRasteriser {
  final _FakeDocument document = _FakeDocument();
  int cleanUps = 0;
  bool failOnOpen = false;

  @override
  Future<PdfDocumentSource> open(Uint8List pdf) async {
    if (failOnOpen) throw StateError('broken pdf');
    return document;
  }

  @override
  Future<void> cleanUp() async => cleanUps++;
}

// RQ-OCR-001 / RQ-OCR-002 / RQ-OCR-008
void main() {
  late _FakeEngine engine;
  late _FakeRasteriser rasteriser;
  late MlKitTextRecognitionService service;

  setUp(() {
    engine = _FakeEngine();
    rasteriser = _FakeRasteriser();
    service = MlKitTextRecognitionService(
      engine: engine,
      rasteriser: rasteriser,
    );
  });

  group('PDF recognition -- RQ-OCR-001 / DEC-OCR-005 / DEC-OCR-012', () {
    test('Given a PDF of 5 pages, When it is recognised, '
        'Then exactly 3 page images are passed to the recognizer', () async {
      final text = await service.recognisePdf(Uint8List(1));
      expect(rasteriser.document.rendered, [1, 2, 3]);
      expect(rasteriser.document.edges, everyElement(_expectedEdge));
      expect(engine.received, hasLength(_expectedPages));
      expect(
        text,
        ['${_pageText}1', '${_pageText}2', '${_pageText}3'].join(_lineBreak),
      );
    });

    test('Given a PDF recognition, When it ends, '
        'Then the document is closed and the renderer cache cleaned', () async {
      await service.recognisePdf(Uint8List(1));
      expect(rasteriser.document.closed, isTrue);
      expect(rasteriser.cleanUps, 1);
    });

    test(
      'Given a PDF that cannot be opened, When it is recognised, '
      'Then a RecognitionException is thrown and the cache is cleaned',
      () async {
        rasteriser.failOnOpen = true;
        await expectLater(
          service.recognisePdf(Uint8List(1)),
          throwsA(isA<RecognitionException>()),
        );
        expect(rasteriser.cleanUps, 1);
      },
    );
  });

  group('Image recognition -- RQ-OCR-002 / DEC-OCR-004', () {
    test('Given an encoded image, When it is recognised, Then the recognizer '
        'receives in-memory RGBA pixels of the image size', () async {
      await service.recogniseImage(_png());
      final bitmap = engine.received.single;
      expect(bitmap.width, _imageWidth);
      expect(bitmap.height, _imageHeight);
      expect(bitmap.rgba.length, _imageWidth * _imageHeight * _rgbaChannels);
      expect(bitmap.rgba.sublist(0, _rgbaChannels), [_full, 0, 0, _full]);
      expect(rasteriser.cleanUps, 0);
    });

    test('Given bytes that are not an image, When they are recognised, '
        'Then a RecognitionException is thrown', () async {
      await expectLater(
        service.recogniseImage(Uint8List.fromList([1, 2, 3])),
        throwsA(isA<RecognitionException>()),
      );
    });

    test('Given the ML Kit service, Then it reports itself available', () {
      expect(service.isAvailable, isTrue);
    });
  });
}
