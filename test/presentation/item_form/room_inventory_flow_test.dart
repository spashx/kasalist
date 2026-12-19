// RQ-INV-001 / RQ-INV-002 / RQ-INV-003 / DEC-INV-002 / DEC-INV-003 / DEC-INV-004
// Widget tests of the guided room inventory flow on the item form: room
// pre-fill, "Save and next" chaining, summary and return to the main screen.
// Generated with Claude Code

import 'dart:async';

import 'package:flutins/core/router/app_routes.dart';
import 'package:flutins/core/router/router.dart';
import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/providers/media_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/data/repositories/item_repository_impl.dart';
import 'package:flutins/domain/entities/app_settings.dart';
import 'package:flutins/l10n/generated/app_localizations.dart';
import 'package:flutins/presentation/item_form/item_form_screen.dart';
import 'package:flutins/presentation/item_form/services/media_picker_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/fake_media_picker_service.dart';
import '../../helpers/fake_media_store.dart';
import '../../helpers/test_database.dart';

const String _homeText = 'home-screen';
const String _kitchen = 'Kitchen';
const String _nameLabel = 'Name *';
const String _priceLabel = 'Purchase price';
const String _saveAndNext = 'Save and next';
const String _finish = 'Finish';

// RQ-INV-001 / RQ-INV-002 / RQ-INV-003
void main() {
  late AppDatabase db;

  /// Pumps a router whose inventory route is the application's own route
  /// (DEC-INV-002), then opens [location] from a placeholder home screen.
  Future<void> pumpAt(WidgetTester tester, String location) async {
    tester.view.physicalSize = const Size(412, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final appRoutes = appRouter.configuration.routes.whereType<GoRoute>();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (_, _) => const Scaffold(body: Text(_homeText)),
        ),
        appRoutes.firstWhere((r) => r.path == AppRoutes.itemCreate),
        appRoutes.firstWhere((r) => r.path == AppRoutes.roomInventory),
      ],
    );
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
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
        ),
      ),
    );
    await tester.pumpAndSettle();
    unawaited(router.push<void>(location));
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> typeName(WidgetTester tester, String name) async {
    await tester.enterText(find.widgetWithText(TextField, _nameLabel), name);
    await tester.pump();
  }

  Future<void> saveAndNext(WidgetTester tester, String name) async {
    await typeName(tester, name);
    await tester.tap(find.text(_saveAndNext));
    await tester.pumpAndSettle();
  }

  String roomFieldText(WidgetTester tester) => tester
      .widget<TextField>(find.widgetWithText(TextField, 'Room / location'))
      .controller!
      .text;

  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  group('RQ-INV-001 inventory start', () {
    testWidgets('Given a room inventory of "Kitchen" started, When the form '
        'opens, Then the room "Kitchen" is pre-filled', (tester) async {
      await pumpAt(tester, AppRoutes.roomInventoryOf(_kitchen));

      expect(find.byType(ItemFormScreen), findsOneWidget);
      expect(find.text('Inventory: Kitchen'), findsOneWidget);
      expect(roomFieldText(tester), _kitchen);
      expect(find.text(_saveAndNext), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('Given the normal create route, When the form opens, Then no '
        'inventory control is shown and the room is empty', (tester) async {
      await pumpAt(tester, AppRoutes.itemCreate);

      expect(find.text(_saveAndNext), findsNothing);
      expect(find.text(_finish), findsNothing);
      expect(roomFieldText(tester), isEmpty);
      await unmount(tester);
    });

    testWidgets('Given a room text with a slash and spaces, When the '
        'inventory route opens, Then the room is pre-filled verbatim', (
      tester,
    ) async {
      const room = 'Garage / Atelier';
      await pumpAt(tester, AppRoutes.roomInventoryOf(room));

      expect(roomFieldText(tester), room);
      await unmount(tester);
    });
  });

  group('RQ-INV-002 consecutive capture', () {
    testWidgets('Given a room inventory of "Kitchen" and the name "Kettle", '
        'When "Save and next" is activated, Then "Kettle" is persisted with '
        'the room and a new empty form keeps the room', (tester) async {
      await pumpAt(tester, AppRoutes.roomInventoryOf(_kitchen));

      await saveAndNext(tester, 'Kettle');

      final items = await ItemRepositoryImpl(db).watchItems().first;
      expect(items.map((i) => i.name), ['Kettle']);
      expect(items.single.room, _kitchen);
      expect(find.byType(ItemFormScreen), findsOneWidget);
      expect(
        tester
            .widget<TextField>(find.widgetWithText(TextField, _nameLabel))
            .controller!
            .text,
        isEmpty,
      );
      expect(roomFieldText(tester), _kitchen);
      expect(find.text('Kettle saved'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('Given an inventory form without name, When "Save and next" '
        'is activated, Then nothing is saved and the error is shown', (
      tester,
    ) async {
      await pumpAt(tester, AppRoutes.roomInventoryOf(_kitchen));

      await tester.tap(find.text(_saveAndNext));
      await tester.pumpAndSettle();

      expect(find.text('Name is required.'), findsOneWidget);
      expect(await ItemRepositoryImpl(db).watchItems().first, isEmpty);
      await unmount(tester);
    });
    // RQ-INV-002 / RQ-INV-003 / DEC-INV-001 / DEC-INV-003: a second
    // activation while a save runs must not record the same item twice.
    testWidgets('Given the name "Kettle" typed, When "Save and next" is '
        'activated twice in a row, Then one item is saved and the summary '
        'counts 1 item', (tester) async {
      await pumpAt(tester, AppRoutes.roomInventoryOf(_kitchen));
      await typeName(tester, 'Kettle');

      await tester.tap(find.text(_saveAndNext));
      await tester.tap(find.text(_saveAndNext));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_finish));
      await tester.pumpAndSettle();

      expect(find.text('1 item saved'), findsOneWidget);
      expect(await ItemRepositoryImpl(db).watchItems().first, hasLength(1));
      await unmount(tester);
    });
  });

  group('RQ-INV-003 inventory summary', () {
    testWidgets('Given three items saved with "Save and next" (20 EUR, 30 EUR, '
        'none; all incomplete: no photo), When Finish is activated, Then the '
        'summary shows 3 items, 3 incomplete, 50 EUR, then the main screen', (
      tester,
    ) async {
      await pumpAt(tester, AppRoutes.roomInventoryOf(_kitchen));
      await tester.enterText(find.widgetWithText(TextField, _priceLabel), '20');
      await saveAndNext(tester, 'Kettle');
      await tester.enterText(find.widgetWithText(TextField, _priceLabel), '30');
      await saveAndNext(tester, 'Toaster');
      await saveAndNext(tester, 'Mug');

      await tester.tap(find.text(_finish));
      await tester.pumpAndSettle();

      expect(find.text('Inventory of Kitchen finished'), findsOneWidget);
      expect(find.text('3 items saved'), findsOneWidget);
      expect(find.text('3 incomplete'), findsOneWidget);
      expect(find.text(r'Total value: €50.00'), findsOneWidget);
      final items = await ItemRepositoryImpl(db).watchItems().first;
      expect(items.map((i) => i.room).toSet(), {_kitchen});
      expect(items, hasLength(3));

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text(_homeText), findsOneWidget);
      expect(find.byType(ItemFormScreen), findsNothing);
      await unmount(tester);
    });

    testWidgets('Given one item saved and the name "Lamp" typed, When Save is '
        'activated, Then "Lamp" is saved and the summary counts 2 items', (
      tester,
    ) async {
      await pumpAt(tester, AppRoutes.roomInventoryOf(_kitchen));
      await saveAndNext(tester, 'Kettle');
      await typeName(tester, 'Lamp');

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('2 items saved'), findsOneWidget);
      expect(await ItemRepositoryImpl(db).watchItems().first, hasLength(2));
      await unmount(tester);
    });

    testWidgets(
      'Given unsaved input in the inventory form, When Finish is '
      'activated, Then the discard confirmation is asked before the summary',
      (tester) async {
        await pumpAt(tester, AppRoutes.roomInventoryOf(_kitchen));
        await saveAndNext(tester, 'Kettle');
        await typeName(tester, 'Draft');

        await tester.tap(find.text(_finish));
        await tester.pumpAndSettle();
        expect(find.text('Keep editing'), findsOneWidget);

        await tester.tap(find.text('Keep editing'));
        await tester.pumpAndSettle();
        expect(find.byType(ItemFormScreen), findsOneWidget);
        expect(find.text('Inventory of Kitchen finished'), findsNothing);

        await tester.tap(find.text(_finish));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Discard'));
        await tester.pumpAndSettle();
        expect(find.text('1 item saved'), findsOneWidget);
        expect(await ItemRepositoryImpl(db).watchItems().first, hasLength(1));
        await unmount(tester);
      },
    );

    testWidgets('Given an inventory form without input, When the back button '
        'is used, Then the summary is shown, then the main screen', (
      tester,
    ) async {
      await pumpAt(tester, AppRoutes.roomInventoryOf(_kitchen));

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.text('No item saved'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text(_homeText), findsOneWidget);
      await unmount(tester);
    });
  });
}
