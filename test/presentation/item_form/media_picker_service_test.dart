// RQ-MED-001 / RQ-MED-002 / RQ-MED-003 / RQ-MED-008 / DEC-MED-002
// Unit tests for MediaPickerService: verifies interface contract
// delegation to image_picker and file_picker via mock.
// Generated with Claude Code (v2.0 changes)

import 'package:flutter_test/flutter_test.dart';
import 'package:flutins/presentation/item_form/services/media_picker_service.dart';

import '../../helpers/fake_media_picker_service.dart';

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

// RQ-MED-001 / RQ-MED-002 / RQ-MED-003 / RQ-MED-008
void main() {
  group('MediaPickerService (Fake) --', () {
    late FakeMediaPickerService service;

    setUp(() {
      service = FakeMediaPickerService();
    });

    // -----------------------------------------------------------------------
    // RQ-MED-002: camera availability
    // -----------------------------------------------------------------------

    group('RQ-MED-002 -- camera detection', () {
      test('Given camera is not available, '
          'When isCameraAvailable is called, '
          'Then it returns false', () async {
        // Given
        service.cameraAvailable = false;

        // When
        final result = await service.isCameraAvailable();

        // Then
        expect(result, isFalse);
      });

      test('Given camera is available, '
          'When isCameraAvailable is called, '
          'Then it returns true', () async {
        // Given
        service.cameraAvailable = true;

        // When
        final result = await service.isCameraAvailable();

        // Then
        expect(result, isTrue);
      });
    });

    // -----------------------------------------------------------------------
    // RQ-MED-001: photo picking
    // -----------------------------------------------------------------------

    group('RQ-MED-001 -- photo picking', () {
      test('Given a camera result is configured, '
          'When pickPhotoFromCamera is called, '
          'Then it returns the configured PickedFile', () async {
        // Given
        const expected = PickedFile(
          fileName: 'camera.jpg',
          filePath: '/tmp/camera.jpg',
        );
        service.cameraResult = expected;

        // When
        final result = await service.pickPhotoFromCamera();

        // Then
        expect(result, isNotNull);
        expect(result!.fileName, 'camera.jpg');
        expect(result.filePath, '/tmp/camera.jpg');
      });

      test('Given no camera result is configured (user cancelled), '
          'When pickPhotoFromCamera is called, '
          'Then it returns null', () async {
        // Given -- default: cameraResult is null

        // When
        final result = await service.pickPhotoFromCamera();

        // Then
        expect(result, isNull);
      });

      test('Given a gallery result is configured, '
          'When pickPhotoFromGallery is called, '
          'Then it returns the configured PickedFile', () async {
        // Given
        const expected = PickedFile(
          fileName: 'gallery.jpg',
          filePath: '/tmp/gallery.jpg',
        );
        service.galleryResult = expected;

        // When
        final result = await service.pickPhotoFromGallery();

        // Then
        expect(result, isNotNull);
        expect(result!.fileName, 'gallery.jpg');
        expect(result.filePath, '/tmp/gallery.jpg');
      });

      test('Given no gallery result is configured (user cancelled), '
          'When pickPhotoFromGallery is called, '
          'Then it returns null', () async {
        // Given -- default: galleryResult is null

        // When
        final result = await service.pickPhotoFromGallery();

        // Then
        expect(result, isNull);
      });
    });

    // -----------------------------------------------------------------------
    // RQ-MED-003: document picking
    // -----------------------------------------------------------------------

    group('RQ-MED-003 -- document picking', () {
      test('Given a document result is configured, '
          'When pickDocuments is called, '
          'Then it returns the configured PickedFile', () async {
        // Given
        const expected = PickedFile(
          fileName: 'invoice.pdf',
          filePath: '/tmp/invoice.pdf',
        );
        service.documentsResult = [expected];

        // When
        final result = await service.pickDocuments();

        // Then
        expect(result, hasLength(1));
        expect(result.single.fileName, 'invoice.pdf');
        expect(result.single.filePath, '/tmp/invoice.pdf');
      });

      test('Given no document result is configured (user cancelled), '
          'When pickDocuments is called, '
          'Then it returns an empty list', () async {
        // Given -- default: documentResult is null

        // When
        final result = await service.pickDocuments();

        // Then
        expect(result, isEmpty);
      });
    });

    group('RQ-MED-008 -- multi photo picking', () {
      test('Given three gallery photos are configured, '
          'When pickPhotosFromGallery is called, '
          'Then all three files are returned in order', () async {
        // Given
        service.galleryMultiResult = [
          for (final n in ['a', 'b', 'c'])
            PickedFile(fileName: '$n.jpg', filePath: '/tmp/$n.jpg'),
        ];

        // When
        final result = await service.pickPhotosFromGallery();

        // Then
        expect(result.map((f) => f.fileName), ['a.jpg', 'b.jpg', 'c.jpg']);
      });
    });
  });
}
