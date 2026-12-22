// RQ-OBJ-011 / DEC-SEL-003
// Confirmation dialog shown before deleting selected items.
// Displays the count of items to be deleted and offers Cancel / Delete actions.
// Model: Claude Opus 4.6

import 'package:flutter/material.dart';
import '../../common/l10n_extension.dart';

// ---------------------------------------------------------------------------
// Constants
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// Public API
// ---------------------------------------------------------------------------

/// Shows a confirmation dialog for deleting [count] items -- RQ-OBJ-011 / DEC-SEL-003.
///
/// Returns `true` when the user confirms deletion, `false` or `null` otherwise.
Future<bool?> showDeleteConfirmationDialog(BuildContext context, int count) {
  assert(count > 0, 'count must be positive');

  final l10n = context.l10n;
  final title = l10n.deleteItemsTitle(count);
  final content = l10n.deleteItemsBody(count);

  return showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      );
    },
  );
}
