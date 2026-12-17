// RQ-DET-004 / RQ-OBJ-009 / RQ-DET-001 / RQ-OBJ-016 / RQ-OBJ-017 / DEC-SCR-004 / DEC-DET-001
// Full-screen item detail (narrow layouts): app bar with the item actions.
// Generated with Claude Code

import '../../core/constants/app_breakpoints.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'item_detail_actions.dart';
import 'item_detail_pane.dart';
import 'item_detail_provider.dart';

/// Detail screen of one item -- RQ-DET-001 / DEC-SCR-004.
class ItemDetailScreen extends ConsumerWidget {
  const ItemDetailScreen({super.key, required this.itemId});

  final String itemId;

  // RQ-DET-001
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(itemDetailProvider(itemId)).value;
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
      body: ItemDetailPane(itemId: itemId, onDeleted: () => _close(context)),
    );
  }

  // RQ-DET-001
  void _close(BuildContext context) {
    if (context.canPop()) context.pop();
  }
}
