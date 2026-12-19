// RQ-DET-007 / RQ-NFR-007 / DEC-DET-004 / DEC-DET-005 / DEC-DET-006 / DEC-DET-007 / DEC-DET-008
// Tests of adjacent item navigation and of the detail keyboard shortcuts.
// Generated with Claude Code

import 'dart:async';

import 'package:flutins/data/providers/media_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/domain/entities/app_settings.dart';
import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/entities/tag.dart';
import 'package:flutins/domain/repositories/item_repository.dart';
import 'package:flutins/l10n/generated/app_localizations.dart';
import 'package:flutins/presentation/home/displayed_items_provider.dart';
import 'package:flutins/presentation/home/tag_list_provider.dart';
import 'package:flutins/presentation/item_detail/adjacent_items_provider.dart';
import 'package:flutins/presentation/item_detail/item_detail_pane.dart';
import 'package:flutins/presentation/item_detail/item_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/fake_media_store.dart';
import '../../helpers/item_factory.dart';
import '../../helpers/pump_app.dart';

const String _listScreen = 'LIST-SCREEN';
const String _editPrefix = 'EDIT ';
const Offset _swipeLeft = Offset(-300, 0);
const Offset _swipeRight = Offset(300, 0);
const double _flingSpeed = 1000;
const Size _phone = Size(412, 915);

final Item _camera = makeItem(id: 'camera', name: 'Camera');
final Item _drill = makeItem(id: 'drill', name: 'Drill');
final Item _lamp = makeItem(id: 'lamp', name: 'Lamp');
final List<Item> _displayed = [_camera, _drill, _lamp];

// RQ-DET-007 / RQ-NFR-007
class _Repo implements ItemRepository {
  _Repo(List<Item> items) : byId = {for (final i in items) i.id: i};
  final Map<String, Item> byId;
  final List<Item> saved = [];

  // RQ-DET-007 / RQ-NFR-007
  @override
  Stream<List<Item>> watchItems() => Stream.value(byId.values.toList());
  // RQ-DET-007 / RQ-NFR-007
  @override
  Stream<Item?> watchItem(String id) => Stream.value(byId[id]);
  // RQ-DET-007 / RQ-NFR-007
  @override
  Future<Item?> getItemById(String id) async => byId[id];
  // RQ-DET-007 / RQ-NFR-007
  @override
  Future<void> saveItem(Item item) async {
    saved.add(item);
    byId[item.id] = item;
  }

  // RQ-DET-007 / RQ-NFR-007
  @override
  Future<void> deleteItems(List<String> ids) async {}
}

// RQ-DET-007 / RQ-NFR-007
List<Override> _overrides(_Repo repo) => [
  itemRepositoryProvider.overrideWithValue(repo),
  mediaStoreProvider.overrideWithValue(FakeMediaStore()),
  appSettingsProvider.overrideWith((ref) => Stream.value(AppSettings.defaults)),
  tagListProvider.overrideWith((ref) => Stream.value(const <Tag>[])),
  displayedItemsProvider.overrideWith((ref) => AsyncData(_displayed)),
];

// RQ-DET-007 / RQ-NFR-007
Future<void> _pressWith(
  WidgetTester tester,
  LogicalKeyboardKey modifier,
  LogicalKeyboardKey key,
) async {
  await tester.sendKeyDownEvent(modifier);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(modifier);
  await tester.pumpAndSettle();
}

// RQ-DET-007 / RQ-NFR-007
void main() {
  late _Repo repo;
  late GoRouter router;

  /// Narrow layout: list route with the detail of [id] pushed on top.
  Future<void> pumpScreen(WidgetTester tester, String id) async {
    tester.view.physicalSize = _phone;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    repo = _Repo(_displayed);
    router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text(_listScreen)),
        ),
        GoRoute(
          path: '/item/:id',
          builder: (_, state) =>
              ItemDetailScreen(itemId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/item/:id/edit',
          builder: (_, state) =>
              Scaffold(body: Text('$_editPrefix${state.pathParameters['id']}')),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: _overrides(repo),
        child: MaterialApp.router(
          locale: testLocale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    unawaited(router.push('/item/$id'));
    await tester.pumpAndSettle();
  }

  Finder titleText(String name) =>
      find.descendant(of: find.byType(AppBar), matching: find.text(name));

  IconButton button(WidgetTester tester, String tooltip) => tester
      .widget<IconButton>(find.widgetWithIcon(IconButton, _iconOf(tooltip)));

  group('RQ-DET-007 neighbours of an item (DEC-DET-004)', () {
    test('Given "Camera", "Drill", "Lamp", When the neighbours of "Drill" '
        'are computed, Then they are "Camera" and "Lamp"', () {
      final adjacent = adjacentItemsOf(_displayed, 'drill');
      expect(adjacent.previousId, 'camera');
      expect(adjacent.nextId, 'lamp');
    });

    test('Given the list ends, When the neighbours are computed, Then the '
        'missing side is null', () {
      expect(adjacentItemsOf(_displayed, 'camera').previousId, isNull);
      expect(adjacentItemsOf(_displayed, 'lamp').nextId, isNull);
    });

    test('Given an item not displayed, When the neighbours are computed, '
        'Then both are null', () {
      final adjacent = adjacentItemsOf(_displayed, 'unknown');
      expect(adjacent.previousId, isNull);
      expect(adjacent.nextId, isNull);
      expect(adjacent.isEmpty, isTrue);
    });
  });

  group('RQ-DET-007 narrow detail screen (DEC-DET-005 / DEC-DET-006 / '
      'DEC-DET-007)', () {
    testWidgets('Given the detail of "Drill", When next is activated, Then '
        'the detail of "Lamp" is displayed and next is disabled', (
      tester,
    ) async {
      await pumpScreen(tester, 'drill');

      await tester.tap(find.byTooltip('Next item'));
      await tester.pumpAndSettle();

      expect(titleText('Lamp'), findsOneWidget);
      expect(button(tester, 'Next item').onPressed, isNull);
      expect(button(tester, 'Previous item').onPressed, isNotNull);
    });

    testWidgets('Given the detail of "Lamp", When swiping towards the '
        'previous item twice, Then "Camera" is displayed, previous is '
        'disabled and Back returns to the list', (tester) async {
      await pumpScreen(tester, 'lamp');

      await tester.fling(find.byType(ListView).first, _swipeRight, _flingSpeed);
      await tester.pumpAndSettle();
      expect(titleText('Drill'), findsOneWidget);
      await tester.fling(find.byType(ListView).first, _swipeRight, _flingSpeed);
      await tester.pumpAndSettle();

      expect(titleText('Camera'), findsOneWidget);
      expect(button(tester, 'Previous item').onPressed, isNull);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text(_listScreen), findsOneWidget);
    });

    testWidgets('Given the detail of "Camera", When swiping towards the next '
        'item, Then "Drill" is displayed', (tester) async {
      await pumpScreen(tester, 'camera');

      await tester.fling(find.byType(ListView).first, _swipeLeft, _flingSpeed);
      await tester.pumpAndSettle();

      expect(titleText('Drill'), findsOneWidget);
    });
  });

  group('RQ-NFR-007 detail shortcuts on the narrow screen (DEC-DET-008)', () {
    testWidgets('Given the detail of "Drill", When Alt+Right then Alt+Left '
        'are pressed, Then "Lamp" then "Drill" are displayed', (tester) async {
      await pumpScreen(tester, 'drill');

      await _pressWith(
        tester,
        LogicalKeyboardKey.altLeft,
        LogicalKeyboardKey.arrowRight,
      );
      expect(titleText('Lamp'), findsOneWidget);
      await _pressWith(
        tester,
        LogicalKeyboardKey.altLeft,
        LogicalKeyboardKey.arrowLeft,
      );
      expect(titleText('Drill'), findsOneWidget);
    });

    testWidgets('Given the detail of "Drill", When Ctrl+E is pressed, Then '
        'the edit form of "Drill" opens', (tester) async {
      await pumpScreen(tester, 'drill');

      await _pressWith(
        tester,
        LogicalKeyboardKey.controlLeft,
        LogicalKeyboardKey.keyE,
      );

      expect(find.text('${_editPrefix}drill'), findsOneWidget);
    });

    testWidgets('Given the detail of "Drill", When Ctrl+D is pressed, Then a '
        'copy of "Drill" is created and its edit form opens', (tester) async {
      await pumpScreen(tester, 'drill');

      await _pressWith(
        tester,
        LogicalKeyboardKey.controlLeft,
        LogicalKeyboardKey.keyD,
      );

      expect(repo.saved, hasLength(1));
      expect(repo.saved.single.name, 'Drill (copy)');
      expect(find.text('$_editPrefix${repo.saved.single.id}'), findsOneWidget);
    });

    testWidgets('Given the detail of "Lamp", When Alt+Right is pressed at the '
        'end of the list, Then "Lamp" stays displayed', (tester) async {
      await pumpScreen(tester, 'lamp');

      await _pressWith(
        tester,
        LogicalKeyboardKey.altLeft,
        LogicalKeyboardKey.arrowRight,
      );

      expect(titleText('Lamp'), findsOneWidget);
    });
  });

  group('RQ-DET-007 wide pane (DEC-DET-005 / DEC-DET-006)', () {
    testWidgets('Given the pane of "Drill" with actions, When previous and '
        'next are activated, Then the host is asked for "Camera" and "Lamp"', (
      tester,
    ) async {
      repo = _Repo(_displayed);
      final requested = <String>[];
      await tester.pumpWidget(
        ProviderScope(
          overrides: _overrides(repo),
          child: localizedApp(
            Scaffold(
              body: ItemDetailPane(
                itemId: 'drill',
                showActions: true,
                onNavigate: requested.add,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Previous item'));
      await tester.tap(find.byTooltip('Next item'));
      await tester.pumpAndSettle();

      expect(requested, ['camera', 'lamp']);
    });

    testWidgets('Given the pane without a navigation host, When shown, Then '
        'no previous or next control is displayed', (tester) async {
      repo = _Repo(_displayed);
      await tester.pumpWidget(
        ProviderScope(
          overrides: _overrides(repo),
          child: localizedApp(
            const Scaffold(
              body: ItemDetailPane(itemId: 'drill', showActions: true),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byTooltip('Next item'), findsNothing);
    });
  });
}

// RQ-DET-007
IconData _iconOf(String tooltip) =>
    tooltip == 'Next item' ? Icons.chevron_right : Icons.chevron_left;
