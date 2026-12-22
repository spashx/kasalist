// RQ-NFR-007 / DEC-DET-008 / RQ-OBJ-022 / DEC-OBJ-012
// Widget tests of the Ctrl+S shortcut of the item form.
// Generated with Claude Code

import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/providers/media_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/data/repositories/item_repository_impl.dart';
import 'package:flutins/domain/entities/app_settings.dart';
import 'package:flutins/presentation/item_form/item_form_screen.dart';
import 'package:flutins/presentation/item_form/services/media_picker_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_media_picker_service.dart';
import '../../helpers/fake_media_store.dart';
import '../../helpers/item_factory.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/test_database.dart';

const String _open = 'open';

// RQ-NFR-007 / DEC-DET-008
void main() {
  late AppDatabase db;

  Future<void> pumpForm(WidgetTester tester, {String? itemId}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          mediaStoreProvider.overrideWithValue(FakeMediaStore()),
          mediaPickerServiceProvider.overrideWithValue(
            FakeMediaPickerService(),
          ),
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
                    builder: (_) => ItemFormScreen(itemId: itemId),
                  ),
                ),
                child: const Text(_open),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text(_open));
    await tester.pumpAndSettle();
  }

  Future<void> pressCtrlS(WidgetTester tester) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  }

  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  group('RQ-NFR-007 Ctrl+S on the item form', () {
    testWidgets('Given the item form with a valid name, When Ctrl+S is '
        'pressed, Then the item is saved and the form closes', (tester) async {
      await pumpForm(tester);
      await tester.enterText(
        find.widgetWithText(TextField, 'Name *'),
        'Camera',
      );
      await tester.pump();

      await pressCtrlS(tester);

      expect(find.byType(ItemFormScreen), findsNothing);
      final items = await ItemRepositoryImpl(db).watchItems().first;
      expect(items.map((i) => i.name), ['Camera']);
      await unmount(tester);
    });

    testWidgets('Given an empty item form, When Ctrl+S is pressed, Then '
        'nothing is saved and the errors are shown as with Save', (
      tester,
    ) async {
      await pumpForm(tester);

      await pressCtrlS(tester);

      expect(find.byType(ItemFormScreen), findsOneWidget);
      expect(find.text('Name is required.'), findsOneWidget);
      expect(await ItemRepositoryImpl(db).watchItems().first, isEmpty);
      await unmount(tester);
    });

    testWidgets('Given the edit form of an item with no field focused, When '
        'Ctrl+S is pressed, Then the item is saved and the form closes', (
      tester,
    ) async {
      await ItemRepositoryImpl(
        db,
      ).saveItem(makeItem(id: 'drill', name: 'Drill'));
      await pumpForm(tester, itemId: 'drill');

      await pressCtrlS(tester);

      expect(find.byType(ItemFormScreen), findsNothing);
      final saved = await ItemRepositoryImpl(db).getItemById('drill');
      expect(saved!.updatedAt.isAfter(testDate), isTrue);
      await unmount(tester);
    });

    // RQ-OBJ-022 / RQ-OBJ-009 / DEC-OBJ-012 (TASK-NFR-015): the edit form of
    // a deleted item must not re-create it.
    testWidgets('Given the edit form of an item deleted meanwhile, When it is '
        'saved, Then the item is not re-created, a message is shown and the '
        'form closes', (tester) async {
      final repo = ItemRepositoryImpl(db);
      await repo.saveItem(makeItem(id: 'drill', name: 'Drill'));
      await pumpForm(tester, itemId: 'drill');
      await tester.runAsync(() => repo.deleteItems(const ['drill']));

      await pressCtrlS(tester);

      expect(find.byType(ItemFormScreen), findsNothing);
      expect(
        find.text('This item has been deleted. Your changes were not saved.'),
        findsOneWidget,
      );
      expect(await tester.runAsync(() => repo.getItemById('drill')), isNull);
      await unmount(tester);
    });

    // RQ-NFR-007 / RQ-OBJ-005 / DEC-DET-008: a held Ctrl+S repeats the key;
    // the form must save and close once, leaving the screen below it.
    testWidgets('Given the item form with a valid name, When Ctrl+S is held '
        '(key repeat), Then the form closes once and the previous screen '
        'stays shown', (tester) async {
      await pumpForm(tester);
      await tester.enterText(
        find.widgetWithText(TextField, 'Name *'),
        'Camera',
      );
      await tester.pump();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(find.byType(ItemFormScreen), findsNothing);
      expect(find.text(_open), findsOneWidget);
      expect(await ItemRepositoryImpl(db).watchItems().first, hasLength(1));
      await unmount(tester);
    });
  });
}
