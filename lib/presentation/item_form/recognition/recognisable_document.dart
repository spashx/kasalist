// RQ-OCR-001 / DEC-OCR-005
// Kind of attached document a recognition can run on, from its file name.
// Generated with Claude Code

import 'package:path/path.dart' as p;

/// Document kinds the recognition accepts -- RQ-OCR-001.
enum RecognisableKind { image, pdf }

/// Classifies an attached document by its extension -- RQ-OCR-001.
abstract final class RecognisableDocument {
  RecognisableDocument._();

  /// Image extensions decodable by the `image` package -- RQ-OCR-001.
  static const Set<String> imageExtensions = {
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
    '.bmp',
    '.gif',
  };

  /// PDF extension -- DEC-OCR-005.
  static const String pdfExtension = '.pdf';

  /// Kind of [fileName], or null when it can't be recognised -- RQ-OCR-001.
  static RecognisableKind? kindOf(String fileName) {
    final ext = p.extension(fileName).toLowerCase();
    if (ext == pdfExtension) return RecognisableKind.pdf;
    if (imageExtensions.contains(ext)) return RecognisableKind.image;
    return null;
  }
}
