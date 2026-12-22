// RQ-MED-007 / RQ-EXP-008 / DEC-MED-007 / DEC-EXP-014 / RQ-MED-012
// Unit tests for PhotoProcessor (downscaling, JPEG output, thumbnails).
// Generated with Claude Code

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/data/media/photo_processor.dart';

import '../../helpers/image_factory.dart';

const int _bigWidth = 4000;
const int _bigHeight = 3000;
const int _smallWidth = 200;
const int _smallHeight = 100;
const int _garbageLength = 64;
const int _garbageFill = 3;

// RQ-MED-007 / RQ-EXP-008
void main() {
  const processor = PhotoProcessor();

  group('PhotoProcessor.normalize -- RQ-MED-007', () {
    test(
      'Given a large PNG, When normalized, Then longest edge is 2560',
      () async {
        final result = await processor.normalize(
          makePng(_bigWidth, _bigHeight),
        );

        final stored = decodeOrThrow(result.bytes);
        expect(result.isJpeg, isTrue);
        expect(isJpegBytes(result.bytes), isTrue);
        expect(stored.width, PhotoProcessor.storedMaxEdge);
        expect(
          stored.height,
          _bigHeight * PhotoProcessor.storedMaxEdge ~/ _bigWidth,
        );
      },
    );

    test(
      'Given a large image, When normalized, Then thumbnail is 320',
      () async {
        final result = await processor.normalize(
          makeJpeg(_bigWidth, _bigHeight),
        );

        final thumb = decodeOrThrow(result.thumbnail!);
        expect(isJpegBytes(result.thumbnail!), isTrue);
        expect(thumb.width, PhotoProcessor.thumbnailMaxEdge);
        expect(
          thumb.height,
          _bigHeight * PhotoProcessor.thumbnailMaxEdge ~/ _bigWidth,
        );
      },
    );

    test(
      'Given a portrait image, When normalized, Then height is longest',
      () async {
        final result = await processor.normalize(
          makeJpeg(_bigHeight, _bigWidth),
        );

        final stored = decodeOrThrow(result.bytes);
        expect(stored.height, PhotoProcessor.storedMaxEdge);
        expect(stored.width, lessThan(stored.height));
      },
    );

    test('Given a small image, When normalized, Then not upscaled', () async {
      final result = await processor.normalize(
        makePng(_smallWidth, _smallHeight),
      );

      final stored = decodeOrThrow(result.bytes);
      final thumb = decodeOrThrow(result.thumbnail!);
      expect(stored.width, _smallWidth);
      expect(stored.height, _smallHeight);
      expect(math.max(thumb.width, thumb.height), _smallWidth);
    });

    test('Given undecodable bytes, When normalized, Then unchanged', () async {
      final garbage = Uint8List(_garbageLength)
        ..fillRange(0, _garbageLength, _garbageFill);

      final result = await processor.normalize(garbage);

      expect(result.bytes, garbage);
      expect(result.thumbnail, isNull);
      expect(result.isJpeg, isFalse);
    });
  });

  group('PhotoProcessor.forReport -- RQ-EXP-008', () {
    test('Given a large image, When forReport, Then edge is 1600', () async {
      final bytes = await processor.forReport(makeJpeg(_bigWidth, _bigHeight));

      final image = decodeOrThrow(bytes);
      expect(image.width, PhotoProcessor.reportMaxEdge);
      expect(
        image.height,
        _bigHeight * PhotoProcessor.reportMaxEdge ~/ _bigWidth,
      );
    });

    test('Given undecodable bytes, When forReport, Then unchanged', () async {
      final garbage = Uint8List(_garbageLength);
      expect(await processor.forReport(garbage), garbage);
    });
  });
}
