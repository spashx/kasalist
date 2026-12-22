// RQ-DET-002 / DEC-SCR-004
// Widget tests for the full-screen photo viewer.
// Generated with Claude Code

import 'package:flutins/data/providers/media_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/repositories/item_repository.dart';
import 'package:flutins/presentation/item_detail/photo_viewer_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_media_store.dart';
import '../../helpers/item_factory.dart';
import '../../helpers/pump_app.dart';

// RQ-DET-002
class _Repo implements ItemRepository {
  _Repo(this.item);
  final Item item;

  // RQ-DET-002
  @override
  Stream<Item?> watchItem(String id) => Stream.value(item);

  // RQ-DET-002
  @override
  Future<void> deleteItems(List<String> ids) => throw UnimplementedError();

  // RQ-DET-002
  @override
  Stream<List<Item>> watchItems() => throw UnimplementedError();

  // RQ-DET-002
  @override
  Future<Item?> getItemById(String id) => throw UnimplementedError();

  // RQ-DET-002
  @override
  Future<void> saveItem(Item item) => throw UnimplementedError();
}

// RQ-DET-002
void main() {
  Future<void> pump(WidgetTester tester, {int index = 0}) async {
    final item = makeItem(
      mediaAttachments: [
        makeAttachment(id: 'p2'),
        makeAttachment(id: 'main', isMainPhoto: true),
        makeAttachment(id: 'p3'),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          itemRepositoryProvider.overrideWithValue(_Repo(item)),
          mediaStoreProvider.overrideWithValue(FakeMediaStore()),
        ],
        child: localizedApp(
          PhotoViewerScreen(itemId: 'item-1', initialIndex: index),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('PhotoViewerScreen -- RQ-DET-002', () {
    testWidgets('Given three photos, When opened, Then the counter starts '
        'at 1 / 3 and previous is disabled', (tester) async {
      await pump(tester);
      expect(find.text('1 / 3'), findsOneWidget);
      final prev = tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.chevron_left),
      );
      expect(prev.onPressed, isNull);
    });

    testWidgets('Given the viewer, When next then previous are tapped, '
        'Then the counter follows', (tester) async {
      await pump(tester);
      await tester.tap(find.byTooltip('Next photo'));
      await tester.pumpAndSettle();
      expect(find.text('2 / 3'), findsOneWidget);
      await tester.tap(find.byTooltip('Previous photo'));
      await tester.pumpAndSettle();
      expect(find.text('1 / 3'), findsOneWidget);
    });

    testWidgets('Given the viewer, When the right arrow key is pressed, '
        'Then the next photo shows', (tester) async {
      await pump(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.text('2 / 3'), findsOneWidget);
    });

    testWidgets('Given an initial index, When opened, Then that photo is '
        'shown', (tester) async {
      await pump(tester, index: 2);
      expect(find.text('3 / 3'), findsOneWidget);
    });
  });
}
