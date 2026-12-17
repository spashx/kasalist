// RQ-SCR-001 / RQ-SCR-008 / RQ-SCR-010 / RQ-DOS-002 / RQ-SEL-001 / RQ-SEL-005 / DEC-SCR-005 / DEC-SCR-007 / DEC-DET-003 / DEC-DOS-002 / RQ-DSN-001
// Scrollable list or grid of the displayed items, with the tap and
// selection gestures.
// Generated with Claude Code

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_tokens.dart';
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
/// detail pane, DEC-SCR-005). Long-press and secondary tap enter selection mode
/// (RQ-SEL-001 / DEC-SCR-007). [currentId] highlights the item shown in the detail
/// pane.
class ItemCollectionView extends ConsumerWidget {
  const ItemCollectionView({
    super.key,
    required this.items,
    required this.layout,
    required this.onOpen,
    this.currentId,
    this.header,
  });

  final List<Item> items;
  final ListLayout layout;
  final ValueChanged<String> onOpen;
  final String? currentId;

  /// Optional widget scrolled above the items (dossier dashboard, DEC-DOS-002).
  final Widget? header;

  /// Maximum card width of the grid.
  static const double gridMaxExtent = SemanticTokens.layoutGridMaxExtent;
  static const double _gridSpacing = SemanticTokens.spaceSmall;
  static const double _gridPadding = SemanticTokens.spaceSmall;
  static const double _fabClearance = SemanticTokens.layoutFabClearance;

  // RQ-SEL-001 / RQ-SCR-008
  Widget _card(
    Item item,
    AppFormatters formatters,
    SelectionState selection,
    SelectionNotifier notifier,
    void Function(Item) tap,
    void Function(Item) enterSelection,
  ) {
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
  }

  // RQ-SEL-001 / RQ-SCR-008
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
      return LayoutBuilder(
        builder: (context, constraints) {
          // RQ-SCR-010 / DEC-DET-003: one row per list item, as tall as its
          // tallest card.
          final usable = constraints.maxWidth - 2 * _gridPadding;
          final columns = math.max(
            1,
            ((usable + _gridSpacing) / (gridMaxExtent + _gridSpacing)).ceil(),
          );
          final rowCount = (items.length / columns).ceil();
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              _gridPadding,
              _gridPadding,
              _gridPadding,
              _fabClearance,
            ),
            itemCount: rowCount + (header == null ? 0 : 1),
            itemBuilder: (context, index) {
              if (header != null && index == 0) return header!;
              final row = header == null ? index : index - 1;
              final cells = <Widget>[];
              for (var c = 0; c < columns; c++) {
                final index = row * columns + c;
                if (c > 0) cells.add(const SizedBox(width: _gridSpacing));
                cells.add(
                  Expanded(
                    child: index < items.length
                        ? _card(
                            items[index],
                            formatters,
                            selection,
                            notifier,
                            tap,
                            enterSelection,
                          )
                        : const SizedBox.shrink(),
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: _gridSpacing),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: cells,
                  ),
                ),
              );
            },
          );
        },
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: _fabClearance),
      itemCount: items.length + (header == null ? 0 : 1),
      itemBuilder: (context, index) {
        if (header != null && index == 0) return header!;
        final item = items[header == null ? index : index - 1];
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
