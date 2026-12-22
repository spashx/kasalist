// RQ-MED-013 / DEC-MED-015 / RQ-DSN-001 / ADR-DSN-001
// Bottom sheet asking where the shared files go: a new item or an existing one.
// Generated with Claude Code

import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';
import '../common/l10n_extension.dart';

/// Destination of shared files -- RQ-MED-013 / DEC-MED-015.
enum SharedFileTarget { newItem, existingItem }

/// Shows the destination choice; null when dismissed -- RQ-MED-013 /
/// DEC-MED-015.
Future<SharedFileTarget?> showSharedFileTargetSheet(BuildContext context) {
  const double titlePadding = SemanticTokens.spaceMedium;
  return showModalBottomSheet<SharedFileTarget>(
    context: context,
    builder: (sheetContext) {
      final l10n = sheetContext.l10n;
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: titlePadding),
              child: Text(
                l10n.sharedFilesTargetTitle,
                style: Theme.of(sheetContext).textTheme.titleMedium,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.add_box_outlined),
              title: Text(l10n.sharedFilesNewItem),
              onTap: () =>
                  Navigator.of(sheetContext).pop(SharedFileTarget.newItem),
            ),
            ListTile(
              leading: const Icon(Icons.inventory_2_outlined),
              title: Text(l10n.sharedFilesExistingItem),
              onTap: () =>
                  Navigator.of(sheetContext).pop(SharedFileTarget.existingItem),
            ),
          ],
        ),
      );
    },
  );
}
