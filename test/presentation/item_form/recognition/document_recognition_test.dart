// RQ-OCR-001 / RQ-OCR-005 / RQ-OCR-006 / RQ-OCR-007 / DEC-OCR-003 / DEC-OCR-007
// Widget tests of the document recognition action of the item form.
// Generated with Claude Code

import 'dart:typed_data';

import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/providers/media_providers.dart';
import 'package:flutins/data/providers/recognition_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/domain/entities/app_settings.dart';
import 'package:flutins/domain/services/text_recognition_service.dart';
import 'package:flutins/presentation/item_form/item_form_screen.dart';
import 'package:flutins/presentation/item_form/services/media_picker_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_media_picker_service.dart';
import '../../../helpers/fake_media_store.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_database.dart';

const String _action = 'Recognise text';
const String _reviewTitle = 'Recognised values';
const String _noValue = 'No value found';
const String _brand = 'Sony';
const String _invoiceText = 'Brand: $_brand';
const String _pdf = 'invoice.pdf';
const String _image = 'scan.jpg';
const String _word = 'notes.docx';

/// Recognition service returning [text] and counting its calls -- RQ-OCR-001.
class _FakeTextRecognition implements TextRecognitionService {
  _FakeTextRecognition({
    this.available = true,
    this.text = _invoiceText,
    this.fail = false,
  });

  final bool available;
  final String text;
  final bool fail;
  int pdfCalls = 0;
  int imageCalls = 0;

  @override
  bool get isAvailable => available;

  @override
  Future<String> recognisePdf(Uint8List pdf) async {
    pdfCalls++;
    if (fail) throw const RecognitionException('broken');
    return text;
  }

  @override
  Future<String> recogniseImage(Uint8List encodedImage) async {
    imageCalls++;
    if (fail) throw const RecognitionException('broken');
    return text;
  }
}

// RQ-OCR-001 / RQ-OCR-005 / RQ-OCR-006 / RQ-OCR-007
void main() {
  late AppDatabase db;

  Future<void> pumpFormWithDocument(
    WidgetTester tester,
    _FakeTextRecognition service,
    String fileName,
  ) async {
    db = createTestDatabase();
    addTearDown(db.close);
    final picker = FakeMediaPickerService()
      ..documentsResult = [
        PickedFile(fileName: fileName, filePath: '/$fileName'),
      ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          mediaStoreProvider.overrideWithValue(FakeMediaStore()),
          mediaPickerServiceProvider.overrideWithValue(picker),
          textRecognitionServiceProvider.overrideWithValue(service),
          appSettingsProvider.overrideWith(
            (ref) => Stream.value(AppSettings.defaults),
          ),
        ],
        child: localizedApp(const ItemFormScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add document'));
    await tester.tap(find.text('Add document'));
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> tapAction(WidgetTester tester) async {
    await tester.ensureVisible(find.byTooltip(_action));
    await tester.tap(find.byTooltip(_action));
    await tester.pumpAndSettle();
  }

  group('Document recognition action -- RQ-OCR-001 / DEC-OCR-007', () {
    testWidgets('Given an available service and an attached PDF document, '
        'When the user requests its recognition and applies the values, '
        'Then the review opens and the form field shows the value', (
      tester,
    ) async {
      final service = _FakeTextRecognition();
      await pumpFormWithDocument(tester, service, _pdf);
      await tapAction(tester);
      expect(service.pdfCalls, 1);
      expect(find.text(_reviewTitle), findsOneWidget);
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(find.text(_reviewTitle), findsNothing);
      expect(find.widgetWithText(TextField, _brand), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('Given an attached image document, When recognised, '
        'Then the image recognition is used', (tester) async {
      final service = _FakeTextRecognition();
      await pumpFormWithDocument(tester, service, _image);
      await tapAction(tester);
      expect(service.imageCalls, 1);
      expect(service.pdfCalls, 0);
      await unmount(tester);
    });

    testWidgets('Given a recognition returning no candidate, When requested, '
        'Then "No value found" is displayed and the form is unchanged', (
      tester,
    ) async {
      final service = _FakeTextRecognition(text: '');
      await pumpFormWithDocument(tester, service, _pdf);
      await tapAction(tester);
      expect(find.text(_noValue), findsOneWidget);
      expect(find.text(_reviewTitle), findsNothing);
      await unmount(tester);
    });

    testWidgets('Given a failing recognition, When requested, '
        'Then "No value found" is displayed', (tester) async {
      final service = _FakeTextRecognition(fail: true);
      await pumpFormWithDocument(tester, service, _pdf);
      await tapAction(tester);
      expect(find.text(_noValue), findsOneWidget);
      await unmount(tester);
    });
  });

  group('Action visibility -- RQ-OCR-007 / DEC-OCR-003', () {
    testWidgets('Given an unavailable service, When a PDF is attached, '
        'Then no recognition action is displayed', (tester) async {
      await pumpFormWithDocument(
        tester,
        _FakeTextRecognition(available: false),
        _pdf,
      );
      expect(find.byTooltip(_action), findsNothing);
      await unmount(tester);
    });

    testWidgets('Given a document that is neither image nor PDF, '
        'Then no recognition action is displayed', (tester) async {
      await pumpFormWithDocument(tester, _FakeTextRecognition(), _word);
      expect(find.text(_word), findsOneWidget);
      expect(find.byTooltip(_action), findsNothing);
      await unmount(tester);
    });
  });
}
