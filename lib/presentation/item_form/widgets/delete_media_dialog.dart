// RQ-MED-004 / RQ-MED-006
// Confirmation dialog for removing photos or documents inside the item form.
// Generated with Claude Code

import 'package:flutter/material.dart';

import '../../common/l10n_extension.dart';

/// Asks the user to confirm removing [count] files from the item; the files
/// are only deleted when the item is saved (RQ-MED-006).
Future<bool> confirmMediaDeletion(BuildContext context, {int count = 1}) async {
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.deleteMediaTitle(count)),
      content: Text(l10n.deleteMediaBody),
      actions: [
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
    ),
  );
  return confirmed ?? false;
}
