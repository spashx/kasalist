// RQ-DET-002 / RQ-MED-001
// Widget tests of the form photos section: tapping a photo opens the viewer.
// Generated with Claude Code

import 'package:flutins/data/providers/media_providers.dart';
import 'package:flutins/presentation/common/encrypted_media_image.dart';
import 'package:flutins/presentation/item_form/item_form_controller.dart';
import 'package:flutins/presentation/item_form/widgets/photos_section.dart';
import 'package:flutins/presentation/item_detail/photo_viewer_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_media_picker_service.dart';
import '../../../helpers/fake_media_store.dart';
import '../../../helpers/item_factory.dart';
import '../../../helpers/pump_app.dart';

// RQ-DET-002 / RQ-MED-001
class _NoopController implements ItemFormController {
  // RQ-DET-002 / RQ-MED-001
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// RQ-DET-002 / RQ-MED-001
void main() {
  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [mediaStoreProvider.overrideWithValue(FakeMediaStore())],
        child: localizedApp(
          Scaffold(
            body: SingleChildScrollView(
              child: PhotosSection(
                attachments: [
                  makeAttachment(id: 'extra'),
                  makeAttachment(id: 'main', isMainPhoto: true),
                ],
                notifier: _NoopController(),
                pickerService: FakeMediaPickerService(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('PhotosSection viewer -- RQ-DET-002', () {
    testWidgets('Given the form, When tapping an additional photo, Then the '
        'viewer opens on it', (tester) async {
      await pump(tester);
      await tester.tap(find.byType(MediaImage).last);
      await tester.pumpAndSettle();

      expect(find.byType(PhotoViewer), findsOneWidget);
      expect(find.text('2 / 2'), findsOneWidget);
    });

    testWidgets('Given the form, When tapping the main photo, Then the '
        'viewer opens on it and a replace button exists', (tester) async {
      await pump(tester);
      expect(find.byTooltip('Replace main photo'), findsOneWidget);
      await tester.tap(find.byType(MediaImage).first);
      await tester.pumpAndSettle();

      expect(find.text('1 / 2'), findsOneWidget);
    });
  });
}
