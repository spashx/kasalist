// RQ-DET-004 / RQ-OBJ-009 / RQ-DET-001 / RQ-OBJ-016 / RQ-OBJ-017 / DEC-SCR-004 / DEC-DET-001
// RQ-DET-007 / RQ-NFR-007 / DEC-DET-005 / DEC-DET-006 / DEC-DET-008
// Full-screen item detail (narrow layouts): app bar with the item actions,
// previous / next bottom bar and keyboard shortcuts.
// Generated with Claude Code

import '../../core/constants/app_breakpoints.dart';
import '../../core/router/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/item.dart';
import 'adjacent_item_navigation.dart';
import 'adjacent_items_provider.dart';
import 'item_detail_actions.dart';
import 'item_detail_pane.dart';
import 'item_detail_provider.dart';
import 'item_detail_shortcuts.dart';

/// Detail screen of one item -- RQ-DET-001 / DEC-SCR-004.
class ItemDetailScreen extends ConsumerWidget {
  const ItemDetailScreen({super.key, required this.itemId});

  final String itemId;

  // RQ-DET-001
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(itemDetailProvider(itemId)).value;
    final hasNeighbours = !ref.watch(adjacentItemsProvider(itemId)).isEmpty;
    void navigate(String id) => _navigate(context, id);
    // RQ-NFR-007 / DEC-DET-008: the autofocused node receives the shortcuts.
    return ItemDetailShortcuts(
      itemId: itemId,
      onNavigate: navigate,
      child: Focus(
        autofocus: true,
        child: _scaffold(context, item, navigate, hasNeighbours),
      ),
    );
  }

  // RQ-DET-001 / RQ-DET-007 / DEC-DET-006
  Widget _scaffold(
    BuildContext context,
    Item? item,
    ValueChanged<String> navigate,
    bool hasNeighbours,
  ) {
    return Scaffold(
      appBar: AppBar(
        // RQ-DET-004: the name may use two lines and the actions collapse on
        // narrow windows so that it stays readable.
        title: Text(
          item?.name ?? '',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        actions: [
          if (item != null)
            ItemDetailActions(
              item: item,
              onDeleted: () => _close(context),
              compact:
                  MediaQuery.sizeOf(context).width <
                  AppBreakpoints.compactActions,
            ),
        ],
      ),
      body: ItemDetailPane(
        itemId: itemId,
        onDeleted: () => _close(context),
        onNavigate: navigate,
      ),
      // RQ-DET-007 / DEC-DET-006: the bottom bar keeps the app bar width for
      // the two-line title (RQ-DET-004).
      bottomNavigationBar: hasNeighbours
          ? BottomAppBar(
              child: AdjacentItemButtons(
                itemId: itemId,
                onNavigate: navigate,
                spread: true,
              ),
            )
          : null,
    );
  }

  /// Replaces this detail route by the one of [id], so that Back returns to
  /// the list -- RQ-DET-007 / DEC-DET-005.
  void _navigate(BuildContext context, String id) =>
      context.pushReplacement(AppRoutes.itemDetailOf(id));

  // RQ-DET-001
  void _close(BuildContext context) {
    if (context.canPop()) context.pop();
  }
}
