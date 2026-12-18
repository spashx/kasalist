// RQ-OCR-001 / RQ-OCR-002 / RQ-OCR-006 / RQ-OCR-008 / DEC-OCR-001 / DEC-OCR-004 / DEC-OCR-005 / DEC-OCR-012
// Android text recognition service: in-memory pixels, first PDF pages, cache cleanup.
// Generated with Claude Code

import 'dart:math' as math;
import 'dart:typed_data';

import '../../domain/services/text_recognition_service.dart';
import 'pdf_page_rasteriser.dart';
import 'raw_bitmap.dart';
import 'rgba_bitmap_decoder.dart';
import 'text_recognition_engine.dart';

/// ML Kit text recognition of images and PDFs -- RQ-OCR-001 / RQ-OCR-002.
class MlKitTextRecognitionService implements TextRecognitionService {
  MlKitTextRecognitionService({
    required this._engine,
    required this._rasteriser,
  });

  /// Pages of a PDF given to the recognizer -- DEC-OCR-005.
  static const int pdfPageLimit = 3;

  /// Longest edge of a rendered PDF page, in pixels -- DEC-OCR-005.
  static const int pdfPageLongestEdge = 2000;

  static const String _pageSeparator = '\n';
  static const String _notAnImage = 'The document is not a decodable image';

  final TextRecognitionEngine _engine;
  final PdfPageRasteriser _rasteriser;

  // RQ-OCR-007
  @override
  bool get isAvailable => true;

  // RQ-OCR-002 / RQ-OCR-006 / DEC-OCR-004
  @override
  Future<String> recogniseImage(Uint8List encodedImage) async {
    try {
      return await _engine.recognise(await _decode(encodedImage));
    } on RecognitionException {
      rethrow;
    } on Object catch (e) {
      throw RecognitionException('$e');
    }
  }

  // RQ-OCR-001 / RQ-OCR-006 / RQ-OCR-008 / DEC-OCR-005 / DEC-OCR-012
  @override
  Future<String> recognisePdf(Uint8List pdf) async {
    try {
      final document = await _rasteriser.open(pdf);
      try {
        final pages = <String>[];
        final last = math.min(document.pageCount, pdfPageLimit);
        for (var page = 1; page <= last; page++) {
          final image = await document.renderPage(page, pdfPageLongestEdge);
          pages.add(await _engine.recognise(await _decode(image)));
        }
        return pages.join(_pageSeparator);
      } finally {
        await document.close();
      }
    } on RecognitionException {
      rethrow;
    } on Object catch (e) {
      throw RecognitionException('$e');
    } finally {
      await _rasteriser.cleanUp();
    }
  }

  // RQ-OCR-002 / DEC-OCR-004
  Future<RawBitmap> _decode(Uint8List encoded) async =>
      await RgbaBitmapDecoder.decode(encoded) ??
      (throw const RecognitionException(_notAnImage));
}
