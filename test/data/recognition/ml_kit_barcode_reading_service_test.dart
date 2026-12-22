// RQ-OCR-003 / RQ-OCR-007 / DEC-OCR-002 / DEC-OCR-003 / DEC-OCR-004
// Unit tests for the barcode reading service, with a fake engine.
// Generated with Claude Code

import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:flutins/data/providers/recognition_providers.dart';
import 'package:flutins/data/recognition/barcode_engine.dart';
import 'package:flutins/data/recognition/ml_kit_barcode_reading_service.dart';
import 'package:flutins/data/recognition/raw_bitmap.dart';
import 'package:flutins/domain/services/text_recognition_service.dart';

const int _size = 2;
const String _serial = 'SN123456';
const String _ean = '3700123456789';

/// Engine returning fixed raw values -- RQ-OCR-003.
class _FakeBarcodeEngine implements BarcodeEngine {
  _FakeBarcodeEngine(this.values);

  final List<String?> values;
  RawBitmap? received;

  @override
  Future<List<String?>> read(RawBitmap bitmap) async {
    received = bitmap;
    return values;
  }

  @override
  Future<void> close() async {}
}

Uint8List _png() => img.encodePng(img.Image(width: _size, height: _size));

// RQ-OCR-003 / RQ-OCR-007
void main() {
  group('MlKitBarcodeReadingService -- RQ-OCR-003 / DEC-OCR-002', () {
    test('Given decoded barcode values returned by the scanner, When the '
        'service reads a photo, Then it returns the non-empty distinct values '
        'in scanner order', () async {
      final engine = _FakeBarcodeEngine([_serial, null, '', _ean, _serial]);
      final values = await MlKitBarcodeReadingService(engine).read(_png());
      expect(values, [_serial, _ean]);
      expect(engine.received?.width, _size);
    });

    test('Given bytes that are not an image, When read, '
        'Then a RecognitionException is thrown', () async {
      await expectLater(
        MlKitBarcodeReadingService(
          _FakeBarcodeEngine([]),
        ).read(Uint8List.fromList([0])),
        throwsA(isA<RecognitionException>()),
      );
    });
  });

  group('Barcode provider -- RQ-OCR-007 / DEC-OCR-003', () {
    test('Given a platform other than Android, When the service provider is '
        'read, Then the service reports itself unavailable', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(
        container.read(barcodeReadingServiceProvider).isAvailable,
        isFalse,
      );
    });
  });
}
