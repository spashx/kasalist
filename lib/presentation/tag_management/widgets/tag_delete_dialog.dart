// RQ-TAG-003 / RQ-TAG-004 / DEC-TAG-006
// Confirmation dialog for deleting a tag.
// Fetches and displays the number of items affected (RQ-TAG-003) before
// the user confirms. Deletion cascade is handled by the DB (RQ-TAG-004).
// Model: Claude Opus 4.6

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers/repository_providers.dart';
import '../../../domain/entities/tag.dart';
import '../tag_management_notifier.dart';
import '../../common/l10n_extension.dart';

// ---------------------------------------------------------------------------
// Constants
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// Public API
// ---------------------------------------------------------------------------

/// Shows a confirmation dialog before deleting [tag] -- RQ-TAG-003 / DEC-TAG-006.
///
/// Fetches the item count referencing the tag, displays the impact warning,
/// and on confirmation calls [TagManagementNotifier.deleteTag].
///
/// Returns `true` when the tag was deleted, `false` or `null` otherwise.
Future<bool?> showTagDeleteDialog(
  BuildContext context,
  WidgetRef ref,
  Tag tag,
) async {
  final itemCount = await ref
      .read(tagRepositoryProvider)
      .getItemCountForTag(tag.id);

  if (!context.mounted) return null;

  final content = itemCount > 0
      ? context.l10n.tagDeleteUsed(itemCount, tag.name)
      : context.l10n.tagDeleteUnused(tag.name);

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text(context.l10n.tagDeleteTitle),
        content: Text(content),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.l10n.commonDelete),
          ),
        ],
      );
    },
  );

  if (confirmed == true) {
    await ref.read(tagManagementNotifierProvider.notifier).deleteTag(tag.id);
    return true;
  }

  return false;
}
