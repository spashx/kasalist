// RQ-OCR-001 / RQ-OCR-002 / RQ-OCR-008 / DEC-OCR-001 / DEC-OCR-004
// Text recognition engine fed with in-memory pixels, and its ML Kit implementation.
// Generated with Claude Code

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'raw_bitmap.dart';

/// Recognises the text of in-memory pixels -- DEC-OCR-004.
abstract interface class TextRecognitionEngine {
  /// Text of [bitmap] -- RQ-OCR-001 / RQ-OCR-002.
  Future<String> recognise(RawBitmap bitmap);

  /// Releases the engine -- DEC-OCR-001.
  Future<void> close();
}

/// ML Kit bundled Latin text recognizer -- DEC-OCR-001.
class MlKitTextRecognitionEngine implements TextRecognitionEngine {
  // DEC-OCR-001: the default script is Latin, the bundled model.
  MlKitTextRecognitionEngine() : _recognizer = TextRecognizer();

  final TextRecognizer _recognizer;

  // RQ-OCR-001 / RQ-OCR-002 / DEC-OCR-004
  @override
  Future<String> recognise(RawBitmap bitmap) async {
    final input = InputImage.fromBitmap(
      bitmap: bitmap.rgba,
      width: bitmap.width,
      height: bitmap.height,
    );
    final result = await _recognizer.processImage(input);
    return result.text;
  }

  // DEC-OCR-001
  @override
  Future<void> close() => _recognizer.close();
}
