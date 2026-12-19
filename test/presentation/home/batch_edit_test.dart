// RQ-SEL-006 / DEC-SEL-005 / DEC-SEL-006
// Widget tests of the "Edit selection" menu of the selection app bar.
// Generated with Claude Code

import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/entities/tag.dart';
import 'package:flutins/domain/repositories/item_repository.dart';
import 'package:flutins/domain/repositories/tag_repository.dart';
import 'package:flutins/presentation/home/selection_notifier.dart';
import 'package:flutins/presentation/home/widgets/selection_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/item_factory.dart';
import '../../helpers/pump_app.dart';

const String _gift = 'gift';
const String _insured = 'insured';
const List<String> _allIds = ['camera', 'drill', 'lamp'];

// RQ-SEL-006
class _MemoryItemRepo implements ItemRepository {
  _MemoryItemRepo(List<Item> items) : byId = {for (final i in items) i.id: i};
  final Map<String, Item> byId;
  int saves = 0;

  // RQ-SEL-006
  @override
  Stream<List<Item>> watchItems() => Stream.value(byId.values.toList());
  // RQ-SEL-006
  @override
  Stream<Item?> watchItem(String id) => Stream.value(byId[id]);
  // RQ-SEL-006
  @override
  Future<Item?> getItemById(String id) async => byId[id];
  // RQ-SEL-006
  @override
  Future<void> saveItem(Item item) async {
    saves++;
    byId[item.id] = item;
  }

  // RQ-SEL-006
  @override
  Future<void> deleteItems(List<String> ids) async {}
}

// RQ-SEL-006
class _TagRepo implements TagRepository {
  static const List<Tag> tags = [
    Tag(id: _gift, name: 'Gift'),
    Tag(id: _insured, name: 'Insured'),
  ];
  // RQ-SEL-006
  @override
  Stream<List<Tag>> watchTags() => Stream.value(tags);
  // RQ-SEL-006
  @override
  Stream<Map<String, int>> watchTagUsage() => Stream.value(const {});
  // RQ-SEL-006
  @override
  Future<int> getItemCountForTag(String tagId) async => 0;
  // RQ-SEL-006
  @override
  Future<void> saveTag(Tag tag) async {}
  // RQ-SEL-006
  @override
  Future<void> deleteTag(String tagId) async {}
}

// RQ-SEL-006 / DEC-SEL-006
void main() {
  late _MemoryItemRepo repo;

  Future<ProviderContainer> pump(WidgetTester tester) async {
    repo = _MemoryItemRepo([
      makeItem(
        id: 'camera',
        name: 'Camera',
        room: 'Garage',
      ).copyWith(tagIds: const [_gift]),
      makeItem(id: 'drill', name: 'Drill', room: 'Workshop'),
      makeItem(id: 'lamp', name: 'Lamp'),
    ]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          itemRepositoryProvider.overrideWithValue(repo),
          tagRepositoryProvider.overrideWithValue(_TagRepo()),
        ],
        child: localizedApp(
          const Scaffold(appBar: SelectionAppBar(), body: SizedBox()),
        ),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SelectionAppBar)),
    );
    container.read(selectionNotifierProvider.notifier).selectAll(_allIds);
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> openMenuEntry(WidgetTester tester, String entry) async {
    await tester.tap(find.byTooltip('Edit selection'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(entry));
    await tester.pumpAndSettle();
  }

  group('RQ-SEL-006 Edit selection menu', () {
    testWidgets('Given three selected items, When the room "Office" is '
        'assigned, Then the three items have it, their other properties are '
        'unchanged, selection mode ends and the count is confirmed '
        '(DEC-SEL-006)', (tester) async {
      final container = await pump(tester);

      await openMenuEntry(tester, 'Assign a room');
      await tester.enterText(find.byType(TextField), 'Office');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();

      for (final id in _allIds) {
        expect(repo.byId[id]!.room, 'Office');
      }
      expect(repo.byId['camera']!.tagIds, const [_gift]);
      expect(repo.byId['camera']!.name, 'Camera');
      expect(container.read(selectionNotifierProvider).isActive, isFalse);
      expect(find.text('3 items updated'), findsOneWidget);
    });

    testWidgets('Given the assign room dialog, When the value is blank, Then '
        'Apply is disabled and Cancel changes nothing (DEC-SEL-006)', (
      tester,
    ) async {
      final container = await pump(tester);

      await openMenuEntry(tester, 'Assign a room');
      final apply = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Apply'),
      );
      expect(apply.onPressed, isNull);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(repo.saves, 0);
      expect(container.read(selectionNotifierProvider).count, 3);
    });

    testWidgets('Given the selection, When the category "Tools" is assigned, '
        'Then every selected item has it (DEC-SEL-006)', (tester) async {
      await pump(tester);

      await openMenuEntry(tester, 'Assign a category');
      await tester.enterText(find.byType(TextField), 'Tools');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();

      for (final id in _allIds) {
        expect(repo.byId[id]!.category, 'Tools');
      }
    });

    testWidgets('Given the selection, When the tag "Insured" is added, Then '
        'each item has it and the item tagged "Gift" keeps it (DEC-SEL-006)', (
      tester,
    ) async {
      await pump(tester);

      await openMenuEntry(tester, 'Add a tag');
      await tester.tap(find.widgetWithText(FilterChip, 'Insured'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();

      expect(
        repo.byId['camera']!.tagIds,
        unorderedEquals(const [_gift, _insured]),
      );
      expect(repo.byId['drill']!.tagIds, const [_insured]);
      expect(find.text('3 items updated'), findsOneWidget);
    });
  });
}
