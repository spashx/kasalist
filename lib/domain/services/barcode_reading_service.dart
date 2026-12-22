// RQ-OCR-003 / RQ-OCR-006 / RQ-OCR-007 / DEC-OCR-003
// Domain contract: on-device barcode reading of a photo.
// This file must NEVER import from lib/data/ or lib/presentation/.
// Generated with Claude Code

import 'dart:typed_data';

/// Decodes the barcodes of a photo on the device -- RQ-OCR-003 / DEC-OCR-003.
abstract interface class BarcodeReadingService {
  /// Whether barcode reading can run on this platform -- RQ-OCR-007.
  bool get isAvailable;

  /// Non-empty distinct decoded values of an encoded image, in scanner order
  /// -- RQ-OCR-003. Throws `RecognitionException` on failure (RQ-OCR-006).
  Future<List<String>> read(Uint8List encodedImage);
}
