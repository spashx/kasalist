// RQ-TAG-001 / RQ-TAG-005 / RQ-TAG-006 / DEC-SCR-012 / RQ-TAG-003
// Widget tests: usage subtitle, alphabetical order, duplicate rejection in
// the create and rename dialogs.
// Generated with Claude Code

import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/repositories/item_repository_impl.dart';
import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/presentation/tag_management/tag_management_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/test_database.dart';

const _duplicateMessage = 'A tag with this name already exists.';
const _renameImpact = 'This tag is used by 1 item.';
const _deleteImpact =
    'Deleting “Apple” will remove it from 1 item. This cannot be undone.';

// RQ-TAG-001 / RQ-TAG-005 / RQ-TAG-006
void main() {
  Future<void> pumpScreen(WidgetTester tester, AppDatabase db) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: localizedApp(const TagManagementScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> seed(WidgetTester tester, AppDatabase db) async {
    await tester.runAsync(() async {
      await db.tagsDao.upsertTag(TagsCompanion.insert(id: 't1', name: 'Apple'));
      await db.tagsDao.upsertTag(TagsCompanion.insert(id: 't2', name: 'zebra'));
      await db.tagsDao.upsertTag(TagsCompanion.insert(id: 't3', name: 'Mango'));
      await ItemRepositoryImpl(db).saveItem(
        Item(
          id: 'i1',
          name: 'Laptop',
          category: 'Electronics',
          acquisitionDate: DateTime.utc(2024, 6),
          tagIds: const ['t1'],
          customProperties: const {},
          mediaAttachments: const [],
          createdAt: DateTime.utc(2024, 6),
          updatedAt: DateTime.utc(2024, 6),
        ),
      );
    });
  }

  group('RQ-TAG-006 / RQ-TAG-001 -- list', () {
    testWidgets('Given tags with usage, When the screen opens, Then tags are '
        'sorted and show their usage subtitle', (tester) async {
      final db = createTestDatabase();
      addTearDown(db.close);
      await seed(tester, db);
      await pumpScreen(tester, db);

      final names = ['Apple', 'Mango', 'zebra'];
      final ys = names.map((n) => tester.getTopLeft(find.text(n)).dy).toList();
      expect(ys, orderedEquals([...ys]..sort()));
      expect(find.text('Used by 1 item'), findsOneWidget);
      expect(find.text('Not used'), findsNWidgets(2));
      await unmount(tester);
    });
  });

  group('RQ-TAG-005 -- duplicate names', () {
    testWidgets('Given existing tags, When creating "  apple ", Then the '
        'duplicate error shows and Save is disabled', (tester) async {
      final db = createTestDatabase();
      addTearDown(db.close);
      await seed(tester, db);
      await pumpScreen(tester, db);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '  apple ');
      await tester.pump();

      expect(find.text(_duplicateMessage), findsOneWidget);
      final save = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Save'),
      );
      expect(save.onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'Pear');
      await tester.pump();
      expect(find.text(_duplicateMessage), findsNothing);
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Save'))
            .onPressed,
        isNotNull,
      );
      await unmount(tester);
    });

    testWidgets('Given a tag, When renaming it to another tag\'s name in other '
        'case, Then rejected; unchanged name stays valid', (tester) async {
      final db = createTestDatabase();
      addTearDown(db.close);
      await seed(tester, db);
      await pumpScreen(tester, db);

      await tester.tap(find.byTooltip('Rename tag').first);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Save'))
            .onPressed,
        isNotNull,
      );

      await tester.enterText(find.byType(TextField), 'MANGO');
      await tester.pump();
      expect(find.text(_duplicateMessage), findsOneWidget);
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Save'))
            .onPressed,
        isNull,
      );
      await unmount(tester);
    });
  });

  // RQ-TAG-003: the impact count is shown before any change is applied.
  group('RQ-TAG-003 -- impact count', () {
    testWidgets('Given a tag used by 1 item, When Rename is asked then '
        'cancelled, Then the dialog states 1 affected item and the tag is '
        'unchanged', (tester) async {
      final db = createTestDatabase();
      addTearDown(db.close);
      await seed(tester, db);
      await pumpScreen(tester, db);

      await tester.tap(find.byTooltip('Rename tag').first);
      await tester.pumpAndSettle();
      expect(find.text(_renameImpact), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Apple'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('Given a tag used by 1 item, When Delete is asked then '
        'cancelled, Then the dialog states 1 affected item and the tag stays', (
      tester,
    ) async {
      final db = createTestDatabase();
      addTearDown(db.close);
      await seed(tester, db);
      await pumpScreen(tester, db);

      await tester.tap(find.byTooltip('Delete tag').first);
      await tester.pumpAndSettle();
      expect(find.text(_deleteImpact), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Apple'), findsOneWidget);
      await unmount(tester);
    });
  });
}
