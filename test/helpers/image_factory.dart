// RQ-MED-007 / DEC-MED-007
// Test helper: builds small encoded images for media tests.
// Generated with Claude Code

import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// First two bytes of every JPEG file (SOI marker).
const List<int> jpegHeader = [0xFF, 0xD8];

/// Encodes a blank JPEG of the given size.
/// RQ-MED-007
Uint8List makeJpeg(int width, int height) =>
    img.encodeJpg(img.Image(width: width, height: height));

/// Encodes a blank PNG of the given size.
/// RQ-MED-007
Uint8List makePng(int width, int height) =>
    img.encodePng(img.Image(width: width, height: height));

/// Decodes [bytes], failing the test when they are not an image.
/// RQ-MED-007
img.Image decodeOrThrow(Uint8List bytes) {
  final image = img.decodeImage(bytes);
  if (image == null) throw StateError('bytes are not a decodable image');
  return image;
}

/// True when [bytes] start with the JPEG signature.
/// RQ-MED-007
bool isJpegBytes(List<int> bytes) =>
    bytes.length > 1 && bytes[0] == jpegHeader[0] && bytes[1] == jpegHeader[1];
