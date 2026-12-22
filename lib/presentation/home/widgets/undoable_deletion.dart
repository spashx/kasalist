// RQ-OBJ-022 / DEC-OBJ-012 / DEC-OBJ-014 / RQ-DSN-001
// Shared entry point of a confirmed deletion: hides the items, offers Undo in
// a snack bar for the undo delay, then lets PendingDeletionNotifier delete.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/usecases/delete_items_use_case.dart';
import '../../common/l10n_extension.dart';
import '../pending_deletion_notifier.dart';

/// Schedules the deletion of the confirmed [itemIds] and shows the Undo snack
/// bar for [deletionUndoDelay] -- RQ-OBJ-022 / DEC-OBJ-014.
///
/// Call it while [context] is still mounted; the snack bar goes to the
/// nearest (root) messenger, so it stays visible after a detail screen closes.
void scheduleUndoableDeletion(
  BuildContext context,
  WidgetRef ref,
  List<String> itemIds,
) {
  if (itemIds.isEmpty) return;
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final notifier = ref.read(pendingDeletionNotifierProvider.notifier);
  final deletion = notifier.schedule(itemIds);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(l10n.itemsDeletedMessage(itemIds.length)),
        duration: deletionUndoDelay,
        // The SDK keeps a snack bar with an action until dismissed unless
        // persist is false (DEC-OBJ-014).
        persist: false,
        action: SnackBarAction(
          label: l10n.commonUndo,
          onPressed: () => notifier.undo(deletion),
        ),
      ),
    );
}
