// RQ-SEL-001 / RQ-SEL-002 / RQ-SEL-003 / RQ-SEL-004 / RQ-EXP-004 / DEC-SCR-007
// RQ-SEL-006 / DEC-SEL-006
// App bar shown while items are selected: cancel, count, select by, edit,
// export, delete.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/l10n_extension.dart';
import '../../export/export_flow.dart';
import '../displayed_items_provider.dart';
import '../selection_notifier.dart';
import 'filter_select_sheet.dart';
import 'selection_actions.dart';

/// Selection-mode app bar -- RQ-SEL-004.
class SelectionAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const SelectionAppBar({super.key});

  // RQ-SEL-004
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  // RQ-SEL-004
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final selection = ref.watch(selectionNotifierProvider);
    return AppBar(
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      leading: IconButton(
        icon: const Icon(Icons.close),
        tooltip: l10n.homeCancelSelection,
        onPressed: () => ref.read(selectionNotifierProvider.notifier).cancel(),
      ),
      title: Text(l10n.homeSelectedCount(selection.count)),
      actions: [
        IconButton(
          icon: const Icon(Icons.filter_list),
          tooltip: l10n.homeSelectBy,
          onPressed: () => showFilterSelectSheet(
            context: context,
            ref: ref,
            items: ref.read(displayedItemsProvider).valueOrNull ?? const [],
          ),
        ),
        // RQ-SEL-006 / DEC-SEL-006: batch room / category / tag assignment.
        PopupMenuButton<SelectionEdit>(
          icon: const Icon(Icons.edit_note),
          tooltip: l10n.selectionEditMenu,
          enabled: selection.count > 0,
          onSelected: (edit) => editSelection(context, ref, edit),
          itemBuilder: (_) => [
            PopupMenuItem(
              value: SelectionEdit.room,
              child: Text(l10n.selectionAssignRoom),
            ),
            PopupMenuItem(
              value: SelectionEdit.category,
              child: Text(l10n.selectionAssignCategory),
            ),
            PopupMenuItem(
              value: SelectionEdit.tag,
              child: Text(l10n.selectionAddTag),
            ),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.ios_share_outlined),
          tooltip: l10n.homeExportSelected,
          onPressed: selection.count > 0
              ? () => startExportFlow(
                  context,
                  ref,
                  selection.selectedIds.toList(),
                )
              : null,
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: l10n.homeDeleteSelected,
          onPressed: () => deleteSelectedItems(context, ref),
        ),
      ],
    );
  }
}
