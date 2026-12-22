// RQ-OBJ-023 / RQ-OBJ-024 / RQ-DET-008 / DEC-OBJ-016 / DEC-DET-010 / RQ-DSN-001
// Captures of the guided item editing (incomplete indicator with count, its
// missing-information panel, edit form opened at a section), French and
// English, for visual review (project rule "Rendered output review").
// Run: flutter test test_screens/guided_editing_screens_test.dart --update-goldens
// Generated with Claude Code

import 'dart:async';

import 'package:flutins/main.dart';
import 'package:flutins/core/router/app_routes.dart';
import 'package:flutins/core/router/router.dart';
import 'package:flutins/presentation/common/incomplete_badge.dart';
import 'package:flutins/presentation/item_form/item_form_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'screenshot_harness.dart';

/// Seeded item without proof document: incomplete, 3 criteria out of 4.
const String _incompleteItemId = 'item-1';

// RQ-OBJ-024 / RQ-DET-008
Future<void> _capture(
  WidgetTester tester, {
  required String name,
  required String location,
  required String languageCode,
  bool openPanel = false,
}) async {
  setSurface(tester, phoneSize);
  FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTouch;
  final env = await tester.runAsync(
    () => ScreenEnv.create(languageCode: languageCode),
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
  if (openPanel) {
    await tester.tap(find.byType(IncompleteBadge).first);
    await settle(tester);
  }
  await expectLater(
    find.byType(FlutinsApp),
    matchesGoldenFile('captures/$name.png'),
  );
  await tester.pumpWidget(const SizedBox.shrink());
}

// RQ-OBJ-023 / RQ-OBJ-024 / RQ-DET-008
void main() {
  setUpAll(loadRealFonts);

  for (final lang in ['fr', 'en']) {
    testWidgets(
      'incomplete detail $lang',
      (t) => _capture(
        t,
        name: 'uxe_detail_incomplete_$lang',
        location: AppRoutes.itemDetailOf(_incompleteItemId),
        languageCode: lang,
      ),
    );
    testWidgets(
      'missing info panel $lang',
      (t) => _capture(
        t,
        name: 'uxe_missing_info_panel_$lang',
        location: AppRoutes.itemDetailOf(_incompleteItemId),
        languageCode: lang,
        openPanel: true,
      ),
    );
    testWidgets(
      'home list $lang',
      (t) => _capture(
        t,
        name: 'uxe_home_badges_$lang',
        location: AppRoutes.home,
        languageCode: lang,
      ),
    );
    testWidgets(
      'edit at documents $lang',
      (t) => _capture(
        t,
        name: 'uxe_edit_documents_$lang',
        location: AppRoutes.itemEditOf(
          _incompleteItemId,
          section: ItemFormSection.documents.name,
        ),
        languageCode: lang,
      ),
    );
  }
}
