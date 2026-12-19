// RQ-MED-013 / RQ-MED-014 / DEC-MED-016 / DEC-MED-017 / RQ-DSN-001
// Widget tests of the external files given to the item form (share) and of
// the file drop onto the form (Windows).
// Generated with Claude Code

import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/providers/external_file_providers.dart';
import 'package:flutins/data/providers/media_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/domain/entities/app_settings.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/value_objects/external_file_batch.dart';
import 'package:flutins/presentation/item_form/item_form_controller.dart';
import 'package:flutins/presentation/item_form/item_form_screen.dart';
import 'package:flutins/presentation/item_form/services/media_picker_service.dart';
import 'package:flutins/presentation/item_form/widgets/file_drop_zone.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_media_picker_service.dart';
import '../../helpers/fake_media_store.dart';
import '../../helpers/fake_shared_file_source.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/test_database.dart';

// RQ-MED-013 / RQ-MED-014 / DEC-MED-016 / DEC-MED-017
void main() {
  late AppDatabase db;
  late FakeMediaPickerService picker;
  late FakeSharedFileSource source;

  Future<void> pumpForm(
    WidgetTester tester, {
    ExternalFileBatch? externalFiles,
    bool dropSupported = false,
    bool cameraAvailable = false,
  }) async {
    db = createTestDatabase();
    picker = FakeMediaPickerService()..cameraAvailable = cameraAvailable;
    source = FakeSharedFileSource();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          mediaStoreProvider.overrideWithValue(FakeMediaStore()),
          mediaPickerServiceProvider.overrideWithValue(picker),
          sharedFileSourceProvider.overrideWithValue(source),
          fileDropSupportedProvider.overrideWithValue(dropSupported),
          appSettingsProvider.overrideWith(
            (ref) => Stream.value(AppSettings.defaults),
          ),
        ],
        child: localizedApp(ItemFormScreen(externalFiles: externalFiles)),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  }

  List<MediaAttachment> media(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.byType(ItemFormScreen)),
  ).read(itemFormControllerProvider()).requireValue.mediaAttachments;

  group('RQ-MED-013 -- shared files given to the form (DEC-MED-016)', () {
    testWidgets('Given a shared PDF and photo, When the creation form opens, '
        'Then they are attached, the files released and no camera prompt '
        'is shown', (tester) async {
      await pumpForm(
        tester,
        cameraAvailable: true,
        externalFiles: const ExternalFileBatch(
          photoPaths: ['/cache/front.jpg'],
          documentPaths: ['/cache/invoice.pdf'],
        ),
      );

      expect(find.text('invoice.pdf'), findsOneWidget);
      expect(media(tester).map((m) => (m.fileName, m.type, m.isMainPhoto)), [
        ('front.jpg', MediaType.photo, true),
        ('invoice.pdf', MediaType.document, false),
      ]);
      expect(source.released, ['/cache/front.jpg', '/cache/invoice.pdf']);
      expect(find.text('Take a photo'), findsNothing);
      await unmount(tester);
    });
  });

  group('RQ-MED-014 -- file drop onto the form (DEC-MED-017)', () {
    testWidgets('Given drop unsupported (not Windows), When the form is shown, '
        'Then no drop target is built', (tester) async {
      await pumpForm(tester);

      expect(find.byType(DropTarget), findsNothing);
      await unmount(tester);
    });

    testWidgets('Given the form on Windows, When "invoice.pdf" and "front.jpg" '
        'are dropped, Then the image is a photo and the PDF a document', (
      tester,
    ) async {
      await pumpForm(tester, dropSupported: true);
      final target = tester.widget<DropTarget>(find.byType(DropTarget));

      target.onDragEntered!(
        DropEventDetails(
          localPosition: Offset.zero,
          globalPosition: Offset.zero,
        ),
      );
      await tester.pump();
      expect(find.byKey(FileDropZone.highlightKey), findsOneWidget);

      target.onDragDone!(
        DropDoneDetails(
          files: [
            DropItemFile('C:/docs/invoice.pdf'),
            DropItemFile('C:/docs/front.jpg'),
          ],
          localPosition: Offset.zero,
          globalPosition: Offset.zero,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(FileDropZone.highlightKey), findsNothing);
      expect(media(tester).map((m) => (m.fileName, m.type)), [
        ('front.jpg', MediaType.photo),
        ('invoice.pdf', MediaType.document),
      ]);
      expect(source.released, isEmpty);
      await unmount(tester);
    });

    testWidgets('Given a drag hovering the form, When it leaves, Then the '
        'highlight disappears', (tester) async {
      await pumpForm(tester, dropSupported: true);
      final target = tester.widget<DropTarget>(find.byType(DropTarget));
      final details = DropEventDetails(
        localPosition: Offset.zero,
        globalPosition: Offset.zero,
      );

      target.onDragEntered!(details);
      await tester.pump();
      target.onDragExited!(details);
      await tester.pump();

      expect(find.byKey(FileDropZone.highlightKey), findsNothing);
      await unmount(tester);
    });
  });
}
