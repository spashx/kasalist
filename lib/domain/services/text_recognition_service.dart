// RQ-OCR-001 / RQ-OCR-002 / RQ-OCR-006 / RQ-OCR-007 / DEC-OCR-003
// Domain contract: on-device text recognition of an image or a PDF.
// This file must NEVER import from lib/data/ or lib/presentation/.
// Generated with Claude Code

import 'dart:typed_data';

/// Recognises the text of item documents and photos on the device --
/// RQ-OCR-001 / RQ-OCR-002 / DEC-OCR-003.
abstract interface class TextRecognitionService {
  /// Whether recognition can run on this platform; no recognition action is
  /// offered when false -- RQ-OCR-007.
  bool get isAvailable;

  /// Text of an encoded image (JPEG, PNG...) -- RQ-OCR-002.
  /// Throws [RecognitionException] on failure (RQ-OCR-006).
  Future<String> recogniseImage(Uint8List encodedImage);

  /// Text of the first pages of a PDF document -- RQ-OCR-001 / DEC-OCR-005.
  /// Throws [RecognitionException] on failure (RQ-OCR-006).
  Future<String> recognisePdf(Uint8List pdf);
}

/// Raised when a recognition cannot run or fails -- RQ-OCR-006.
class RecognitionException implements Exception {
  const RecognitionException(this.message);

  final String message;

  // RQ-OCR-006
  @override
  String toString() => 'RecognitionException: $message';
}
