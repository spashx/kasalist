// RQ-NFR-001 / RQ-SCR-001 / RQ-DET-001 / RQ-DET-006 / RQ-SET-001 / RQ-DAT-001
// Release smoke tests (PLAN-NFR-003, TASK-NFR-007): the full application,
// on an in-memory database, through its main flows. Run with `flutter test`
// (no device in the build container, so no integration_test runner).
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/core/router/app_routes.dart';
import 'package:flutins/core/router/router.dart';
import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/repositories/item_repository_impl.dart';
import 'package:flutins/main.dart';
import 'package:flutins/presentation/home/widgets/home_overflow_menu.dart';

import '../helpers/item_factory.dart';
import '../helpers/test_database.dart';

// RQ-NFR-008: product name KasaList (DEC-NFR-026 / DEC-NFR-029)
const String _appName = 'KasaList';
const String _emptyTitle = 'Your inventory is empty';
const String _itemName = 'Smoke laptop';
const String _settings = 'Settings';
const Duration _streamCleanup = Duration(seconds: 1);

/// Narrow (< 840, RQ-DET-006) but tall enough to show the grid below the
/// dossier header.
const Size _narrowTall = Size(600, 2000);

// RQ-NFR-001: launches the whole application on [db].
Future<void> _launch(WidgetTester tester, AppDatabase db) async {
  tester.view.physicalSize = _narrowTall;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: const FlutinsApp(),
    ),
  );
  await tester.pumpAndSettle();
}

// RQ-NFR-001: puts the global router back home (it outlives the widget
// tree) and lets drift's stream cleanup timers run before the test ends.
Future<void> _shutdown(WidgetTester tester) async {
  appRouter.go(AppRoutes.home);
  await tester.pumpAndSettle();
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(_streamCleanup);
}

// RQ-NFR-001 / RQ-SCR-001 / RQ-DET-001 / RQ-DET-006 / RQ-SET-001
void main() {
  late AppDatabase db;

  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  group('Release smoke -- PLAN-NFR-003', () {
    // RQ-NFR-001 / RQ-SCR-001: first launch.
    testWidgets('Given a fresh installation, When the app starts, Then the '
        'empty inventory invites to add a first item', (tester) async {
      await _launch(tester, db);
      expect(find.text(_appName), findsOneWidget);
      expect(find.text(_emptyTitle), findsOneWidget);
      await _shutdown(tester);
    });

    // RQ-SCR-001 / RQ-DET-001 / RQ-DET-006: browse then open an item.
    testWidgets('Given a stored item, When the app starts and the item is '
        'tapped on a narrow window, Then its detail screen opens', (
      tester,
    ) async {
      await ItemRepositoryImpl(db).saveItem(makeItem(name: _itemName));
      await _launch(tester, db);
      expect(find.text(_itemName), findsWidgets);

      await tester.tap(find.text(_itemName).first);
      await tester.pumpAndSettle();

      expect(find.byType(BackButton), findsOneWidget);
      expect(find.text(_itemName), findsWidgets);
      await _shutdown(tester);
    });

    // RQ-SET-001: settings reachable from the home menu.
    testWidgets('Given the home screen, When Settings is chosen in the menu, '
        'Then the settings screen opens', (tester) async {
      await ItemRepositoryImpl(db).saveItem(makeItem(name: _itemName));
      await _launch(tester, db);
      await tester.tap(find.byType(HomeOverflowMenu));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_settings));
      await tester.pumpAndSettle();

      expect(find.byType(BackButton), findsOneWidget);
      expect(find.text(_settings), findsWidgets);
      await _shutdown(tester);
    });
  });
}
