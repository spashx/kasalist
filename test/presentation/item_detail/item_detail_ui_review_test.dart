// RQ-DET-004 / RQ-DET-005 / RQ-SCR-010 / DEC-DET-001 / DEC-DET-002 / DEC-DET-003
// Widget tests of the three UI review fixes (PLAN-DET-002, ADR-DET-001).
// Generated with Claude Code

import 'package:flutins/data/providers/media_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/domain/entities/app_settings.dart';
import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/repositories/item_repository.dart';
import 'package:flutins/presentation/home/tag_list_provider.dart';
import 'package:flutins/presentation/home/widgets/item_collection_view.dart';
import 'package:flutins/presentation/item_detail/item_detail_pane.dart';
import 'package:flutins/presentation/item_detail/item_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_media_store.dart';
import '../../helpers/item_factory.dart';
import '../../helpers/pump_app.dart';

const String _longName = 'Bague solitaire et alliance en or blanc';
const Size _phone = Size(412, 915);
const Size _desktop = Size(1280, 800);
const double _maxPhotoHeight = 360;
const double _photoFraction = 0.4;

// RQ-DET-004 / RQ-DET-005 / RQ-SCR-010
class _Repo implements ItemRepository {
  _Repo(this.item);
  final Item item;
  // RQ-DET-004 / RQ-DET-005 / RQ-SCR-010
  @override
  Stream<Item?> watchItem(String id) => Stream.value(item);
  // RQ-DET-004 / RQ-DET-005 / RQ-SCR-010
  @override
  Stream<List<Item>> watchItems() => Stream.value([item]);
  // RQ-DET-004 / RQ-DET-005 / RQ-SCR-010
  @override
  Future<void> deleteItems(List<String> ids) async {}
  // RQ-DET-004 / RQ-DET-005 / RQ-SCR-010
  @override
  Future<Item?> getItemById(String id) async => item;
  // RQ-DET-004 / RQ-DET-005 / RQ-SCR-010
  @override
  Future<void> saveItem(Item item) async {}
}

// RQ-DET-004 / RQ-DET-005 / RQ-SCR-010
Item _item({DateTime? warranty}) => Item(
  id: 'i1',
  name: _longName,
  category: 'Bijoux',
  acquisitionDate: DateTime(2024, 1, 15),
  tagIds: const [],
  customProperties: const {},
  mediaAttachments: [makeAttachment(id: 'm', isMainPhoto: true)],
  createdAt: testDate,
  updatedAt: testDate,
  warrantyEndDate: warranty,
);

// RQ-DET-004 / RQ-DET-005 / RQ-SCR-010
List<Override> _overrides(Item item, FakeMediaStore media) => [
  itemRepositoryProvider.overrideWithValue(_Repo(item)),
  mediaStoreProvider.overrideWithValue(media),
  appSettingsProvider.overrideWith((ref) => Stream.value(AppSettings.defaults)),
  tagListProvider.overrideWith((ref) => Stream.value(const [])),
];

// RQ-DET-004 / RQ-DET-005 / RQ-SCR-010
void _surface(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

// RQ-DET-004 / RQ-DET-005 / RQ-SCR-010
void main() {
  group('Detail app bar -- RQ-DET-004', () {
    testWidgets('Given a phone width, When the detail screen is shown, '
        'Then only Edit is visible and the other actions are in the menu', (
      tester,
    ) async {
      _surface(tester, _phone);
      await tester.pumpWidget(
        ProviderScope(
          overrides: _overrides(_item(), FakeMediaStore()),
          child: localizedApp(const ItemDetailScreen(itemId: 'i1')),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
      expect(find.byIcon(Icons.copy_outlined), findsNothing);
      expect(find.byIcon(Icons.delete_outline), findsNothing);

      await tester.tap(find.byTooltip('More actions'));
      await tester.pumpAndSettle();
      expect(find.text('Duplicate'), findsOneWidget);
      expect(find.text('Export'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
    });

    testWidgets('Given a phone width, When the name is long, '
        'Then the title may use two lines without ellipsis on a short name', (
      tester,
    ) async {
      _surface(tester, _phone);
      await tester.pumpWidget(
        ProviderScope(
          overrides: _overrides(_item(), FakeMediaStore()),
          child: localizedApp(const ItemDetailScreen(itemId: 'i1')),
        ),
      );
      await tester.pumpAndSettle();

      final title = tester.widget<Text>(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text(_longName),
        ),
      );
      expect(title.maxLines, 2);
    });

    testWidgets('Given a wide window, When the detail screen is shown, '
        'Then the four action icons are all visible', (tester) async {
      _surface(tester, _desktop);
      await tester.pumpWidget(
        ProviderScope(
          overrides: _overrides(_item(), FakeMediaStore()),
          child: localizedApp(const ItemDetailScreen(itemId: 'i1')),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
      expect(find.byIcon(Icons.copy_outlined), findsOneWidget);
      expect(find.byIcon(Icons.ios_share), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
      expect(find.byTooltip('More actions'), findsNothing);
    });
  });

  group('Detail photo height -- RQ-DET-005', () {
    Future<double> photoHeight(WidgetTester tester, Size size) async {
      _surface(tester, size);
      await tester.pumpWidget(
        ProviderScope(
          overrides: _overrides(_item(), FakeMediaStore()),
          child: localizedApp(
            const Scaffold(body: ItemDetailPane(itemId: 'i1')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester
          .getSize(
            find
                .descendant(
                  of: find.byType(ItemDetailPane),
                  matching: find.byType(AspectRatio),
                )
                .first,
          )
          .height;
    }

    testWidgets('Given an 800 px high window, When the pane is shown, '
        'Then the photo is at most 40 percent of the window height', (
      tester,
    ) async {
      final height = await photoHeight(tester, _desktop);
      expect(height, lessThanOrEqualTo(_desktop.height * _photoFraction));
    });

    testWidgets('Given a very tall window, When the pane is shown, '
        'Then the photo never exceeds 360 px', (tester) async {
      final height = await photoHeight(tester, const Size(1280, 3000));
      expect(height, lessThanOrEqualTo(_maxPhotoHeight));
    });

    testWidgets('Given a phone, When the pane is shown, '
        'Then the photo keeps its 4:3 ratio under the cap', (tester) async {
      final height = await photoHeight(tester, _phone);
      // 412 px wide minus 2 x 16 padding -> 380 / (4/3) = 285.
      expect(height, closeTo(285, 1));
    });
  });

  group('Grid card height -- RQ-SCR-010', () {
    Future<double> cardHeight(WidgetTester tester, List<Item> items) async {
      _surface(tester, _phone);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            mediaStoreProvider.overrideWithValue(FakeMediaStore()),
            appSettingsProvider.overrideWith(
              (ref) => Stream.value(AppSettings.defaults),
            ),
          ],
          child: localizedApp(
            Scaffold(
              body: ItemCollectionView(
                items: items,
                layout: ListLayout.grid,
                onOpen: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester
          .getSize(find.byKey(ValueKey('item-card-${items.first.id}')))
          .height;
    }

    // v3.0 (RQ-SCR-012 / DEC-DOS-003): the warranty badge is overlaid on the photo,
    // so it no longer adds a line under it (replaces the v2.1 expectation).
    testWidgets('Given an item with a warranty badge, When shown in the '
        'grid, Then the badge sits on the photo and adds no height', (
      tester,
    ) async {
      final plain = await cardHeight(tester, [_item()]);
      await tester.pumpWidget(const SizedBox.shrink());
      final withBadge = await cardHeight(tester, [
        _item(warranty: DateTime.now().subtract(const Duration(days: 30))),
      ]);
      expect(withBadge, plain);
      final photo = tester.getRect(
        find.descendant(
          of: find.byKey(const ValueKey('item-card-i1')),
          matching: find.byType(AspectRatio),
        ),
      );
      final badge = tester.getRect(find.text('Warranty expired'));
      expect(photo.contains(badge.center), isTrue);
    });

    testWidgets('Given a grid of two columns, When shown, '
        'Then the text area is not taller than the name, value and padding', (
      tester,
    ) async {
      final plain = await cardHeight(tester, [_item()]);
      final thumb = tester
          .getSize(
            find.descendant(
              of: find.byKey(const ValueKey('item-card-i1')),
              matching: find.byType(AspectRatio),
            ),
          )
          .height;
      // Name line + 2 x 8 padding fit in well under 60 px (no value line
      // because the item has no price).
      expect(plain - thumb, lessThan(60));
    });

    testWidgets(
      'Given a text scale of 2, When items with a badge are shown in the grid, '
      'Then the cards do not overflow',
      (tester) async {
        _surface(tester, _phone);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              mediaStoreProvider.overrideWithValue(FakeMediaStore()),
              appSettingsProvider.overrideWith(
                (ref) => Stream.value(AppSettings.defaults),
              ),
            ],
            child: MediaQuery(
              data: const MediaQueryData(
                size: _phone,
                textScaler: TextScaler.linear(2),
              ),
              child: localizedApp(
                Scaffold(
                  body: ItemCollectionView(
                    items: [
                      _item(
                        warranty: DateTime.now().subtract(
                          const Duration(days: 30),
                        ),
                      ),
                    ],
                    layout: ListLayout.grid,
                    onOpen: (_) {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });
}
