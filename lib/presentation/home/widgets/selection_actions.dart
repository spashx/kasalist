// RQ-SEL-004 / RQ-OBJ-010 / RQ-OBJ-011 / DEC-SEL-003 / DEC-SCR-007 / RQ-OBJ-022 / DEC-OBJ-014
// RQ-SEL-006 / DEC-SEL-005 / DEC-SEL-006 / DEC-OBJ-012
// Actions on the multi-selection shared by the app bar and the Delete key.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers/repository_providers.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/usecases/assign_items_attribute_use_case.dart';
import '../../common/l10n_extension.dart';
import '../../item_form/item_form_controller.dart';
import '../pending_deletion_notifier.dart';
import '../selected_item_provider.dart';
import '../selection_notifier.dart';
import 'batch_edit_dialogs.dart';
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

/// Attribute edits offered by the "Edit selection" menu -- RQ-SEL-006 / DEC-SEL-006.
enum SelectionEdit { room, category, tag }

/// Asks the value of [edit], applies it to every selected item, leaves
/// selection mode and confirms the number of updated items; items pending
/// deletion are skipped -- RQ-SEL-006 / DEC-SEL-005 / DEC-SEL-006 /
/// RQ-OBJ-022 / DEC-OBJ-012.
Future<void> editSelection(
  BuildContext context,
  WidgetRef ref,
  SelectionEdit edit,
) async {
  final selection = ref.read(selectionNotifierProvider);
  if (!selection.isActive || selection.count == 0) return;
  final assignment = await _askAssignment(context, ref, edit);
  if (assignment == null || !context.mounted) return;
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  try {
    final count = await ref
        .read(assignItemsAttributeUseCaseProvider)
        .call(
          selection.selectedIds.toList(),
          assignment,
          isPendingDeletion: (id) =>
              ref.read(pendingDeletionNotifierProvider).contains(id),
        );
    ref.read(selectionNotifierProvider.notifier).cancel();
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.selectionItemsUpdated(count))),
    );
  } catch (error) {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.commonError(error.toString()))),
    );
  }
}

/// Opens the dialog of [edit]; null when cancelled -- RQ-SEL-006 / DEC-SEL-006.
Future<ItemAttributeAssignment?> _askAssignment(
  BuildContext context,
  WidgetRef ref,
  SelectionEdit edit,
) async {
  if (edit == SelectionEdit.tag) {
    final tagId = await showAssignTagDialog(context);
    return tagId == null ? null : TagAssignment(tagId);
  }
  final l10n = context.l10n;
  final isRoom = edit == SelectionEdit.room;
  final options = await _existingValues(
    ref,
    isRoom ? (item) => item.room ?? '' : (item) => item.category,
  );
  if (!context.mounted) return null;
  final value = await showAssignValueDialog(
    context,
    title: isRoom ? l10n.selectionAssignRoom : l10n.selectionAssignCategory,
    label: isRoom ? l10n.fieldRoom : l10n.fieldCategory,
    options: options,
  );
  if (value == null) return null;
  return isRoom ? RoomAssignment(value) : CategoryAssignment(value);
}

/// Suggestions of RQ-OBJ-018 for the assign dialogs -- RQ-SEL-006 / DEC-SEL-006.
Future<List<String>> _existingValues(
  WidgetRef ref,
  String Function(Item item) attribute,
) async {
  final items = await ref.read(itemRepositoryProvider).watchItems().first;
  return ItemFormController.distinctSorted(items.map(attribute));
}
