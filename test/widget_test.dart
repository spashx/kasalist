// Widget smoke test -- RQ-NFR-001
// Given the application is launched
// When the home screen renders
// Then the app bar shows the application name

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/main.dart';

import 'helpers/test_database.dart';

// RQ-NFR-001
void main() {
  testWidgets('Home screen renders app bar title -- RQ-NFR-001', (
    WidgetTester tester,
  ) async {
    // D13: the lock overlay stays neutral until settings load, so the app
    // needs a database like in production.
    final db = createTestDatabase();
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const FlutinsApp(),
      ),
    );
    await tester.pumpAndSettle();
    // RQ-NFR-008: product name KasaList (DEC-NFR-026 / DEC-NFR-029)
    expect(find.text('KasaList'), findsOneWidget);
    // Let drift's stream cleanup timers run before the test ends.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
}
