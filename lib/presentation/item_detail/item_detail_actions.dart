// RQ-OBJ-009 / RQ-OBJ-016 / RQ-OBJ-017 / RQ-DET-001 / RQ-DET-003 / D-100 / D-101 / D-71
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

/// Row of icon buttons Edit / Duplicate / Export / Delete -- RQ-DET-001.
///
/// [onDeleted] runs once the item has been deleted (RQ-OBJ-016).
class ItemDetailActions extends ConsumerWidget {
  const ItemDetailActions({super.key, required this.item, this.onDeleted});

  final Item item;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.edit_outlined),
          tooltip: l10n.commonEdit,
          onPressed: () => context.push(AppRoutes.itemEditOf(item.id)),
        ),
        IconButton(
          icon: const Icon(Icons.copy_outlined),
          tooltip: l10n.detailDuplicate,
          onPressed: () => _duplicate(context, ref),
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

  /// RQ-OBJ-017: copy the item, then edit the copy.
  Future<void> _duplicate(BuildContext context, WidgetRef ref) async {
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

  /// RQ-OBJ-016: confirm, delete the item and its media, then notify.
  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDeleteConfirmationDialog(context, 1);
    if (confirmed != true) return;
    await ref.read(deleteItemsUseCaseProvider).call([item.id]);
    onDeleted?.call();
  }
}

/// Decrypts [document] to a temporary file and opens it with the OS default
/// application; a failure is reported in a SnackBar -- RQ-DET-003 / D-71.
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
