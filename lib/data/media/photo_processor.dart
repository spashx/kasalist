// RQ-MED-007 / RQ-EXP-008 / DEC-MED-007 / DEC-EXP-014 / RQ-MED-012
// Photo normalisation: orientation, downscaling, JPEG re-encoding, thumbnails.
// Runs the CPU-heavy work in a background isolate.
// Generated with Claude Code

import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Result of [PhotoProcessor.normalize].
/// RQ-MED-007 / RQ-EXP-008
class ProcessedPhoto {
  const ProcessedPhoto({
    required this.bytes,
    required this.thumbnail,
    required this.isJpeg,
  });

  /// Normalised photo, or the original bytes when they could not be decoded.
  final Uint8List bytes;

  /// Small JPEG preview, or null when the photo could not be decoded.
  final Uint8List? thumbnail;

  /// True when [bytes] were re-encoded as JPEG.
  final bool isJpeg;
}

/// Photo processing rules -- RQ-MED-007 / RQ-EXP-008 / DEC-MED-007.
class PhotoProcessor {
  const PhotoProcessor();

  /// Longest edge of a stored photo (RQ-MED-007).
  static const int storedMaxEdge = 2560;

  /// JPEG quality of a stored photo (RQ-MED-007).
  static const int storedQuality = 85;

  /// Longest edge of a thumbnail (RQ-MED-012, DEC-MED-007).
  static const int thumbnailMaxEdge = 320;
  static const int thumbnailQuality = 80;

  /// Longest edge of a photo embedded in the PDF report (RQ-EXP-008).
  static const int reportMaxEdge = 1600;
  static const int reportQuality = 80;

  /// Extension used for re-encoded photos.
  static const String jpegExtension = '.jpg';

  /// Orients, downscales and re-encodes [original] for storage, and builds
  /// its thumbnail. Undecodable input is returned unchanged.
  /// RQ-MED-007 / RQ-EXP-008
  Future<ProcessedPhoto> normalize(Uint8List original) =>
      Isolate.run(() => _normalize(original));

  /// Downscales a photo for the PDF report (RQ-EXP-008); returns the input
  /// unchanged when it cannot be decoded.
  Future<Uint8List> forReport(Uint8List photo) =>
      Isolate.run(() => _resize(photo, reportMaxEdge, reportQuality) ?? photo);

  // RQ-MED-007 / RQ-EXP-008
  static ProcessedPhoto _normalize(Uint8List original) {
    final decoded = _decodeOriented(original);
    if (decoded == null) {
      return ProcessedPhoto(bytes: original, thumbnail: null, isJpeg: false);
    }
    final stored = _encode(decoded, storedMaxEdge, storedQuality);
    final thumb = _encode(decoded, thumbnailMaxEdge, thumbnailQuality);
    return ProcessedPhoto(bytes: stored, thumbnail: thumb, isJpeg: true);
  }

  // RQ-MED-007 / RQ-EXP-008
  static Uint8List? _resize(Uint8List bytes, int maxEdge, int quality) {
    final decoded = _decodeOriented(bytes);
    return decoded == null ? null : _encode(decoded, maxEdge, quality);
  }

  // RQ-MED-007 / RQ-EXP-008
  static img.Image? _decodeOriented(Uint8List bytes) {
    try {
      final decoded = img.decodeImage(bytes);
      return decoded == null ? null : img.bakeOrientation(decoded);
    } on Object {
      return null;
    }
  }

  // RQ-MED-007 / RQ-EXP-008
  static Uint8List _encode(img.Image image, int maxEdge, int quality) {
    final longest = math.max(image.width, image.height);
    final resized = longest <= maxEdge
        ? image
        : img.copyResize(
            image,
            width: image.width >= image.height ? maxEdge : null,
            height: image.height > image.width ? maxEdge : null,
            interpolation: img.Interpolation.average,
          );
    return img.encodeJpg(resized, quality: quality);
  }
}
