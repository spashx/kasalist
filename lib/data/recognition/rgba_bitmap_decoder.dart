// RQ-OCR-002 / RQ-OCR-008 / DEC-OCR-004
// Decodes an encoded image into in-memory RGBA pixels, off the UI isolate.
// Generated with Claude Code

import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'raw_bitmap.dart';

/// Encoded image to [RawBitmap], orientation applied -- DEC-OCR-004.
abstract final class RgbaBitmapDecoder {
  RgbaBitmapDecoder._();

  static const int _opaque = 255;

  /// Pixels of [encoded], or null when it is not a decodable image --
  /// RQ-OCR-002.
  static Future<RawBitmap?> decode(Uint8List encoded) =>
      Isolate.run(() => _decode(encoded));

  // RQ-OCR-002 / DEC-OCR-004
  static RawBitmap? _decode(Uint8List encoded) {
    try {
      final decoded = img.decodeImage(encoded);
      if (decoded == null) return null;
      final oriented = img
          .bakeOrientation(decoded)
          .convert(format: img.Format.uint8);
      return RawBitmap(
        oriented.getBytes(order: img.ChannelOrder.rgba, alpha: _opaque),
        oriented.width,
        oriented.height,
      );
    } on Object {
      return null;
    }
  }
}
