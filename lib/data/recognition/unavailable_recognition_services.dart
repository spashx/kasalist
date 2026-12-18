// RQ-OCR-007 / DEC-OCR-003
// Recognition services bound on the platforms without on-device recognition.
// Generated with Claude Code

import 'dart:typed_data';

import '../../domain/services/text_recognition_service.dart';

const String _unavailable = 'Recognition is not available on this platform';

/// Text recognition outside Android: reports itself unavailable -- RQ-OCR-007.
class UnavailableTextRecognitionService implements TextRecognitionService {
  const UnavailableTextRecognitionService();

  // RQ-OCR-007
  @override
  bool get isAvailable => false;

  // RQ-OCR-007
  @override
  Future<String> recogniseImage(Uint8List encodedImage) =>
      Future.error(const RecognitionException(_unavailable));

  // RQ-OCR-007
  @override
  Future<String> recognisePdf(Uint8List pdf) =>
      Future.error(const RecognitionException(_unavailable));
}
