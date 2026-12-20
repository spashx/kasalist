// RQ-MED-013 / RQ-MED-007 / DEC-MED-016
// File type of a shared file whose name has no recognised extension, from the
// MIME type reported by the platform or from the first bytes of its content
// (TASK-NFR-015).
// Pure Dart -- no dependency on Flutter, Drift, or Riverpod.
// Generated with Claude Code

/// Extension matching a MIME type or a content signature (magic number) --
/// RQ-MED-013 / RQ-MED-007 / DEC-MED-016.
abstract final class ExternalFileSignature {
  /// Number of leading bytes [extensionForHeader] needs to decide.
  static const int headerLength = 12;

  static const String jpeg = 'jpg';
  static const String png = 'png';
  static const String gif = 'gif';
  static const String webp = 'webp';
  static const String bmp = 'bmp';
  static const String tiff = 'tiff';
  static const String heic = 'heic';
  static const String heif = 'heif';
  static const String pdf = 'pdf';

  /// Extensions of the MIME types of the images and of PDF accepted from a
  /// share; HEIC/HEIF are kept so that the photo pipeline rejects them with
  /// its own message (RQ-MED-007).
  static const Map<String, String> _byMimeType = {
    'image/jpeg': jpeg,
    'image/jpg': jpeg,
    'image/png': png,
    'image/gif': gif,
    'image/webp': webp,
    'image/bmp': bmp,
    'image/x-ms-bmp': bmp,
    'image/tiff': tiff,
    'image/heic': heic,
    'image/heif': heif,
    'application/pdf': pdf,
  };

  static const List<int> _jpegMagic = [0xFF, 0xD8, 0xFF];
  static const List<int> _pngMagic = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A];
  static const List<int> _gifMagic = [0x47, 0x49, 0x46, 0x38]; // GIF8
  static const List<int> _riffMagic = [0x52, 0x49, 0x46, 0x46]; // RIFF
  static const List<int> _webpMagic = [0x57, 0x45, 0x42, 0x50]; // WEBP
  static const List<int> _bmpMagic = [0x42, 0x4D]; // BM
  static const List<int> _tiffLittleMagic = [0x49, 0x49, 0x2A, 0x00];
  static const List<int> _tiffBigMagic = [0x4D, 0x4D, 0x00, 0x2A];
  static const List<int> _pdfMagic = [0x25, 0x50, 0x44, 0x46]; // %PDF
  static const List<int> _ftypMagic = [0x66, 0x74, 0x79, 0x70]; // ftyp

  /// Offset of the WebP marker after the RIFF size, and of the ISO-BMFF
  /// `ftyp` box type and brand (HEIC/HEIF).
  static const int _webpOffset = 8;
  static const int _ftypOffset = 4;
  static const int _brandOffset = 8;
  static const int _brandLength = 4;

  /// ISO-BMFF major brands of HEIC/HEIF still images and sequences.
  static const Set<String> _heifBrands = {
    'heic',
    'heix',
    'hevc',
    'hevx',
    'heim',
    'heis',
    'hevm',
    'hevs',
    'mif1',
    'msf1',
  };

  /// Extension of [mimeType] (case-insensitive), or null when it is missing,
  /// generic or unsupported -- RQ-MED-013 / DEC-MED-016.
  static String? extensionForMimeType(String? mimeType) =>
      mimeType == null ? null : _byMimeType[mimeType.trim().toLowerCase()];

  /// Extension identified by the magic number at the start of [header] (its
  /// first [headerLength] bytes), or null when unknown -- RQ-MED-013 /
  /// RQ-MED-007 / DEC-MED-016.
  static String? extensionForHeader(List<int> header) {
    if (_startsWith(header, _jpegMagic)) return jpeg;
    if (_startsWith(header, _pngMagic)) return png;
    if (_startsWith(header, _gifMagic)) return gif;
    if (_startsWith(header, _riffMagic) &&
        _startsWith(header, _webpMagic, _webpOffset)) {
      return webp;
    }
    if (_startsWith(header, _tiffLittleMagic) ||
        _startsWith(header, _tiffBigMagic)) {
      return tiff;
    }
    if (_startsWith(header, _pdfMagic)) return pdf;
    if (_startsWith(header, _ftypMagic, _ftypOffset) &&
        header.length >= _brandOffset + _brandLength &&
        _heifBrands.contains(
          String.fromCharCodes(
            header.sublist(_brandOffset, _brandOffset + _brandLength),
          ),
        )) {
      return heic;
    }
    // Checked last: "BM" is the shortest, least specific signature.
    if (_startsWith(header, _bmpMagic)) return bmp;
    return null;
  }

  /// Whether [bytes] holds [magic] at [offset] -- RQ-MED-013.
  static bool _startsWith(List<int> bytes, List<int> magic, [int offset = 0]) {
    if (bytes.length < offset + magic.length) return false;
    for (var i = 0; i < magic.length; i++) {
      if (bytes[offset + i] != magic[i]) return false;
    }
    return true;
  }
}
