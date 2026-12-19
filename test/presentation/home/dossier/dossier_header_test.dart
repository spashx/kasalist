// RQ-DOS-002 / RQ-DOS-003 / RQ-DOS-004 / RQ-SCR-011 / DEC-DOS-002
// Widget tests of the dossier dashboard and its visibility rule.
// Generated with Claude Code

import 'package:flutins/core/router/app_routes.dart';
import 'package:flutins/data/providers/media_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/domain/entities/app_settings.dart';
import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/value_objects/money.dart';
import 'package:flutins/domain/value_objects/sort_option.dart';
import 'package:flutins/l10n/generated/app_localizations.dart';
import 'package:flutins/presentation/home/dossier/dossier_header.dart';
import 'package:flutins/presentation/home/dossier/dossier_providers.dart';
import 'package:flutins/presentation/home/inventory_filters_notifier.dart';
import 'package:flutins/presentation/home/item_list_provider.dart';
import 'package:flutins/presentation/home/search_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../helpers/fake_media_store.dart';
import '../../../helpers/item_factory.dart';

const String _editScreen = 'edit-screen';
const String _inventoryScreen = 'inventory-screen:';
final DateTime _now = DateTime(2026, 12, 13);

// RQ-DOS-002 / RQ-DOS-003 / RQ-DOS-004 / RQ-SCR-011
class _FakeList extends ItemListNotifier {
  _FakeList(this.items);
  final List<Item> items;
  // RQ-DOS-002 / RQ-DOS-003 / RQ-DOS-004 / RQ-SCR-011
  @override
  Stream<ItemListState> build() =>
      Stream.value(ItemListState(items: items, sort: SortOption.defaultSort));
}

// RQ-DOS-002 / RQ-DOS-003 / RQ-DOS-004 / RQ-SCR-011
Item _justified() => makeItem(
  id: 'ok',
  name: 'Bague',
  room: 'Coffre',
  purchasePrice: const Money(150000),
  mediaAttachments: [
    makeAttachment(
      id: 'inv',
      itemId: 'ok',
      type: MediaType.document,
      fileName: 'facture.pdf',
      documentType: DocumentType.invoice,
    ),
  ],
);

// RQ-DOS-002 / RQ-DOS-003 / RQ-DOS-004 / RQ-SCR-011
Item _screen() => makeItem(
  id: 'tv',
  name: 'Écran 49',
  room: 'Bureau',
  purchasePrice: const Money(90000),
).copyWith(warrantyEndDate: _now.add(const Duration(days: 20)));

// RQ-DOS-002 / RQ-DOS-003 / RQ-DOS-004 / RQ-SCR-011
Item _cheap() => makeItem(
  id: 'tee',
  name: 'T-shirt',
  room: 'Bureau',
  purchasePrice: const Money(1500),
);

// RQ-DOS-002 / RQ-DOS-003 / RQ-DOS-004 / RQ-SCR-011
Future<List<String>> _pump(
  WidgetTester tester,
  List<Item> items, {
  String? owner,
  List<Override> extra = const [],
}) async {
  tester.view.physicalSize = const Size(412, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final opened = <String>[];
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(
          body: SingleChildScrollView(
            child: DossierHeader(onOpenItem: opened.add),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.itemEdit,
        builder: (_, _) => const Text(_editScreen),
      ),
      // RQ-INV-001 / DEC-INV-005: target of the room card action.
      GoRoute(
        path: AppRoutes.roomInventory,
        builder: (_, state) => Text(
          '$_inventoryScreen${state.uri.queryParameters[AppRoutes.roomParam]}',
        ),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        itemListNotifierProvider.overrideWith(() => _FakeList(items)),
        appSettingsProvider.overrideWith(
          (ref) =>
              Stream.value(AppSettings.defaults.copyWith(ownerName: owner)),
        ),
        mediaStoreProvider.overrideWithValue(FakeMediaStore()),
        dossierClockProvider.overrideWithValue(() => _now),
        ...extra,
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return opened;
}

// RQ-DOS-002 / RQ-DOS-003 / RQ-DOS-004 / RQ-SCR-011
void main() {
  group('Dossier summary -- RQ-DOS-002', () {
    testWidgets('Given 1 justified item out of 3, When shown, Then the '
        'figures, the ring and the greeting are displayed', (tester) async {
      await _pump(tester, [
        _justified(),
        _screen(),
        _cheap(),
      ], owner: 'Camille Martin');
      expect(find.text('Hello Camille'), findsOneWidget);
      expect(find.text('1 of 3 items justified'), findsOneWidget);
      expect(find.text('33 %'), findsOneWidget);
      expect(find.text(r'€2,415.00'), findsOneWidget);
      final ring = tester.widget<CircularProgressIndicator>(
        find.byKey(const ValueKey('dossier-ring')),
      );
      expect(ring.value, closeTo(1 / 3, 1e-9));
    });

    testWidgets('Given no owner name, When shown, Then a neutral greeting', (
      tester,
    ) async {
      await _pump(tester, [_justified()]);
      expect(find.text('Your inventory'), findsOneWidget);
      expect(find.text('Your dossier is complete'), findsOneWidget);
      expect(find.text('Every item has its proof and value.'), findsOneWidget);
    });
  });

  group('Next action -- RQ-DOS-003', () {
    testWidgets('Given unjustified items, When shown, Then the most valuable '
        'one is proposed and tapping it opens its edit screen', (tester) async {
      await _pump(tester, [_justified(), _screen(), _cheap()]);
      expect(find.text('Add a proof for “Écran 49”'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('dossier-next-action')));
      await tester.pumpAndSettle();
      expect(find.text(_editScreen), findsOneWidget);
    });

    testWidgets('Given an item without value nor proof, When it is the next '
        'action, Then both are asked', (tester) async {
      await _pump(tester, [makeItem(id: 'x', name: 'Vase')]);
      expect(find.text('Add a proof and the value of “Vase”'), findsOneWidget);
    });
  });

  group('Warranty alert -- RQ-DOS-004', () {
    testWidgets('Given a warranty ending in 20 days, When shown, Then the '
        'alert names it and tapping opens the item', (tester) async {
      final opened = await _pump(tester, [_screen()]);
      expect(find.text('Écran 49: warranty ends in 20 days'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('dossier-warranty-alert')));
      expect(opened, ['tv']);
    });

    testWidgets('Given no warranty in the window, When shown, Then no alert', (
      tester,
    ) async {
      await _pump(tester, [_justified()]);
      expect(
        find.byKey(const ValueKey('dossier-warranty-alert')),
        findsNothing,
      );
    });
  });

  group('By room -- RQ-SCR-011', () {
    testWidgets('Given two rooms, When a room card is tapped, Then the room '
        'filter is applied', (tester) async {
      await _pump(tester, [_justified(), _screen(), _cheap()]);
      expect(find.text('2 items · €915.00'), findsOneWidget);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(DossierHeader)),
      );
      // The home screen keeps the filters alive by watching them.
      final sub = container.listen(inventoryFiltersNotifierProvider, (_, _) {});
      addTearDown(sub.close);
      await tester.tap(find.byKey(const ValueKey('room-card-Bureau')));
      await tester.pump();
      expect(container.read(inventoryFiltersNotifierProvider).rooms, {
        'Bureau',
      });
    });

    // RQ-INV-001 / DEC-INV-005
    testWidgets('Given the room card "Bureau", When its "Inventory this room" '
        'button is tapped, Then the room inventory of "Bureau" opens', (
      tester,
    ) async {
      await _pump(tester, [_justified(), _screen(), _cheap()]);
      await tester.tap(
        find.descendant(
          of: find.byKey(const ValueKey('room-card-Bureau')),
          matching: find.byTooltip('Inventory this room'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('${_inventoryScreen}Bureau'), findsOneWidget);
    });
  });

  group('Visibility -- RQ-DOS-002', () {
    test(
      'Given a search query, When checked, Then the dashboard is hidden',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);
        expect(container.read(dashboardVisibleProvider), isTrue);
        container.read(searchNotifierProvider.notifier).setQuery('tv');
        expect(container.read(dashboardVisibleProvider), isFalse);
      },
    );

    test('Given a room filter, When checked, Then the dashboard is hidden', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(inventoryFiltersNotifierProvider.notifier).setRooms({
        'Salon',
      });
      expect(container.read(dashboardVisibleProvider), isFalse);
    });
  });
}
