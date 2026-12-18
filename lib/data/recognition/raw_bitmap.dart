// RQ-OCR-008 / DEC-OCR-004
// Decoded image pixels kept in memory for the recognition engines.
// Generated with Claude Code

import 'dart:typed_data';

/// RGBA pixels (4 bytes per pixel, row by row) -- DEC-OCR-004.
class RawBitmap {
  const RawBitmap(this.rgba, this.width, this.height);

  final Uint8List rgba;
  final int width;
  final int height;
}
