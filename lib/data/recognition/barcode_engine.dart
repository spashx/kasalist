// RQ-OCR-003 / RQ-OCR-008 / DEC-OCR-002 / DEC-OCR-004
// Barcode engine fed with in-memory pixels, and its ML Kit implementation.
// Generated with Claude Code

import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';

import 'raw_bitmap.dart';

/// Decodes the barcodes of in-memory pixels -- DEC-OCR-004.
abstract interface class BarcodeEngine {
  /// Raw values of the barcodes of [bitmap] -- RQ-OCR-003.
  Future<List<String?>> read(RawBitmap bitmap);

  /// Releases the engine -- DEC-OCR-002.
  Future<void> close();
}

/// ML Kit bundled barcode scanner, all formats -- DEC-OCR-002.
class MlKitBarcodeEngine implements BarcodeEngine {
  // DEC-OCR-002: the default formats are all formats.
  MlKitBarcodeEngine() : _scanner = BarcodeScanner();

  final BarcodeScanner _scanner;

  // RQ-OCR-003 / DEC-OCR-004
  @override
  Future<List<String?>> read(RawBitmap bitmap) async {
    final input = InputImage.fromBitmap(
      bitmap: bitmap.rgba,
      width: bitmap.width,
      height: bitmap.height,
    );
    final barcodes = await _scanner.processImage(input);
    return [for (final b in barcodes) b.rawValue];
  }

  // DEC-OCR-002
  @override
  Future<void> close() => _scanner.close();
}
