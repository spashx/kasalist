// RQ-OBJ-008 / RQ-TAG-005 / DEC-SCR-012
// Widget tests for TagPicker: alphabetical chips and duplicate rejection in
// the inline create dialog.
// Generated with Claude Code

import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/domain/entities/tag.dart';
import 'package:flutins/presentation/item_form/widgets/tag_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/test_database.dart';

// RQ-OBJ-008 / RQ-TAG-005
void main() {
  group('RQ-TAG-005 -- TagPicker', () {
    late AppDatabase db;
    final created = <Tag>[];

    setUp(created.clear);

    Future<void> unmount(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    }

    Future<void> pumpPicker(WidgetTester tester) async {
      db = createTestDatabase();
      await tester.runAsync(() async {
        await db.tagsDao.upsertTag(
          TagsCompanion.insert(id: 't1', name: 'zebra'),
        );
        await db.tagsDao.upsertTag(
          TagsCompanion.insert(id: 't2', name: 'Apple'),
        );
      });
      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: localizedApp(
            Scaffold(
              body: TagPicker(
                selectedTagIds: const [],
                onToggle: (_, _) {},
                onTagCreated: created.add,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('Given tags, When shown, Then chips are sorted '
        'case-insensitively', (tester) async {
      await pumpPicker(tester);
      expect(
        tester.getTopLeft(find.text('Apple')).dx,
        lessThan(tester.getTopLeft(find.text('zebra')).dx),
      );
      await unmount(tester);
    });

    testWidgets('Given an existing tag, When creating a duplicate, Then the '
        'duplicate error shows and nothing is created', (tester) async {
      await pumpPicker(tester);
      await tester.tap(find.text('New tag…'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), ' ZEBRA ');
      await tester.tap(find.widgetWithText(TextButton, 'Create'));
      await tester.pumpAndSettle();

      expect(find.text('A tag with this name already exists.'), findsOneWidget);
      expect(created, isEmpty);
      await unmount(tester);
    });

    testWidgets('Given the create dialog, When the name is blank, Then the '
        'empty error shows', (tester) async {
      await pumpPicker(tester);
      await tester.tap(find.text('New tag…'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Create'));
      await tester.pumpAndSettle();

      expect(find.text('Tag name cannot be empty.'), findsOneWidget);
      await unmount(tester);
    });
  });
}
