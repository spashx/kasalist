// RQ-DET-001 / RQ-DET-003 / RQ-OBJ-016 / RQ-OBJ-020 / DEC-SCR-004 / DEC-SCR-005 / DEC-SCR-009
// RQ-OBJ-021 / RQ-OBJ-022 / DEC-OBJ-011 / DEC-OBJ-012 / DEC-OBJ-014 / DEC-DET-009
// Widget tests for the item detail pane.
// Generated with Claude Code

import 'dart:async';

import 'package:flutins/data/providers/export_providers.dart';
import 'package:flutins/data/providers/media_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/domain/entities/app_settings.dart';
import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/entities/item_condition.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/entities/tag.dart';
import 'package:flutins/domain/repositories/item_repository.dart';
import 'package:flutins/domain/services/document_opener.dart';
import 'package:flutins/domain/usecases/delete_items_use_case.dart';
import 'package:flutins/domain/value_objects/money.dart';
import 'package:flutins/presentation/common/incomplete_badge.dart';
import 'package:flutins/presentation/home/tag_list_provider.dart';
import 'package:flutins/presentation/item_detail/item_detail_pane.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_media_store.dart';
import '../../helpers/item_factory.dart';
import '../../helpers/pump_app.dart';

const String _docName = 'invoice.pdf';
const double _surfaceWidth = 800;
const double _surfaceHeight = 3000;

// RQ-DET-001 / RQ-DET-003 / RQ-OBJ-016 / RQ-OBJ-020
class _FakeOpener implements DocumentOpener {
  final List<String> opened = [];
  Object? error;

  // RQ-DET-001 / RQ-DET-003 / RQ-OBJ-016 / RQ-OBJ-020
  @override
  Future<void> open(String filePath) async {
    if (error != null) throw error!;
    opened.add(filePath);
  }
}

// RQ-DET-001 / RQ-DET-003 / RQ-OBJ-016 / RQ-OBJ-020
class _FakeRepo implements ItemRepository {
  _FakeRepo(this.item);
  final Item? item;
  final List<List<String>> deleted = [];

  // RQ-DET-001 / RQ-DET-003 / RQ-OBJ-016 / RQ-OBJ-020
  @override
  Stream<Item?> watchItem(String id) => Stream.value(item);

  // RQ-DET-001 / RQ-DET-003 / RQ-OBJ-016 / RQ-OBJ-020
  @override
  Future<void> deleteItems(List<String> ids) async => deleted.add(ids);

  // RQ-DET-001 / RQ-DET-003 / RQ-OBJ-016 / RQ-OBJ-020
  @override
  Stream<List<Item>> watchItems() => throw UnimplementedError();

  // RQ-DET-001 / RQ-DET-003 / RQ-OBJ-016 / RQ-OBJ-020
  @override
  Future<Item?> getItemById(String id) => throw UnimplementedError();

  // RQ-DET-001 / RQ-DET-003 / RQ-OBJ-016 / RQ-OBJ-020
  @override
  Future<void> saveItem(Item item) => throw UnimplementedError();
}

// RQ-DET-001 / RQ-DET-003 / RQ-OBJ-016 / RQ-OBJ-020
Item _fullItem({DateTime? warrantyEnd}) => Item(
  id: 'item-1',
  name: 'Lamp',
  category: 'Furniture',
  acquisitionDate: DateTime(2024, 1, 15),
  tagIds: const ['t1'],
  customProperties: const {'Color': 'Red'},
  mediaAttachments: [
    makeAttachment(id: 'm', isMainPhoto: true),
    makeAttachment(id: 'p2'),
    makeAttachment(
      id: 'd1',
      type: MediaType.document,
      fileName: _docName,
      documentType: DocumentType.invoice,
    ),
  ],
  createdAt: testDate,
  updatedAt: testDate,
  brand: 'Ikea',
  purchasePrice: const Money(123450),
  condition: ItemCondition.good,
  warrantyEndDate: warrantyEnd,
  notes: 'Some notes',
);

// RQ-DET-001 / RQ-DET-003 / RQ-OBJ-016 / RQ-OBJ-020
void main() {
  late FakeMediaStore media;
  late _FakeOpener opener;

  Future<_FakeRepo> pump(
    WidgetTester tester,
    Item? item, {
    VoidCallback? onDeleted,
    bool showActions = false,
  }) async {
    final repo = _FakeRepo(item);
    // Tall surface: the lazy ListView must build every card.
    tester.view.physicalSize = const Size(_surfaceWidth, _surfaceHeight);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          itemRepositoryProvider.overrideWithValue(repo),
          mediaStoreProvider.overrideWithValue(media),
          documentOpenerProvider.overrideWithValue(opener),
          appSettingsProvider.overrideWith(
            (ref) => Stream.value(const AppSettings(currencyCode: 'USD')),
          ),
          tagListProvider.overrideWith(
            (ref) => Stream.value(const [Tag(id: 't1', name: 'Home')]),
          ),
        ],
        child: localizedApp(
          Scaffold(
            body: ItemDetailPane(
              itemId: 'item-1',
              onDeleted: onDeleted,
              showActions: showActions,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return repo;
  }

  setUp(() {
    media = FakeMediaStore();
    opener = _FakeOpener();
  });

  group('ItemDetailPane -- RQ-DET-001', () {
    testWidgets('Given a full item, When shown, Then fields, tags and money '
        'are displayed', (tester) async {
      await pump(tester, _fullItem());
      expect(find.text('Furniture'), findsOneWidget);
      expect(find.text('Ikea'), findsOneWidget);
      expect(find.text(r'$1,234.50'), findsOneWidget);
      expect(find.text('Good'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Red'), findsOneWidget);
      expect(find.text('Some notes'), findsOneWidget);
      expect(find.text(_docName), findsOneWidget);
      expect(find.text('Invoice'), findsOneWidget);
    });

    testWidgets('Given a minimal item, When shown, Then empty fields and '
        'sections are omitted', (tester) async {
      await pump(tester, makeItem());
      expect(find.text('Brand'), findsNothing);
      expect(find.text('Serial number'), findsNothing);
      expect(find.text('Documents'), findsNothing);
      expect(find.text('Notes'), findsNothing);
      expect(find.text('Custom properties'), findsNothing);
      expect(find.text('Location and tags'), findsNothing);
      expect(find.text('Category'), findsOneWidget);
    });

    testWidgets('Given a missing item, When shown, Then not-found message', (
      tester,
    ) async {
      await pump(tester, null);
      expect(find.text('This item no longer exists.'), findsOneWidget);
    });
  });

  group('ItemDetailPane warranty -- RQ-OBJ-020', () {
    testWidgets('Given an expired warranty, When shown, Then expired badge', (
      tester,
    ) async {
      await pump(tester, _fullItem(warrantyEnd: DateTime(2020)));
      expect(find.text('Warranty expired'), findsOneWidget);
    });

    testWidgets('Given a far warranty, When shown, Then no badge', (
      tester,
    ) async {
      await pump(tester, _fullItem(warrantyEnd: DateTime(2999)));
      expect(find.text('Warranty expired'), findsNothing);
      expect(find.text('Warranty ends soon'), findsNothing);
    });
  });

  group('ItemDetailPane documents -- RQ-DET-003 / DEC-NFR-021', () {
    testWidgets('Given a document, When tapped, Then the exported temp path '
        'is opened', (tester) async {
      await pump(tester, _fullItem());
      await tester.tap(find.text(_docName));
      // RQ-DET-008 / DEC-DET-009: the single tap waits for the double-tap
      // timeout of the section detector.
      await tester.pump(kDoubleTapTimeout);
      await tester.pumpAndSettle();
      expect(opener.opened, ['/tmp/fake/$_docName']);
    });

    testWidgets('Given an opener failure, When tapped, Then a SnackBar '
        'reports it', (tester) async {
      opener.error = const DocumentOpenException('boom');
      await pump(tester, _fullItem());
      await tester.tap(find.text(_docName));
      // RQ-DET-008 / DEC-DET-009: the single tap waits for the double-tap
      // timeout of the section detector.
      await tester.pump(kDoubleTapTimeout);
      await tester.pumpAndSettle();
      expect(find.text('Could not open the file: boom'), findsOneWidget);
    });
  });

  group('ItemDetailPane delete -- RQ-OBJ-016', () {
    testWidgets('Given the delete button, When confirmed, Then the item and '
        'its media are deleted and onDeleted called', (tester) async {
      var called = false;
      final repo = await pump(
        tester,
        _fullItem(),
        showActions: true,
        onDeleted: () => called = true,
      );
      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();
      // RQ-OBJ-022 / DEC-OBJ-012: the detail closes at once, the deletion
      // itself runs once the undo delay has elapsed.
      expect(called, isTrue);
      expect(repo.deleted, isEmpty);
      await tester.pump(deletionUndoDelay);
      await tester.pumpAndSettle();
      expect(repo.deleted, [
        ['item-1'],
      ]);
      expect(media.deletedItemFolders, ['item-1']);
    });

    // RQ-OBJ-022 / DEC-OBJ-012 / DEC-OBJ-014
    testWidgets('Given the item deleted from the detail view, When Undo is '
        'activated within the delay, Then neither the item nor its media '
        'are deleted', (tester) async {
      final repo = await pump(tester, _fullItem(), showActions: true);
      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();
      expect(find.text('Item deleted'), findsOneWidget);

      await tester.tap(find.widgetWithText(SnackBarAction, 'Undo'));
      await tester.pumpAndSettle();
      await tester.pump(deletionUndoDelay);
      await tester.pumpAndSettle();
      expect(repo.deleted, isEmpty);
      expect(media.deletedItemFolders, isEmpty);
    });

    testWidgets('Given the delete dialog, When cancelled, Then nothing is '
        'deleted', (tester) async {
      final repo = await pump(tester, _fullItem(), showActions: true);
      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(repo.deleted, isEmpty);
    });
  });

  group('ItemDetailPane incomplete indicator -- RQ-OBJ-021 / DEC-OBJ-011', () {
    testWidgets('Given an item without category nor main photo, When shown, '
        'Then the incomplete indicator is displayed', (tester) async {
      await pump(
        tester,
        _fullItem().copyWith(category: '', mediaAttachments: const []),
      );
      expect(find.byType(IncompleteBadge), findsOneWidget);
      expect(find.text('Incomplete'), findsOneWidget);
    });

    testWidgets('Given an item with a category and a main photo, When shown, '
        'Then no incomplete indicator is displayed', (tester) async {
      await pump(tester, _fullItem());
      expect(find.text('Incomplete'), findsNothing);
    });
  });
}
