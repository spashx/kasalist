// RQ-SEL-003 / RQ-SEL-004 / DEC-SEL-004 / DEC-SCR-007 / RQ-DSN-001
// Bottom sheet providing batch selection among the DISPLAYED items: all, by
// tag, by category, by room. Results are ADDED to the current selection.
// Generated with Claude Code (v2.0 changes)

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/entities/tag.dart';
import '../../common/l10n_extension.dart';
import '../selection_notifier.dart';
import '../tag_list_provider.dart';

/// Shows the "Select by..." sheet over [items], which MUST be the displayed
/// items -- RQ-SEL-003 / DEC-SCR-007.
void showFilterSelectSheet({
  required BuildContext context,
  required WidgetRef ref,
  required List<Item> items,
}) {
  showModalBottomSheet<void>(
    context: context,
    builder: (sheetContext) => _SelectSheet(items: items, ref: ref),
  );
}

// RQ-SEL-003 / RQ-SEL-004
class _SelectSheet extends StatelessWidget {
  const _SelectSheet({required this.items, required this.ref});

  final List<Item> items;
  final WidgetRef ref;

  static const double _padding = SemanticTokens.spaceDefault;

  // RQ-SEL-003 / RQ-SEL-004
  void _select(Iterable<Item> matching) => ref
      .read(selectionNotifierProvider.notifier)
      .selectAll(matching.map((item) => item.id));

  /// Opens a sub-list of [options] (label by id); [emptyText] when none.
  /// RQ-SEL-003 / RQ-SEL-004
  void _showSubList(
    BuildContext context, {
    required IconData icon,
    required Map<String, String> options,
    required String emptyText,
    required bool Function(Item item, String id) matches,
  }) {
    Navigator.of(context).pop();
    showModalBottomSheet<void>(
      context: context,
      builder: (sub) => SafeArea(
        child: options.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(_padding),
                child: Center(child: Text(emptyText)),
              )
            : ListView(
                shrinkWrap: true,
                children: [
                  for (final entry in options.entries)
                    ListTile(
                      leading: Icon(icon),
                      title: Text(entry.value),
                      onTap: () {
                        _select(items.where((i) => matches(i, entry.key)));
                        Navigator.of(sub).pop();
                      },
                    ),
                ],
              ),
      ),
    );
  }

  // RQ-SEL-003 / RQ-SEL-004
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(_padding),
            child: Text(
              l10n.homeSelectBy,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.select_all),
            title: Text(l10n.selectSheetAll),
            onTap: () {
              _select(items);
              Navigator.of(context).pop();
            },
          ),
          ListTile(
            leading: const Icon(Icons.label_outline),
            title: Text(l10n.selectSheetByTag),
            onTap: () {
              final names = {
                for (final t
                    in ref.read(tagListProvider).valueOrNull ?? const <Tag>[])
                  t.id: t.name,
              };
              final used = {for (final i in items) ...i.tagIds};
              _showSubList(
                context,
                icon: Icons.label,
                options: {
                  for (final e in names.entries)
                    if (used.contains(e.key)) e.key: e.value,
                },
                emptyText: l10n.selectSheetNoTags,
                matches: (item, id) => item.tagIds.contains(id),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: Text(l10n.selectSheetByCategory),
            onTap: () {
              final categories = {for (final i in items) i.category}.toList()
                ..sort();
              _showSubList(
                context,
                icon: Icons.category,
                options: {for (final c in categories) c: c},
                emptyText: l10n.selectSheetNoCategories,
                matches: (item, id) => item.category == id,
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.meeting_room_outlined),
            title: Text(l10n.selectSheetByRoom),
            onTap: () {
              final rooms = {
                for (final i in items)
                  if (i.room != null && i.room!.trim().isNotEmpty) i.room!,
              }.toList()..sort();
              _showSubList(
                context,
                icon: Icons.meeting_room,
                options: {for (final r in rooms) r: r},
                emptyText: l10n.selectSheetNoRooms,
                matches: (item, id) => item.room == id,
              );
            },
          ),
        ],
      ),
    );
  }
}
