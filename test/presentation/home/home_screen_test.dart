// RQ-SCR-002 / RQ-SCR-005 / RQ-SCR-006 / RQ-SCR-007 / RQ-SCR-008 / RQ-SCR-009 / RQ-DET-006 / RQ-SEL-005 / RQ-OBJ-011
// RQ-SEL-001 / RQ-SEL-003 / RQ-SEL-004 / RQ-NFR-003 / RQ-NFR-004 / RQ-BCK-004
// RQ-OBJ-020 / DEC-SCR-005 / DEC-SCR-007 / DEC-SCR-011
// RQ-OBJ-021 / RQ-OBJ-022 / DEC-OBJ-011 / DEC-OBJ-012 / DEC-OBJ-013 / DEC-OBJ-014
// RQ-SCR-013 / RQ-SCR-014 / RQ-EXP-009 / DEC-SCR-013 / DEC-SCR-017 / DEC-SCR-018
// RQ-DET-007 / RQ-NFR-007 / DEC-DET-005 / DEC-DET-006 / DEC-DET-008
// RQ-INV-001 / DEC-INV-005
// Widget tests of the v2 home screen.
// Generated with Claude Code

import 'dart:async';

import 'package:flutins/core/router/app_routes.dart';
import 'package:flutins/data/providers/media_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/domain/entities/app_settings.dart';
import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/entities/tag.dart';
import 'package:flutins/domain/repositories/item_repository.dart';
import 'package:flutins/domain/repositories/settings_repository.dart';
import 'package:flutins/domain/usecases/delete_items_use_case.dart';
import 'package:flutins/domain/value_objects/money.dart';
import 'package:flutins/l10n/generated/app_localizations.dart';
import 'package:flutins/presentation/backup/backup_reminder_provider.dart';
import 'package:flutins/presentation/common/incomplete_badge.dart';
import 'package:flutins/presentation/home/home_screen.dart';
import 'package:flutins/presentation/home/selected_item_provider.dart';
import 'package:flutins/presentation/home/widgets/item_collection_view.dart';
import 'package:flutins/presentation/home/widgets/item_grid_card.dart';
import 'package:flutins/presentation/home/tag_list_provider.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/fake_media_store.dart';
import '../../helpers/item_factory.dart';

const String _newScreen = 'NEW-SCREEN';
const String _detailScreen = 'DETAIL-SCREEN';
const String _inventoryScreen = 'INVENTORY-SCREEN:';

// RQ-SCR-002 / RQ-SCR-005 / RQ-SCR-006 / RQ-SCR-007 / RQ-SCR-008 / RQ-SCR-009
// RQ-SEL-001 / RQ-SEL-003 / RQ-SEL-004 / RQ-NFR-003 / RQ-NFR-004 / RQ-BCK-004
// RQ-OBJ-020
class _FakeItemRepo implements ItemRepository {
  _FakeItemRepo(this.items);
  final List<Item> items;
  final List<List<String>> deleted = [];

  /// When set, [deleteItems] throws it -- RQ-OBJ-022 / DEC-OBJ-012.
  Object? deleteFailure;

  // RQ-SCR-002 / RQ-SCR-005 / RQ-SCR-006 / RQ-SCR-007 / RQ-SCR-008 / RQ-SCR-009
  // RQ-SEL-001 / RQ-SEL-003 / RQ-SEL-004 / RQ-NFR-003 / RQ-NFR-004 / RQ-BCK-004
  // RQ-OBJ-020
  @override
  Stream<List<Item>> watchItems() => Stream.value(items);

  // RQ-SCR-002 / RQ-SCR-005 / RQ-SCR-006 / RQ-SCR-007 / RQ-SCR-008 / RQ-SCR-009
  // RQ-SEL-001 / RQ-SEL-003 / RQ-SEL-004 / RQ-NFR-003 / RQ-NFR-004 / RQ-BCK-004
  // RQ-OBJ-020
  @override
  Stream<Item?> watchItem(String id) =>
      Stream.value(items.where((i) => i.id == id).firstOrNull);

  // RQ-SCR-002 / RQ-SCR-005 / RQ-SCR-006 / RQ-SCR-007 / RQ-SCR-008 / RQ-SCR-009
  // RQ-SEL-001 / RQ-SEL-003 / RQ-SEL-004 / RQ-NFR-003 / RQ-NFR-004 / RQ-BCK-004
  // RQ-OBJ-020
  @override
  Future<void> deleteItems(List<String> ids) async {
    // RQ-OBJ-022 / DEC-OBJ-012: simulated storage failure.
    final error = deleteFailure;
    if (error != null) throw error;
    deleted.add(ids);
  }

  // RQ-SCR-002 / RQ-SCR-005 / RQ-SCR-006 / RQ-SCR-007 / RQ-SCR-008 / RQ-SCR-009
  // RQ-SEL-001 / RQ-SEL-003 / RQ-SEL-004 / RQ-NFR-003 / RQ-NFR-004 / RQ-BCK-004
  // RQ-OBJ-020
  @override
  Future<Item?> getItemById(String id) async => null;

  // RQ-SCR-002 / RQ-SCR-005 / RQ-SCR-006 / RQ-SCR-007 / RQ-SCR-008 / RQ-SCR-009
  // RQ-SEL-001 / RQ-SEL-003 / RQ-SEL-004 / RQ-NFR-003 / RQ-NFR-004 / RQ-BCK-004
  // RQ-OBJ-020
  @override
  Future<void> saveItem(Item item) async {}
}

// RQ-SCR-002 / RQ-SCR-005 / RQ-SCR-006 / RQ-SCR-007 / RQ-SCR-008 / RQ-SCR-009
// RQ-SEL-001 / RQ-SEL-003 / RQ-SEL-004 / RQ-NFR-003 / RQ-NFR-004 / RQ-BCK-004
// RQ-OBJ-020
class _FakeSettingsRepo implements SettingsRepository {
  AppSettings current = const AppSettings();
  final StreamController<AppSettings> _changes = StreamController.broadcast();

  // RQ-SCR-002 / RQ-SCR-005 / RQ-SCR-006 / RQ-SCR-007 / RQ-SCR-008 / RQ-SCR-009
  // RQ-SEL-001 / RQ-SEL-003 / RQ-SEL-004 / RQ-NFR-003 / RQ-NFR-004 / RQ-BCK-004
  // RQ-OBJ-020
  @override
  Stream<AppSettings> watch() async* {
    yield current;
    yield* _changes.stream;
  }

  // RQ-SCR-002 / RQ-SCR-005 / RQ-SCR-006 / RQ-SCR-007 / RQ-SCR-008 / RQ-SCR-009
  // RQ-SEL-001 / RQ-SEL-003 / RQ-SEL-004 / RQ-NFR-003 / RQ-NFR-004 / RQ-BCK-004
  // RQ-OBJ-020
  @override
  Future<AppSettings> load() async => current;

  // RQ-SCR-002 / RQ-SCR-005 / RQ-SCR-006 / RQ-SCR-007 / RQ-SCR-008 / RQ-SCR-009
  // RQ-SEL-001 / RQ-SEL-003 / RQ-SEL-004 / RQ-NFR-003 / RQ-NFR-004 / RQ-BCK-004
  // RQ-OBJ-020
  @override
  Future<void> save(AppSettings settings) async {
    current = settings;
    _changes.add(settings);
  }
}

final Item _laptop = makeItem(
  id: 'a',
  name: 'Laptop',
  room: 'Office',
  replacementValue: const Money(100000),
);
final Item _sofa = makeItem(
  id: 'b',
  name: 'Sofa',
  category: 'Furniture',
  room: 'Living',
  purchasePrice: const Money(50000),
);
final Item _lamp = makeItem(
  id: 'c',
  name: 'Lamp',
  category: 'Furniture',
  room: 'Office',
).copyWith(warrantyEndDate: DateTime(2020));

/// Window tall enough for the three items below the filter chips, which wrap
/// on two rows since the dossier chip was added (RQ-SCR-013 / DEC-SCR-013).
const Size _tallWindow = Size(600, 1100);

/// Scroll step used to reach items below the dossier dashboard (DEC-DOS-002).
const double _scrollStep = 200;

// RQ-SCR-002 / RQ-SCR-005 / RQ-SCR-006 / RQ-SCR-007 / RQ-SCR-008 / RQ-SCR-009
// RQ-SEL-001 / RQ-SEL-003 / RQ-SEL-004 / RQ-NFR-003 / RQ-NFR-004 / RQ-BCK-004
// RQ-OBJ-020
void main() {
  late _FakeItemRepo repo;
  late _FakeSettingsRepo settings;

  Future<void> pump(
    WidgetTester tester,
    List<Item> items, {
    bool backupDue = false,
    Size size = const Size(600, 900),
  }) async {
    repo = _FakeItemRepo(items);
    settings = _FakeSettingsRepo();
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
        GoRoute(
          path: '/item/new',
          builder: (_, _) => const Scaffold(body: Text(_newScreen)),
        ),
        GoRoute(
          path: '/item/:id',
          builder: (_, _) => const Scaffold(body: Text(_detailScreen)),
        ),
        // RQ-INV-001 / DEC-INV-005
        GoRoute(
          path: AppRoutes.roomInventory,
          builder: (_, state) => Scaffold(
            body: Text(
              '$_inventoryScreen'
              '${state.uri.queryParameters[AppRoutes.roomParam]}',
            ),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          itemRepositoryProvider.overrideWithValue(repo),
          settingsRepositoryProvider.overrideWithValue(settings),
          mediaStoreProvider.overrideWithValue(FakeMediaStore()),
          tagListProvider.overrideWith((ref) => Stream.value(const <Tag>[])),
          backupReminderDueProvider.overrideWithValue(backupDue),
        ],
        child: MaterialApp.router(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  group('RQ-SCR-009 empty state', () {
    testWidgets('Given no item, When shown, Then the empty view and its '
        'action are displayed', (tester) async {
      await pump(tester, []);
      expect(find.text('Your inventory is empty'), findsOneWidget);
      expect(find.text('Add my first item'), findsOneWidget);
      await tester.tap(find.text('Add my first item'));
      await tester.pumpAndSettle();
      expect(find.text(_newScreen), findsOneWidget);
    });
  });

  group('RQ-SCR-001 / RQ-OBJ-020 / RQ-SCR-006 list', () {
    testWidgets('Given items, When shown, Then values, subtitle, badge and '
        'summary are displayed', (tester) async {
      await pump(tester, [_laptop, _sofa, _lamp]);
      expect(find.text(r'€1,000.00'), findsWidgets);
      expect(find.text('Electronics · Office'), findsOneWidget);
      expect(find.text('Warranty expired'), findsOneWidget);
      // v3.0 (RQ-SCR-006 amended, RQ-DOS-002): without search or filter the
      // dossier dashboard shows the item count and the total value.
      expect(find.textContaining('of 3 items justified'), findsOneWidget);
      expect(find.text(r'€1,500.00'), findsOneWidget);
    });
  });

  group('RQ-SCR-008 layout', () {
    testWidgets('Given the list, When the grid toggle is tapped, Then the '
        'grid is shown and the choice is persisted', (tester) async {
      await pump(tester, [_laptop, _sofa]);
      expect(find.byType(ItemGridCard), findsNothing);
      await tester.tap(find.byTooltip('Grid view'));
      await tester.pumpAndSettle();
      expect(settings.current.listLayout, ListLayout.grid);
      expect(find.byType(ItemGridCard), findsWidgets);
      expect(find.text('Laptop'), findsOneWidget);
    });
  });

  group('RQ-SCR-002 / RQ-SCR-005 sort', () {
    testWidgets('Given the default sort, When Category is chosen, Then the '
        'order changes and is persisted', (tester) async {
      await pump(tester, [_laptop, _sofa, _lamp], size: _tallWindow);
      expect(top(tester, 'Lamp'), lessThan(top(tester, 'Laptop')));
      await tester.tap(find.byTooltip('Sort'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(CheckedPopupMenuItem<Object>, 'Category'),
      );
      await tester.pumpAndSettle();
      expect(top(tester, 'Laptop'), lessThan(top(tester, 'Lamp')));
      expect(settings.current.sortOption.field.name, 'category');

      await tester.tap(find.byTooltip('Sort'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ascending'));
      await tester.pumpAndSettle();
      expect(top(tester, 'Sofa'), lessThan(top(tester, 'Laptop')));
    });
  });

  group('RQ-SCR-007 filters', () {
    testWidgets('Given a category filter, When chosen, Then the list and the '
        'summary narrow and can be cleared', (tester) async {
      await pump(tester, [_laptop, _sofa, _lamp], size: _tallWindow);
      await tester.tap(find.widgetWithText(FilterChip, 'Category'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Electronics').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Sofa'), findsNothing);
      expect(find.text('Laptop'), findsOneWidget);
      expect(find.text('Category (1)'), findsOneWidget);
      expect(find.textContaining('1 item'), findsOneWidget);
      expect(find.textContaining(r'total €1,000.00'), findsOneWidget);

      await tester.tap(find.text('Clear filters'));
      await tester.pumpAndSettle();
      expect(find.text('Sofa'), findsOneWidget);
    });

    // RQ-SCR-007 / RQ-OBJ-021: an incomplete item without category must not
    // add a blank option to the category filter.
    testWidgets('Given an item without category, When the Category filter '
        'opens, Then only the filled categories are offered', (tester) async {
      final drill = makeItem(id: 'd', name: 'Drill', category: '');
      await pump(tester, [_laptop, _sofa, drill], size: _tallWindow);
      await tester.tap(find.widgetWithText(FilterChip, 'Category'));
      await tester.pumpAndSettle();

      expect(find.byType(CheckboxListTile), findsNWidgets(2));
    });

    testWidgets('Given filters hiding everything, When shown, Then the no '
        'results state offers to clear', (tester) async {
      await pump(tester, [_laptop]);
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No items match your search or filters.'), findsOne);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Clear filters'));
      await tester.pumpAndSettle();
      expect(find.text('Laptop'), findsOneWidget);
    });
  });

  // RQ-SCR-013 / DEC-SCR-013
  group('RQ-SCR-013 dossier status filter', () {
    testWidgets('Given items with and without value, When "Without value" '
        'is chosen in the dossier chip, Then only the item without value is '
        'displayed', (tester) async {
      await pump(tester, [_laptop, _sofa, _lamp]);
      await tester.tap(find.widgetWithText(FilterChip, 'Dossier'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Without value').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(find.text('Lamp'), findsOneWidget);
      expect(find.text('Laptop'), findsNothing);
      expect(find.text('Sofa'), findsNothing);
      expect(find.text('Dossier (1)'), findsOneWidget);
    });
  });

  // RQ-SCR-014 / DEC-SCR-017
  group('RQ-SCR-014 saved searches', () {
    Future<void> openSheet(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Saved searches'));
      await tester.pumpAndSettle();
    }

    testWidgets('Given the search "so", When saved as "Seats", cleared, then '
        'applied and finally deleted, Then the view is restored and the '
        'entry disappears', (tester) async {
      await pump(tester, [_laptop, _sofa, _lamp]);
      await openSheet(tester);
      final saveTile = find.widgetWithText(ListTile, 'Save current view');
      expect(tester.widget<ListTile>(saveTile).enabled, isFalse);
      await tester.tapAt(const Offset(1, 1));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'so');
      await tester.pumpAndSettle();
      await openSheet(tester);
      await tester.tap(find.text('Save current view'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Seats');
      await tester.pump();
      await tester.tap(find.widgetWithText(TextButton, 'Save'));
      await tester.pumpAndSettle();
      expect(settings.current.savedSearches.single.query, 'so');

      await tester.enterText(find.byType(TextField), '');
      await tester.pumpAndSettle();
      expect(find.text('Laptop'), findsOneWidget);

      await openSheet(tester);
      await tester.tap(find.text('Seats'));
      await tester.pumpAndSettle();
      expect(find.text('Laptop'), findsNothing);
      expect(find.text('Sofa'), findsOneWidget);

      await openSheet(tester);
      await tester.tap(find.byTooltip('Delete saved search'));
      await tester.pumpAndSettle();
      expect(find.text('Seats'), findsNothing);
      expect(settings.current.savedSearches, isEmpty);
    });
  });

  // RQ-EXP-009 / DEC-SCR-018
  group('RQ-EXP-009 displayed items export', () {
    testWidgets('Given a category filter displaying two of three items, When '
        '"Export displayed items" is chosen, Then the export flow starts with '
        'these two items', (tester) async {
      await pump(tester, [_laptop, _sofa, _lamp]);
      await tester.tap(find.widgetWithText(FilterChip, 'Category'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Furniture').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Show menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Export displayed items'));
      await tester.pumpAndSettle();

      expect(find.text('Export 2 items'), findsOneWidget);
    });

    testWidgets('Given no displayed item, When the menu is opened, Then the '
        'export of the displayed items is unavailable', (tester) async {
      await pump(tester, [_laptop]);
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Show menu'));
      await tester.pumpAndSettle();
      final tile = find.widgetWithText(ListTile, 'Export displayed items');
      expect(tester.widget<ListTile>(tile).enabled, isFalse);
      await tester.tap(tile, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.textContaining('Export 1 item'), findsNothing);
    });
  });

  // RQ-INV-001 / DEC-INV-005
  group('RQ-INV-001 room inventory from the overflow menu', () {
    testWidgets('Given rooms "Living" and "Office", When "Inventory a room" is '
        'chosen and "Living" is picked from the suggestions, Then the room '
        'inventory of "Living" opens', (tester) async {
      await pump(tester, [_laptop, _sofa, _lamp]);
      await tester.tap(find.byTooltip('Show menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Inventory a room'));
      await tester.pumpAndSettle();

      final field = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      await tester.tap(field);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ListTile, 'Office'), findsOneWidget);
      await tester.tap(find.widgetWithText(ListTile, 'Living'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();

      expect(find.text('${_inventoryScreen}Living'), findsOneWidget);
    });

    testWidgets('Given the start dialog, When a new room is typed then '
        'cancelled, Then no inventory opens', (tester) async {
      await pump(tester, [_laptop]);
      await tester.tap(find.byTooltip('Show menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Inventory a room'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        'Attic',
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.textContaining(_inventoryScreen), findsNothing);
    });
  });

  group('RQ-BCK-004 backup reminder', () {
    testWidgets('Given a due reminder, When Later is tapped, Then it is '
        'hidden', (tester) async {
      await pump(tester, [_laptop], backupDue: true);
      expect(find.text('No recent backup'), findsOneWidget);
      await tester.tap(find.text('Later'));
      await tester.pumpAndSettle();
      expect(find.text('No recent backup'), findsNothing);
    });

    testWidgets('Given no due reminder, When shown, Then no banner', (
      tester,
    ) async {
      await pump(tester, [_laptop]);
      expect(find.text('No recent backup'), findsNothing);
    });
  });

  group('RQ-SEL-001 / RQ-SEL-003 / RQ-SEL-004 selection', () {
    testWidgets('Given the list, When long-pressing an item, Then selection '
        'mode starts', (tester) async {
      await pump(tester, [_laptop, _sofa]);
      await tester.longPress(find.text('Laptop'));
      await tester.pumpAndSettle();
      expect(find.text('1 selected'), findsOneWidget);
      await tester.tap(find.text('Sofa'));
      await tester.pumpAndSettle();
      expect(find.text('2 selected'), findsOneWidget);
    });

    // RQ-SEL-005: right-click enters selection mode.
    testWidgets('Given the list, When secondary-tapping an item, Then '
        'selection mode starts', (tester) async {
      await pump(tester, [_laptop, _sofa]);
      await tester.tap(find.text('Laptop'), buttons: kSecondaryMouseButton);
      await tester.pumpAndSettle();
      expect(find.text('1 selected'), findsOneWidget);
    });

    testWidgets('Given a filtered list, When selecting all displayed, Then '
        'only displayed items are selected', (tester) async {
      await pump(tester, [_laptop, _sofa, _lamp]);
      await tester.tap(find.widgetWithText(FilterChip, 'Category'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Furniture').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      await tester.longPress(find.text('Sofa'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Select by…'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Select all displayed'));
      await tester.pumpAndSettle();
      expect(find.text('2 selected'), findsOneWidget);
    });

    testWidgets('Given a selection, When Escape is pressed, Then it is '
        'cancelled', (tester) async {
      await pump(tester, [_laptop, _sofa]);
      await tester.longPress(find.text('Laptop'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('1 selected'), findsNothing);
      // RQ-NFR-008: product name KasaList (DEC-NFR-026 / DEC-NFR-029)
      expect(find.text('KasaList'), findsOneWidget);
    });

    // RQ-OBJ-011: deletion runs only after the confirmation dialog.
    testWidgets('Given a selection, When Delete is pressed and confirmed, '
        'Then the items are deleted', (tester) async {
      await pump(tester, [_laptop, _sofa]);
      await tester.longPress(find.text('Laptop'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.delete);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await tester.pumpAndSettle();
      // RQ-OBJ-022 / DEC-OBJ-012: the deletion runs after the undo delay.
      await tester.pump(deletionUndoDelay);
      await tester.pumpAndSettle();
      expect(repo.deleted, [
        ['a'],
      ]);
      expect(find.text('1 selected'), findsNothing);
    });
  });

  group('RQ-OBJ-022 deletion undo', () {
    Future<void> deleteLaptop(WidgetTester tester) async {
      await pump(tester, [_laptop, _sofa]);
      await tester.longPress(find.text('Laptop'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.delete);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await tester.pumpAndSettle();
    }

    // RQ-OBJ-022 / DEC-OBJ-012 / DEC-OBJ-013 / DEC-OBJ-014
    testWidgets('Given "Laptop" deleted after confirmation, When Undo is '
        'activated within the delay, Then "Laptop" is shown again and never '
        'deleted', (tester) async {
      await deleteLaptop(tester);
      expect(find.text('Laptop'), findsNothing);
      expect(find.text('Item deleted'), findsOneWidget);

      await tester.tap(find.widgetWithText(SnackBarAction, 'Undo'));
      await tester.pumpAndSettle();
      expect(find.text('Laptop'), findsOneWidget);

      await tester.pump(deletionUndoDelay);
      await tester.pumpAndSettle();
      expect(repo.deleted, isEmpty);
      expect(find.text('Laptop'), findsOneWidget);
    });

    // RQ-OBJ-022 / DEC-OBJ-012 / DEC-OBJ-014
    testWidgets('Given "Laptop" deleted after confirmation, When the delay '
        'elapses without Undo, Then it is permanently deleted and the snack '
        'bar is gone', (tester) async {
      await deleteLaptop(tester);
      expect(repo.deleted, isEmpty);

      await tester.pump(deletionUndoDelay);
      await tester.pumpAndSettle();
      expect(repo.deleted, [
        ['a'],
      ]);
      expect(find.text('Item deleted'), findsNothing);
    });

    // RQ-OBJ-022 / DEC-OBJ-012 (TASK-NFR-015): a failed deferred delete is
    // reported instead of escaping the timer.
    testWidgets('Given "Laptop" deleted after confirmation and a failing '
        'storage, When the delay elapses, Then "Laptop" is shown again and a '
        'failure message is displayed', (tester) async {
      await deleteLaptop(tester);
      repo.deleteFailure = StateError('disk full');

      await tester.pump(deletionUndoDelay);
      await tester.pumpAndSettle();

      expect(repo.deleted, isEmpty);
      expect(find.text('Laptop'), findsOneWidget);
      expect(find.text('The item could not be deleted'), findsOneWidget);
    });
  });

  group('RQ-OBJ-021 incomplete indicator', () {
    // RQ-OBJ-023: complete = category, main photo, proof document, value.
    final Item complete = makeItem(
      id: 'd',
      name: 'Camera',
      purchasePrice: const Money(1000),
      mediaAttachments: [
        makeAttachment(id: 'm', itemId: 'd', isMainPhoto: true),
        makeAttachment(
          id: 'i',
          itemId: 'd',
          type: MediaType.document,
          documentType: DocumentType.invoice,
        ),
      ],
    );
    final Item drill = makeItem(id: 'e', name: 'Drill', category: '');
    Finder collection() => find
        .descendant(
          of: find.byType(ItemCollectionView),
          matching: find.byType(Scrollable),
        )
        .first;

    // RQ-OBJ-021 / DEC-OBJ-011
    testWidgets('Given a complete and an incomplete item, When the list is '
        'shown, Then only the incomplete item carries the indicator', (
      tester,
    ) async {
      await pump(tester, [complete, drill]);

      final drillTile = find.byKey(const ValueKey('item-tile-e'));
      final cameraTile = find.byKey(const ValueKey('item-tile-d'));
      await tester.scrollUntilVisible(
        drillTile,
        _scrollStep,
        scrollable: collection(),
      );
      expect(
        find.descendant(of: drillTile, matching: find.byType(IncompleteBadge)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: drillTile, matching: find.text('Incomplete')),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        cameraTile,
        -_scrollStep,
        scrollable: collection(),
      );
      expect(
        find.descendant(of: cameraTile, matching: find.text('Incomplete')),
        findsNothing,
      );
    });

    // RQ-OBJ-021 / DEC-OBJ-011
    testWidgets('Given an incomplete item, When the grid is shown, Then its '
        'card carries the indicator icon', (tester) async {
      await pump(tester, [complete, drill]);
      await tester.tap(find.byTooltip('Grid view'));
      await tester.pumpAndSettle();

      final drillCard = find.byKey(const ValueKey('item-card-e'));
      await tester.scrollUntilVisible(
        drillCard,
        _scrollStep,
        scrollable: collection(),
      );
      expect(
        find.descendant(
          of: drillCard,
          matching: find.byIcon(IncompleteBadge.icon),
        ),
        findsOneWidget,
      );
    });
  });

  group('RQ-NFR-004 shortcuts', () {
    testWidgets('Given the home screen, When Ctrl+N is pressed, Then the '
        'creation screen opens', (tester) async {
      await pump(tester, [_laptop]);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(find.text(_newScreen), findsOneWidget);
    });

    testWidgets('Given the home screen, When Ctrl+F is pressed, Then the '
        'search field gets focus', (tester) async {
      await pump(tester, [_laptop]);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.focusNode!.hasFocus, isTrue);
    });
  });

  group('RQ-NFR-003 / DEC-SCR-005 adaptive layout', () {
    testWidgets('Given a wide window, When an item is tapped, Then the '
        'detail pane shows it instead of navigating', (tester) async {
      await pump(tester, [_laptop, _sofa], size: const Size(1280, 800));
      expect(find.text('Select an item to see its details.'), findsOneWidget);
      // v3.0 (DEC-DOS-002): the dossier dashboard now heads the list.
      await tester.scrollUntilVisible(
        find.text('Sofa'),
        _scrollStep,
        scrollable: find
            .descendant(
              of: find.byType(ItemCollectionView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(find.text('Sofa'));
      await tester.pumpAndSettle();
      expect(find.text('Select an item to see its details.'), findsNothing);
      expect(find.text(_detailScreen), findsNothing);
      expect(find.text('Living'), findsWidgets);
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('Given a narrow window, When an item is tapped, Then the '
        'detail route opens', (tester) async {
      await pump(tester, [_laptop]);
      await tester.tap(find.text('Laptop'));
      await tester.pumpAndSettle();
      expect(find.text(_detailScreen), findsOneWidget);
    });
  });

  group('RQ-NFR-004 shortcuts vs text fields (D7)', () {
    testWidgets('Given a selection and the search field focused, When Delete '
        'is typed, Then no delete dialog opens (D7)', (tester) async {
      await pump(tester, [_laptop, _sofa]);
      await tester.longPress(find.text('Laptop'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextField).first);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.delete);
      await tester.pumpAndSettle();

      expect(find.widgetWithText(TextButton, 'Delete'), findsNothing);
      expect(repo.deleted, isEmpty);
      expect(find.text('1 selected'), findsOneWidget);
    });
  });

  group('RQ-DET-007 / RQ-NFR-007 wide detail navigation (DEC-DET-005 / '
      'DEC-DET-006 / DEC-DET-008)', () {
    ProviderContainer containerOf(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(HomeScreen)));

    Future<void> pressAlt(WidgetTester tester, LogicalKeyboardKey key) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(key);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();
    }

    testWidgets('Given the wide pane showing "Laptop" between "Lamp" and '
        '"Sofa", When Alt+Right, previous and Alt+Left are used, Then the '
        'pane shows "Sofa", "Laptop", then "Lamp"', (tester) async {
      await pump(tester, [_laptop, _sofa, _lamp], size: const Size(1280, 800));
      final container = containerOf(tester);
      container.read(selectedItemIdProvider.notifier).select(_laptop.id);
      await tester.pumpAndSettle();

      await pressAlt(tester, LogicalKeyboardKey.arrowRight);
      expect(container.read(selectedItemIdProvider), _sofa.id);
      await tester.tap(find.byTooltip('Previous item'));
      await tester.pumpAndSettle();
      expect(container.read(selectedItemIdProvider), _laptop.id);
      await pressAlt(tester, LogicalKeyboardKey.arrowLeft);
      expect(container.read(selectedItemIdProvider), _lamp.id);
    });

    testWidgets('Given the wide pane and the search field focused, When '
        'Alt+Right is pressed, Then the displayed item does not change', (
      tester,
    ) async {
      await pump(tester, [_laptop, _sofa, _lamp], size: const Size(1280, 800));
      final container = containerOf(tester);
      container.read(selectedItemIdProvider.notifier).select(_laptop.id);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextField).first);
      await tester.pumpAndSettle();

      await pressAlt(tester, LogicalKeyboardKey.arrowRight);

      expect(container.read(selectedItemIdProvider), _laptop.id);
    });
  });
}
