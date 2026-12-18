// RQ-OCR-003 / RQ-OCR-006 / RQ-OCR-008 / DEC-OCR-002 / DEC-OCR-004
// Android barcode reading service: in-memory pixels, distinct non-empty values.
// Generated with Claude Code

import 'dart:typed_data';

import '../../domain/services/barcode_reading_service.dart';
import '../../domain/services/text_recognition_service.dart';
import 'barcode_engine.dart';
import 'rgba_bitmap_decoder.dart';

/// ML Kit barcode reading of a photo -- RQ-OCR-003 / DEC-OCR-002.
class MlKitBarcodeReadingService implements BarcodeReadingService {
  MlKitBarcodeReadingService(this._engine);

  static const String _notAnImage = 'The photo is not a decodable image';

  final BarcodeEngine _engine;

  // RQ-OCR-007
  @override
  bool get isAvailable => true;

  // RQ-OCR-003 / RQ-OCR-006 / DEC-OCR-004
  @override
  Future<List<String>> read(Uint8List encodedImage) async {
    try {
      final bitmap = await RgbaBitmapDecoder.decode(encodedImage);
      if (bitmap == null) throw const RecognitionException(_notAnImage);
      final values = await _engine.read(bitmap);
      return {
        for (final v in values)
          if (v != null && v.trim().isNotEmpty) v.trim(),
      }.toList();
    } on RecognitionException {
      rethrow;
    } on Object catch (e) {
      throw RecognitionException('$e');
    }
  }
}
