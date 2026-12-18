// RQ-OCR-002 / RQ-OCR-003 / RQ-OCR-006 / RQ-OCR-007 / DEC-OCR-002 / DEC-OCR-003 / DEC-OCR-007
// Widget tests of the photo text recognition and barcode reading actions of the item form.
// Generated with Claude Code

import 'dart:io';
import 'dart:typed_data';

import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/providers/media_providers.dart';
import 'package:flutins/data/providers/recognition_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/domain/entities/app_settings.dart';
import 'package:flutins/domain/services/barcode_reading_service.dart';
import 'package:flutins/domain/services/text_recognition_service.dart';
import 'package:flutins/presentation/item_form/item_form_controller.dart';
import 'package:flutins/presentation/item_form/item_form_screen.dart';
import 'package:flutins/presentation/item_form/recognition/photo_recognition_source_sheet.dart';
import 'package:flutins/presentation/item_form/services/media_picker_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_media_picker_service.dart';
import '../../../helpers/fake_media_store.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_database.dart';

const String _textAction = 'Recognise text on a photo';
const String _barcodeAction = 'Read a barcode';
const String _reviewTitle = 'Recognised values';
const String _noValue = 'No value found';
const String _serial = 'SN123456';
const String _photoName = 'front.jpg';
const Duration _realIoDelay = Duration(milliseconds: 20);
const int _realIoCycles = 50;

/// Text recognition counting its image calls -- RQ-OCR-002.
class _FakeText implements TextRecognitionService {
  _FakeText({this.available = true});

  final bool available;
  int imageCalls = 0;

  @override
  bool get isAvailable => available;

  @override
  Future<String> recogniseImage(Uint8List encodedImage) async {
    imageCalls++;
    return 'Model: X100';
  }

  @override
  Future<String> recognisePdf(Uint8List pdf) async => '';
}

/// Barcode reading returning [values] -- RQ-OCR-003.
class _FakeBarcode implements BarcodeReadingService {
  _FakeBarcode({this.available = true, this.values = const [_serial]});

  final bool available;
  final List<String> values;

  @override
  bool get isAvailable => available;

  @override
  Future<List<String>> read(Uint8List encodedImage) async => values;
}

// RQ-OCR-002 / RQ-OCR-003 / RQ-OCR-006 / RQ-OCR-007
void main() {
  late AppDatabase db;
  late FakeMediaPickerService picker;
  late File cameraFile;

  Future<ProviderContainer> pumpForm(
    WidgetTester tester, {
    _FakeText? text,
    _FakeBarcode? barcode,
  }) async {
    db = createTestDatabase();
    addTearDown(db.close);
    final dir = Directory.systemTemp.createTempSync('ocr_photo_');
    addTearDown(() => dir.deleteSync(recursive: true));
    cameraFile = File('${dir.path}/camera.jpg')..writeAsBytesSync([1, 2, 3]);
    picker = FakeMediaPickerService()
      ..cameraAvailable = true
      ..cameraResult = PickedFile(
        fileName: 'camera.jpg',
        filePath: cameraFile.path,
      );
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        mediaStoreProvider.overrideWithValue(FakeMediaStore()),
        mediaPickerServiceProvider.overrideWithValue(picker),
        textRecognitionServiceProvider.overrideWithValue(text ?? _FakeText()),
        barcodeReadingServiceProvider.overrideWithValue(
          barcode ?? _FakeBarcode(),
        ),
        appSettingsProvider.overrideWith(
          (ref) => Stream.value(AppSettings.defaults),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: localizedApp(const ItemFormScreen()),
      ),
    );
    await tester.pumpAndSettle();
    // Capture-first prompt of create mode (RQ-MED-002): dismissed.
    if (find.byType(BottomSheet).evaluate().isNotEmpty) {
      await tester.tapAt(const Offset(1, 1));
      await tester.pumpAndSettle();
    }
    return container;
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  }

  /// Whether the recognition ended: review opened or empty-result message.
  bool recognitionEnded() =>
      find.text(_reviewTitle).evaluate().isNotEmpty ||
      find.text(_noValue).evaluate().isNotEmpty;

  /// Picks the camera source -- RQ-OCR-003 / RQ-OCR-008. The picker file is
  /// read then deleted with real I/O: each I/O step completes on the real
  /// event loop (runAsync) but its continuation is queued in the fake-async
  /// zone, run by the next pump; so wait/pump cycles repeat until the
  /// recognition ends.
  Future<void> chooseCamera(WidgetTester tester) async {
    await tester.tap(find.byKey(PhotoRecognitionSourceSheet.cameraKey));
    await tester.pumpAndSettle();
    for (var i = 0; i < _realIoCycles && !recognitionEnded(); i++) {
      await tester.runAsync(() => Future<void>.delayed(_realIoDelay));
      await tester.pumpAndSettle();
    }
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  group('Barcode reading -- RQ-OCR-003 / DEC-OCR-002', () {
    testWidgets('Given available services, When the user reads a barcode on '
        'a new photo and applies it, Then the serial number field shows the '
        'decoded value, the item photos are unchanged and the picker file is '
        'deleted', (tester) async {
      final container = await pumpForm(tester);
      await tapText(tester, _barcodeAction);
      await chooseCamera(tester);
      expect(find.text(_reviewTitle), findsOneWidget);
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, _serial), findsOneWidget);
      final state = container.read(itemFormControllerProvider()).requireValue;
      expect(state.mediaAttachments, isEmpty);
      expect(cameraFile.existsSync(), isFalse);
      await unmount(tester);
    });

    testWidgets('Given a photo without barcode, When read, '
        'Then "No value found" is displayed', (tester) async {
      await pumpForm(tester, barcode: _FakeBarcode(values: const []));
      await tapText(tester, _barcodeAction);
      await chooseCamera(tester);
      expect(find.text(_noValue), findsOneWidget);
      await unmount(tester);
    });
  });

  group('Photo text recognition -- RQ-OCR-002', () {
    testWidgets('Given an attached photo, When the user recognises its text, '
        'Then the image recognition runs and the review opens', (tester) async {
      final text = _FakeText();
      await pumpForm(tester, text: text);
      picker.galleryMultiResult = [
        const PickedFile(fileName: _photoName, filePath: '/$_photoName'),
      ];
      picker.cameraAvailable = false;
      await tapText(tester, 'Add photo');
      await tapText(tester, _textAction);
      await tester.tap(find.text(_photoName));
      await tester.pumpAndSettle();
      expect(text.imageCalls, 1);
      expect(find.text(_reviewTitle), findsOneWidget);
      await unmount(tester);
    });
  });

  group('Action visibility -- RQ-OCR-007', () {
    testWidgets(
      'Given unavailable services, Then neither action is displayed',
      (tester) async {
        await pumpForm(
          tester,
          text: _FakeText(available: false),
          barcode: _FakeBarcode(available: false),
        );
        expect(find.text(_textAction), findsNothing);
        expect(find.text(_barcodeAction), findsNothing);
        await unmount(tester);
      },
    );
  });
}
