// RQ-OBJ-012 / RQ-OBJ-013 / RQ-OBJ-015 / RQ-OBJ-018 / RQ-OBJ-019 / DEC-SCR-010 / RQ-MED-004 / RQ-OBJ-021 / DEC-OBJ-009
// Widget tests for the v2 item form screen.
// Generated with Claude Code

import 'dart:io';

import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/providers/media_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/domain/entities/app_settings.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/presentation/item_form/item_form_controller.dart';
import 'package:flutins/presentation/item_form/item_form_screen.dart';
import 'package:flutins/presentation/item_form/services/media_picker_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_media_picker_service.dart';
import '../../helpers/fake_media_store.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/test_database.dart';

// RQ-OBJ-012 / RQ-OBJ-013 / RQ-OBJ-015 / RQ-OBJ-018 / RQ-OBJ-019
void main() {
  late AppDatabase db;
  late FakeMediaPickerService picker;

  Future<void> pumpForm(WidgetTester tester) async {
    db = createTestDatabase();
    picker = FakeMediaPickerService();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          mediaStoreProvider.overrideWithValue(FakeMediaStore()),
          mediaPickerServiceProvider.overrideWithValue(picker),
          appSettingsProvider.overrideWith(
            (ref) => Stream.value(AppSettings.defaults),
          ),
        ],
        child: localizedApp(
          Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ItemFormScreen(),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  }

  Finder field(String label) => find.widgetWithText(TextField, label);

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(ItemFormScreen)));

  group('RQ-OBJ-012 -- Save button and error display', () {
    testWidgets('Given a new form, When shown, Then Save is enabled and no '
        'error is visible', (tester) async {
      await pumpForm(tester);

      final save = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(save.onPressed, isNotNull);
      expect(find.text('Name is required.'), findsNothing);
      await unmount(tester);
    });

    testWidgets('Given an empty form, When Save is tapped, Then only the '
        'name error and the fix-errors snackbar are shown '
        '(RQ-OBJ-021 / DEC-OBJ-009)', (tester) async {
      await pumpForm(tester);

      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      expect(find.text('Name is required.'), findsOneWidget);
      expect(find.text('Category is required.'), findsNothing);
      expect(find.text('A main photo is required.'), findsNothing);
      expect(find.text('Please complete the required fields.'), findsOneWidget);
      await unmount(tester);
    });
  });

  group('RQ-OBJ-013 -- discard confirmation', () {
    testWidgets('Given no change, When back is pressed, Then the form closes '
        'without a dialog', (tester) async {
      await pumpForm(tester);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(ItemFormScreen), findsNothing);
      expect(find.text('Discard changes?'), findsNothing);
      await unmount(tester);
    });

    testWidgets('Given a change, When back is pressed, Then the discard '
        'dialog appears and Keep editing stays', (tester) async {
      await pumpForm(tester);
      await tester.enterText(field('Name *'), 'Camera');
      await tester.pump();

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);

      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(find.byType(ItemFormScreen), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.byType(ItemFormScreen), findsNothing);
      await unmount(tester);
    });
  });

  group('RQ-OBJ-019 -- amount field', () {
    testWidgets('Given "12,345" in the purchase price, When Save is tapped, '
        'Then the invalid amount error is shown', (tester) async {
      await pumpForm(tester);
      await tester.enterText(field('Purchase price'), '12,345');

      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      expect(
        find.text('Enter a positive amount with at most 2 decimals.'),
        findsOneWidget,
      );
      await unmount(tester);
    });
  });

  group('RQ-OBJ-018 -- category suggestions', () {
    testWidgets('Given typing a prefix, When the field has focus, Then the '
        'predefined category is proposed', (tester) async {
      await pumpForm(tester);

      await tester.enterText(field('Category'), 'Elec');
      await tester.pumpAndSettle();

      expect(find.text('Electronics'), findsOneWidget);
      await unmount(tester);
    });
  });

  group('RQ-OBJ-015 -- pending custom property', () {
    testWidgets('Given a typed new property row, When Save is tapped, Then '
        'the property is committed to the draft', (tester) async {
      await pumpForm(tester);
      await tester.ensureVisible(find.text('Add property'));
      await tester.tap(find.text('Add property'));
      await tester.pump();
      await tester.enterText(field('Property name'), 'Color');
      await tester.enterText(field('Value'), 'Black');
      expect(
        containerOf(
          tester,
        ).read(itemFormControllerProvider()).requireValue.customProperties,
        isEmpty,
      );

      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      expect(
        containerOf(
          tester,
        ).read(itemFormControllerProvider()).requireValue.customProperties,
        {'Color': 'Black'},
      );
      await unmount(tester);
    });

    testWidgets('Given a duplicate key typed in a new row, Then the inline '
        'error is shown', (tester) async {
      await pumpForm(tester);
      containerOf(
        tester,
      ).read(itemFormControllerProvider().notifier).setCustomProperty('A', '1');
      await tester.ensureVisible(find.text('Add property'));
      await tester.tap(find.text('Add property'));
      await tester.pump();
      await tester.enterText(field('Property name'), 'a');
      await tester.pump();

      expect(find.text('This property name already exists.'), findsOneWidget);
      await unmount(tester);
    });
  });

  group('RQ-MED-008 / RQ-MED-009 -- photos', () {
    testWidgets('Given three picked gallery photos, When Add photo is tapped, '
        'Then three attachments are added', (tester) async {
      await pumpForm(tester);
      picker.galleryMultiResult = [
        for (final n in ['a', 'b', 'c'])
          PickedFile(fileName: '$n.jpg', filePath: '/$n.jpg'),
      ];

      await tester.ensureVisible(find.text('Add photo'));
      await tester.tap(find.text('Add photo'));
      await tester.pumpAndSettle();

      final media = containerOf(
        tester,
      ).read(itemFormControllerProvider()).requireValue.mediaAttachments;
      expect(media.where((a) => a.type == MediaType.photo), hasLength(3));
      await unmount(tester);
    });
  });

  // RQ-MED-004 (aligned with the code by TASK-MIG-050): each extra photo and
  // each document has its own delete button, confirmed by a dialog; the main
  // photo is replaced, never deleted.
  group('RQ-MED-004 -- media deletion', () {
    const deleteLabel = 'Delete';
    const cancelLabel = 'Cancel';

    List<MediaAttachment> media(WidgetTester tester) => containerOf(
      tester,
    ).read(itemFormControllerProvider()).requireValue.mediaAttachments;

    Future<void> addMedia(WidgetTester tester) async {
      picker.galleryMultiResult = [
        const PickedFile(fileName: 'extra.jpg', filePath: '/extra.jpg'),
      ];
      picker.documentsResult = [
        const PickedFile(fileName: 'invoice.pdf', filePath: '/invoice.pdf'),
      ];
      await tester.ensureVisible(find.text('Add photo'));
      await tester.tap(find.text('Add photo'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Add document'));
      await tester.tap(find.text('Add document'));
      await tester.pumpAndSettle();
    }

    Future<void> tapDelete(WidgetTester tester, int index) async {
      final button = find.byTooltip(deleteLabel).at(index);
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    testWidgets('Given an extra photo and a document, When Delete is tapped '
        'and confirmed on each, Then both leave the item', (tester) async {
      await pumpForm(tester);
      await addMedia(tester);
      expect(media(tester), hasLength(2));

      await tapDelete(tester, 0);
      await tester.tap(find.widgetWithText(TextButton, deleteLabel));
      await tester.pumpAndSettle();
      expect(media(tester), hasLength(1));

      await tapDelete(tester, 0);
      await tester.tap(find.widgetWithText(TextButton, deleteLabel));
      await tester.pumpAndSettle();
      expect(media(tester), isEmpty);
      await unmount(tester);
    });

    testWidgets('Given an extra photo, When Delete is tapped and cancelled, '
        'Then the photo stays', (tester) async {
      await pumpForm(tester);
      await addMedia(tester);

      await tapDelete(tester, 0);
      await tester.tap(find.widgetWithText(TextButton, cancelLabel));
      await tester.pumpAndSettle();

      expect(media(tester), hasLength(2));
      await unmount(tester);
    });

    testWidgets('Given a main photo, When the form is shown, Then it offers no '
        'delete button', (tester) async {
      await pumpForm(tester);
      await addMedia(tester);
      final before = find.byTooltip(deleteLabel).evaluate().length;
      final extra = media(tester).firstWhere((a) => a.type == MediaType.photo);
      containerOf(
        tester,
      ).read(itemFormControllerProvider().notifier).setMainPhoto(extra.id);
      await tester.pumpAndSettle();

      expect(find.byTooltip(deleteLabel), findsNWidgets(before - 1));
      await unmount(tester);
    });
  });

  group('RQ-MED-006 import failures (D8)', () {
    testWidgets('Given an import that throws, When adding a document, Then '
        'a SnackBar explains the failure (D8)', (tester) async {
      db = createTestDatabase();
      picker = FakeMediaPickerService()
        ..documentsResult = [
          const PickedFile(fileName: 'a.pdf', filePath: '/src/a.pdf'),
        ];
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            mediaStoreProvider.overrideWithValue(_ThrowingStore()),
            mediaPickerServiceProvider.overrideWithValue(picker),
            appSettingsProvider.overrideWith(
              (ref) => Stream.value(AppSettings.defaults),
            ),
          ],
          child: localizedApp(const ItemFormScreen()),
        ),
      );
      await tester.pumpAndSettle();
      final add = find.text('Add document');
      await tester.ensureVisible(add);
      await tester.tap(add);
      await tester.pumpAndSettle();

      expect(find.textContaining('Could not add the file'), findsOneWidget);
      await unmount(tester);
    });
  });
}

// RQ-OBJ-012 / RQ-OBJ-013 / RQ-OBJ-015 / RQ-OBJ-018 / RQ-OBJ-019
class _ThrowingStore extends FakeMediaStore {
  // RQ-OBJ-012 / RQ-OBJ-013 / RQ-OBJ-015 / RQ-OBJ-018 / RQ-OBJ-019
  @override
  Future<String> importFile(
    String sourcePath, {
    required String itemId,
    required MediaType type,
  }) async => throw const FileSystemException('disk full');
}
