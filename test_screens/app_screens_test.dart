// RQ-NFR-002 / RQ-NFR-003 / RQ-LNG-001
// Captures of the main screens (French, phone and desktop) for visual review.
// Run: flutter test test_screens --update-goldens
// Generated with Claude Code

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/core/router/app_routes.dart';
import 'package:flutins/core/router/router.dart';
import 'package:flutins/main.dart';

import 'screenshot_harness.dart';

Future<void> capture(
  WidgetTester tester, {
  required String name,
  required String location,
  Size size = phoneSize,
  bool withItems = true,
  String languageCode = 'fr',
}) async {
  setSurface(tester, size);
  // Phones use touch: no keyboard focus ring (desktop keeps traditional).
  FocusManager.instance.highlightStrategy = size == phoneSize
      ? FocusHighlightStrategy.alwaysTouch
      : FocusHighlightStrategy.alwaysTraditional;
  final env = await tester.runAsync(
    () => ScreenEnv.create(languageCode: languageCode, withItems: withItems),
  );
  appRouter.go(AppRoutes.home);
  await tester.pumpWidget(
    ProviderScope(overrides: env!.overrides, child: const FlutinsApp()),
  );
  await settle(tester);
  if (location != AppRoutes.home) {
    unawaited(appRouter.push(location));
    await settle(tester);
  }
  await expectLater(
    find.byType(FlutinsApp),
    matchesGoldenFile('captures/$name.png'),
  );
  await tester.pumpWidget(const SizedBox.shrink());
  // The in-memory database is not closed: awaiting drift's close inside
  // the fake-async test zone never completes; the process exits anyway.
}

void main() {
  setUpAll(loadRealFonts);

  testWidgets(
    'home phone',
    (t) => capture(t, name: 'home_phone', location: AppRoutes.home),
  );
  testWidgets(
    'home empty',
    (t) => capture(
      t,
      name: 'home_empty_phone',
      location: AppRoutes.home,
      withItems: false,
    ),
  );
  testWidgets(
    'home desktop',
    (t) => capture(
      t,
      name: 'home_desktop',
      location: AppRoutes.home,
      size: desktopSize,
    ),
  );
  testWidgets(
    'item detail',
    (t) => capture(
      t,
      name: 'item_detail_phone',
      location: AppRoutes.itemDetailOf('item-0'),
    ),
  );
  testWidgets(
    'item edit',
    (t) => capture(
      t,
      name: 'item_edit_phone',
      location: AppRoutes.itemEditOf('item-0'),
    ),
  );
  testWidgets(
    'item new',
    (t) => capture(t, name: 'item_new_phone', location: AppRoutes.itemCreate),
  );
  testWidgets(
    'tags',
    (t) => capture(t, name: 'tags_phone', location: AppRoutes.tagManagement),
  );
  testWidgets(
    'settings',
    (t) => capture(t, name: 'settings_phone', location: AppRoutes.settings),
  );
  testWidgets(
    'backup',
    (t) => capture(t, name: 'backup_phone', location: AppRoutes.backup),
  );
  testWidgets(
    'item detail desktop',
    (t) => capture(
      t,
      name: 'item_detail_desktop',
      location: AppRoutes.itemDetailOf('item-0'),
      size: desktopSize,
    ),
  );
  testWidgets(
    'home english',
    (t) => capture(
      t,
      name: 'home_phone_en',
      location: AppRoutes.home,
      languageCode: 'en',
    ),
  );
  testWidgets(
    'photo viewer',
    (t) => capture(
      t,
      name: 'viewer_phone',
      location: AppRoutes.itemPhotosOf('item-0', 0),
    ),
  );
}
