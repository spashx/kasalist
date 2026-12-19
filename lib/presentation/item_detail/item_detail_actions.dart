// RQ-OBJ-009 / RQ-OBJ-016 / RQ-OBJ-017 / RQ-DET-001 / RQ-DET-003 / RQ-DET-004 / DEC-SCR-004 / DEC-SCR-005 / DEC-NFR-021 / DEC-DET-001
// RQ-OBJ-022 / DEC-OBJ-014 / RQ-NFR-007 / DEC-DET-008
// Actions of the detail view: edit, duplicate, export, delete, open document.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_routes.dart';
import '../../data/providers/export_providers.dart';
import '../../data/providers/media_providers.dart';
import '../../domain/entities/item.dart';
import '../../domain/entities/media_attachment.dart';
import '../common/l10n_extension.dart';
import '../export/export_flow.dart';
import '../home/widgets/delete_confirmation_dialog.dart';
import '../home/widgets/undoable_deletion.dart';

// Actions of the overflow menu in compact mode (RQ-DET-004).
enum _DetailAction { duplicate, export, delete }

/// Row of icon buttons Edit / Duplicate / Export / Delete -- RQ-DET-001.
///
/// [onDeleted] runs once the item has been deleted (RQ-OBJ-016).
class ItemDetailActions extends ConsumerWidget {
  const ItemDetailActions({
    super.key,
    required this.item,
    this.onDeleted,
    this.compact = false,
  });

  final Item item;
  final VoidCallback? onDeleted;

  /// When true only Edit stays visible; Duplicate, Export and Delete move
  /// into an overflow menu (RQ-DET-004 / DEC-DET-001).
  final bool compact;

  // RQ-OBJ-016 / RQ-DET-001
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final edit = IconButton(
      icon: const Icon(Icons.edit_outlined),
      tooltip: l10n.commonEdit,
      onPressed: () => context.push(AppRoutes.itemEditOf(item.id)),
    );
    if (compact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          edit,
          PopupMenuButton<_DetailAction>(
            tooltip: l10n.commonMore,
            onSelected: (action) => switch (action) {
              _DetailAction.duplicate => duplicateItem(context, ref, item),
              _DetailAction.export => startExportFlow(context, ref, [item.id]),
              _DetailAction.delete => _delete(context, ref),
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _DetailAction.duplicate,
                child: Text(l10n.detailDuplicate),
              ),
              PopupMenuItem(
                value: _DetailAction.export,
                child: Text(l10n.detailExport),
              ),
              PopupMenuItem(
                value: _DetailAction.delete,
                child: Text(l10n.commonDelete),
              ),
            ],
          ),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        edit,
        IconButton(
          icon: const Icon(Icons.copy_outlined),
          tooltip: l10n.detailDuplicate,
          onPressed: () => duplicateItem(context, ref, item),
        ),
        IconButton(
          icon: const Icon(Icons.ios_share),
          tooltip: l10n.detailExport,
          onPressed: () => startExportFlow(context, ref, [item.id]),
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: l10n.commonDelete,
          onPressed: () => _delete(context, ref),
        ),
      ],
    );
  }

  /// RQ-OBJ-016 / RQ-OBJ-022: confirm, schedule the undoable deletion of the
  /// item and its media (DEC-OBJ-014), then notify so the detail closes.
  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDeleteConfirmationDialog(context, 1);
    if (confirmed != true || !context.mounted) return;
    scheduleUndoableDeletion(context, ref, [item.id]);
    onDeleted?.call();
  }
}

/// RQ-OBJ-017: copies [item], then opens the edit form of the copy; shared by
/// the Duplicate action and the Ctrl+D shortcut (RQ-NFR-007 / DEC-DET-008).
Future<void> duplicateItem(
  BuildContext context,
  WidgetRef ref,
  Item item,
) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  try {
    final copy = await ref
        .read(duplicateItemUseCaseProvider)
        .call(item, copyName: l10n.itemFormCopyName(item.name));
    if (!context.mounted) return;
    await context.push(AppRoutes.itemEditOf(copy.id));
  } catch (error) {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.commonError(error.toString()))),
    );
  }
}

/// Decrypts [document] to a temporary file and opens it with the OS default
/// application; a failure is reported in a SnackBar -- RQ-DET-003 / DEC-NFR-021.
Future<void> openDocument(
  BuildContext context,
  WidgetRef ref,
  MediaAttachment document,
) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  try {
    final path = await ref
        .read(mediaStoreProvider)
        .exportToTemp(document.storageKey, fileName: document.fileName);
    await ref.read(documentOpenerProvider).open(path);
  } catch (error) {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.exportOpenFailed(error.toString()))),
    );
  }
}
