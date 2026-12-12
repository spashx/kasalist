// RQ-OBJ-009 / RQ-DET-001 / RQ-OBJ-016 / RQ-OBJ-017 / D-100
// Full-screen item detail (narrow layouts): app bar with the item actions.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'item_detail_actions.dart';
import 'item_detail_pane.dart';
import 'item_detail_provider.dart';

/// Detail screen of one item -- RQ-DET-001 / D-100.
class ItemDetailScreen extends ConsumerWidget {
  const ItemDetailScreen({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(itemDetailProvider(itemId)).value;
    return Scaffold(
      appBar: AppBar(
        title: Text(item?.name ?? ''),
        actions: [
          if (item != null)
            ItemDetailActions(item: item, onDeleted: () => _close(context)),
        ],
      ),
      body: ItemDetailPane(itemId: itemId, onDeleted: () => _close(context)),
    );
  }

  void _close(BuildContext context) {
    if (context.canPop()) context.pop();
  }
}
