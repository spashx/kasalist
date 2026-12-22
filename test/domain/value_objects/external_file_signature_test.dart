// RQ-MED-013 / RQ-MED-007 / DEC-MED-016
// Unit tests of the content-based type detection of shared files without a
// recognised extension (TASK-NFR-015).
// Generated with Claude Code

import 'package:flutins/domain/value_objects/external_file_signature.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pads [prefix] to a full header with zero bytes.
List<int> _header(List<int> prefix) => [
  ...prefix,
  ...List<int>.filled(ExternalFileSignature.headerLength - prefix.length, 0),
];

// RQ-MED-013 / RQ-MED-007 / DEC-MED-016
void main() {
  group('RQ-MED-013 -- extension from the reported MIME type', () {
    test('Given the MIME types of the supported images and of PDF, When '
        'mapped, Then each gets its file extension', () {
      expect(ExternalFileSignature.extensionForMimeType('image/jpeg'), 'jpg');
      expect(ExternalFileSignature.extensionForMimeType('IMAGE/PNG'), 'png');
      expect(ExternalFileSignature.extensionForMimeType('image/gif'), 'gif');
      expect(ExternalFileSignature.extensionForMimeType('image/webp'), 'webp');
      expect(ExternalFileSignature.extensionForMimeType('image/bmp'), 'bmp');
      expect(ExternalFileSignature.extensionForMimeType('image/tiff'), 'tiff');
      expect(ExternalFileSignature.extensionForMimeType('image/heic'), 'heic');
      expect(ExternalFileSignature.extensionForMimeType('image/heif'), 'heif');
      expect(
        ExternalFileSignature.extensionForMimeType('application/pdf'),
        'pdf',
      );
    });

    test('Given a missing, generic or unsupported MIME type, When mapped, Then '
        'no extension is given', () {
      expect(ExternalFileSignature.extensionForMimeType(null), isNull);
      expect(
        ExternalFileSignature.extensionForMimeType('application/octet-stream'),
        isNull,
      );
      expect(ExternalFileSignature.extensionForMimeType('video/mp4'), isNull);
    });
  });

  group('RQ-MED-013 / RQ-MED-007 -- extension from the first bytes', () {
    test('Given the magic numbers of JPEG, PNG, GIF, WebP, BMP, TIFF and PDF, '
        'When sniffed, Then each gets its file extension', () {
      expect(
        ExternalFileSignature.extensionForHeader(_header([0xFF, 0xD8, 0xFF])),
        'jpg',
      );
      expect(
        ExternalFileSignature.extensionForHeader(
          _header([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]),
        ),
        'png',
      );
      expect(
        ExternalFileSignature.extensionForHeader(_header('GIF89a'.codeUnits)),
        'gif',
      );
      expect(
        ExternalFileSignature.extensionForHeader([
          ...'RIFF'.codeUnits,
          0x10,
          0,
          0,
          0,
          ...'WEBP'.codeUnits,
        ]),
        'webp',
      );
      expect(
        ExternalFileSignature.extensionForHeader(_header('BM'.codeUnits)),
        'bmp',
      );
      expect(
        ExternalFileSignature.extensionForHeader(
          _header([0x49, 0x49, 0x2A, 0x00]),
        ),
        'tiff',
      );
      expect(
        ExternalFileSignature.extensionForHeader(
          _header([0x4D, 0x4D, 0x00, 0x2A]),
        ),
        'tiff',
      );
      expect(
        ExternalFileSignature.extensionForHeader(_header('%PDF-1.7'.codeUnits)),
        'pdf',
      );
    });

    test('Given an HEIC header (ftyp box, brand "heic"), When sniffed, Then it '
        'is recognised as HEIC (rejected later by RQ-MED-007)', () {
      expect(
        ExternalFileSignature.extensionForHeader([
          0,
          0,
          0,
          0x18,
          ...'ftyp'.codeUnits,
          ...'heic'.codeUnits,
        ]),
        'heic',
      );
    });

    test('Given unknown content or a header shorter than a signature, When '
        'sniffed, Then no extension is given', () {
      expect(
        ExternalFileSignature.extensionForHeader('hello world!'.codeUnits),
        isNull,
      );
      expect(ExternalFileSignature.extensionForHeader(const [0xFF]), isNull);
      expect(ExternalFileSignature.extensionForHeader(const []), isNull);
    });
  });
}
