// RQ-DET-008 / RQ-DET-002 / RQ-DET-003 / DEC-DET-009 / DEC-DET-010
// Widget tests of the double-tap edit entry of the item detail pane.
// Generated with Claude Code

import 'package:flutins/core/router/app_routes.dart';
import 'package:flutins/data/providers/export_providers.dart';
import 'package:flutins/data/providers/media_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/domain/entities/app_settings.dart';
import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/repositories/item_repository.dart';
import 'package:flutins/domain/services/document_opener.dart';
import 'package:flutins/domain/value_objects/money.dart';
import 'package:flutins/l10n/generated/app_localizations.dart';
import 'package:flutins/presentation/common/encrypted_media_image.dart';
import 'package:flutins/presentation/home/tag_list_provider.dart';
import 'package:flutins/presentation/item_detail/item_detail_pane.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/fake_media_store.dart';
import '../../helpers/item_factory.dart';
import '../../helpers/pump_app.dart';

const String _itemId = 'item-1';
const String _docName = 'invoice.pdf';
const String _editPrefix = 'edit:';
const String _viewer = 'viewer';
const Duration _betweenTaps = Duration(milliseconds: 50);
const double _surfaceWidth = 800;
const double _surfaceHeight = 3000;

// RQ-DET-008 / RQ-DET-003
class _FakeOpener implements DocumentOpener {
  final List<String> opened = [];

  // RQ-DET-003
  @override
  Future<void> open(String filePath) async => opened.add(filePath);
}

// RQ-DET-008
class _FakeRepo implements ItemRepository {
  _FakeRepo(this.item);
  final Item item;

  // RQ-DET-008
  @override
  Stream<Item?> watchItem(String id) => Stream.value(item);

  // RQ-DET-008
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

// RQ-DET-008 / RQ-DET-002 / RQ-DET-003 / DEC-DET-009
void main() {
  late _FakeOpener opener;

  // makeItem / makeAttachment default to the id _itemId.
  final item = makeItem(
    name: 'Drill',
    purchasePrice: const Money(12000),
    mediaAttachments: [
      makeAttachment(id: 'm', isMainPhoto: true),
      makeAttachment(
        id: 'd',
        type: MediaType.document,
        fileName: _docName,
        documentType: DocumentType.invoice,
      ),
    ],
  ).copyWith(notes: 'Bought on sale');

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(_surfaceWidth, _surfaceHeight);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (_, _) =>
              const Scaffold(body: ItemDetailPane(itemId: _itemId)),
        ),
        GoRoute(
          path: AppRoutes.itemEdit,
          builder: (_, state) => Text('$_editPrefix${state.uri}'),
        ),
        GoRoute(
          path: AppRoutes.itemPhotos,
          builder: (_, _) => const Text(_viewer),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          itemRepositoryProvider.overrideWithValue(_FakeRepo(item)),
          mediaStoreProvider.overrideWithValue(FakeMediaStore()),
          documentOpenerProvider.overrideWithValue(opener),
          appSettingsProvider.overrideWith(
            (ref) => Stream.value(AppSettings.defaults),
          ),
          tagListProvider.overrideWith((ref) => Stream.value(const [])),
        ],
        child: MaterialApp.router(
          locale: testLocale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> doubleTap(WidgetTester tester, Finder target) async {
    await tester.tap(target);
    await tester.pump(_betweenTaps);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  String editOf(String section) =>
      '$_editPrefix${AppRoutes.itemEditOf(_itemId, section: section)}';

  setUp(() => opener = _FakeOpener());

  group('ItemDetailPane double tap -- RQ-DET-008 / DEC-DET-009', () {
    testWidgets('Given the detail of an item with a purchase price, When the '
        'purchase section is double-tapped, Then the edit screen opens at '
        'the purchase section', (tester) async {
      await pump(tester);

      await doubleTap(tester, find.text('Purchase price'));

      expect(find.text(editOf('purchase')), findsOneWidget);
    });

    testWidgets('Given the detail of an item with notes, When the notes are '
        'double-tapped, Then the edit screen opens at the notes section', (
      tester,
    ) async {
      await pump(tester);

      await doubleTap(tester, find.text('Bought on sale'));

      expect(find.text(editOf('notes')), findsOneWidget);
    });

    testWidgets('Given the detail of an item with a main photo, When the '
        'photo is double-tapped, Then the edit screen opens at the photos '
        'section and the viewer is not opened', (tester) async {
      await pump(tester);

      await doubleTap(tester, find.byType(MediaImage).first);

      expect(find.text(editOf('photos')), findsOneWidget);
      expect(find.text(_viewer), findsNothing);
    });

    testWidgets('Given the detail of an item with a document, When the '
        'document is double-tapped, Then the edit screen opens at the '
        'documents section and the document is not opened', (tester) async {
      await pump(tester);

      await doubleTap(tester, find.text(_docName));

      expect(find.text(editOf('documents')), findsOneWidget);
      expect(opener.opened, isEmpty);
    });

    testWidgets('Given the detail of an item with a main photo, When the '
        'photo is tapped once, Then the photo viewer opens (RQ-DET-002)', (
      tester,
    ) async {
      await pump(tester);

      await tester.tap(find.byType(MediaImage).first);
      await tester.pump(kDoubleTapTimeout);
      await tester.pumpAndSettle();

      expect(find.text(_viewer), findsOneWidget);
    });
  });
}
