// RQ-SEL-004 / RQ-OBJ-010 / RQ-OBJ-011 / DEC-SEL-003 / DEC-SCR-007 / RQ-OBJ-022 / DEC-OBJ-014
// Actions on the multi-selection shared by the app bar and the Delete key.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../selected_item_provider.dart';
import '../selection_notifier.dart';
import 'delete_confirmation_dialog.dart';
import 'undoable_deletion.dart';

/// Confirms then deletes the selected items (rows then media files, DEC-MED-010),
/// and leaves selection mode -- RQ-OBJ-011 / RQ-SEL-004. The deletion is
/// undoable for the undo delay (RQ-OBJ-022 / DEC-OBJ-014).
Future<void> deleteSelectedItems(BuildContext context, WidgetRef ref) async {
  final selection = ref.read(selectionNotifierProvider);
  if (!selection.isActive || selection.count == 0) return;
  final confirmed = await showDeleteConfirmationDialog(
    context,
    selection.count,
  );
  if (confirmed != true || !context.mounted) return;
  final ids = selection.selectedIds.toList();
  scheduleUndoableDeletion(context, ref, ids);
  if (ids.contains(ref.read(selectedItemIdProvider))) {
    ref.read(selectedItemIdProvider.notifier).clear();
  }
  ref.read(selectionNotifierProvider.notifier).cancel();
}
