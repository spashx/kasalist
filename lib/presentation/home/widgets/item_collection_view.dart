// RQ-SCR-001 / RQ-SCR-008 / RQ-SEL-001 / RQ-SEL-005 / D-101 / D-103
// Scrollable list or grid of the displayed items, with the tap and
// selection gestures.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/formatting/app_formatters.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../domain/entities/app_settings.dart';
import '../../../domain/entities/item.dart';
import '../../common/l10n_extension.dart';
import '../selection_notifier.dart';
import 'item_grid_card.dart';
import 'item_list_tile.dart';

/// List or grid (per [layout]) of [items] -- RQ-SCR-008.
///
/// Tap: toggles in selection mode, otherwise calls [onOpen] (navigation or
/// detail pane, D-101). Long-press and secondary tap enter selection mode
/// (RQ-SEL-001 / D-103). [currentId] highlights the item shown in the detail
/// pane.
class ItemCollectionView extends ConsumerWidget {
  const ItemCollectionView({
    super.key,
    required this.items,
    required this.layout,
    required this.onOpen,
    this.currentId,
  });

  final List<Item> items;
  final ListLayout layout;
  final ValueChanged<String> onOpen;
  final String? currentId;

  /// Maximum card width of the grid.
  static const double gridMaxExtent = 220;
  static const double _gridSpacing = 8;
  static const double _gridPadding = 8;
  static const double _cardTextHeight = 96;
  static const double _fabClearance = 88;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(selectionNotifierProvider);
    final notifier = ref.read(selectionNotifierProvider.notifier);
    final currency =
        ref.watch(appSettingsProvider).valueOrNull?.currencyCode ??
        SupportedCurrencies.defaultCode;
    final formatters = AppFormatters(context.l10n.localeName, currency);

    void tap(Item item) =>
        selection.isActive ? notifier.toggleItem(item.id) : onOpen(item.id);
    void enterSelection(Item item) {
      if (selection.isActive) return;
      notifier.enterSelectionMode(item.id);
    }

    if (layout == ListLayout.grid) {
      return GridView.builder(
        padding: const EdgeInsets.fromLTRB(
          _gridPadding,
          _gridPadding,
          _gridPadding,
          _fabClearance,
        ),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: gridMaxExtent,
          mainAxisSpacing: _gridSpacing,
          crossAxisSpacing: _gridSpacing,
          mainAxisExtent:
              gridMaxExtent / ItemGridCard.thumbnailAspect + _cardTextHeight,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return ItemGridCard(
            item: item,
            formatters: formatters,
            isSelectionActive: selection.isActive,
            isSelected: selection.selectedIds.contains(item.id),
            isCurrent: item.id == currentId,
            onTap: () => tap(item),
            onLongPress: () => enterSelection(item),
            onSecondaryTap: () => enterSelection(item),
          );
        },
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: _fabClearance),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return ItemListTile(
          item: item,
          formatters: formatters,
          isSelectionActive: selection.isActive,
          isSelected: selection.selectedIds.contains(item.id),
          isCurrent: item.id == currentId,
          onTap: () => tap(item),
          onLongPress: () => enterSelection(item),
          onSecondaryTap: () => enterSelection(item),
        );
      },
    );
  }
}
