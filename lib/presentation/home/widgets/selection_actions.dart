// RQ-SEL-004 / RQ-OBJ-010 / RQ-OBJ-011 / D-30 / D-103
// Actions on the multi-selection shared by the app bar and the Delete key.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers/media_providers.dart';
import '../selected_item_provider.dart';
import '../selection_notifier.dart';
import 'delete_confirmation_dialog.dart';

/// Confirms then deletes the selected items (rows then media files, D-88),
/// and leaves selection mode -- RQ-OBJ-011 / RQ-SEL-004.
Future<void> deleteSelectedItems(BuildContext context, WidgetRef ref) async {
  final selection = ref.read(selectionNotifierProvider);
  if (!selection.isActive || selection.count == 0) return;
  final confirmed = await showDeleteConfirmationDialog(
    context,
    selection.count,
  );
  if (confirmed != true) return;
  final ids = selection.selectedIds.toList();
  await ref.read(deleteItemsUseCaseProvider).call(ids);
  if (ids.contains(ref.read(selectedItemIdProvider))) {
    ref.read(selectedItemIdProvider.notifier).clear();
  }
  ref.read(selectionNotifierProvider.notifier).cancel();
}
