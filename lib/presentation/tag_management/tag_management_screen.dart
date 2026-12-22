// RQ-TAG-001 / RQ-TAG-002 / RQ-TAG-003 / RQ-TAG-004 / RQ-TAG-005 / RQ-TAG-006 / DEC-TAG-004 / DEC-SCR-012
// Tag management screen: reactive list of all tags with create, rename,
// and delete capabilities. Entry point from HomeScreen AppBar (DEC-TAG-003).
// Generated with Claude Code (v2.0 changes)

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/providers/repository_providers.dart';
import '../../domain/entities/tag.dart';
import '../../domain/validation/tag_validation.dart';
import '../home/tag_list_provider.dart';
import 'tag_management_notifier.dart';
import 'widgets/tag_delete_dialog.dart';
import 'widgets/tag_edit_dialog.dart';
import '../common/l10n_extension.dart';

// ---------------------------------------------------------------------------
// Constants
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// Screen
// ---------------------------------------------------------------------------

/// Tag management screen listing all tags with CRUD support -- RQ-TAG-001 / DEC-TAG-004.
///
/// Watches [tagListProvider] for the reactive tag list. Mutations go through
/// [TagManagementNotifier] (DEC-TAG-001). Errors surface via SnackBar.
class TagManagementScreen extends ConsumerWidget {
  const TagManagementScreen({super.key});

  // RQ-TAG-001
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tagsAsync = ref.watch(tagListProvider);

    // -- Phase 3 / DEC-TAG-006: listen for mutation errors and show SnackBar.
    ref.listen<AsyncValue<void>>(tagManagementNotifierProvider, (_, next) {
      if (next is AsyncError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.tagsOperationFailed('${next.error}')),
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.tagsTitle)),
      body: tagsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) =>
            Center(child: Text(context.l10n.commonError('$err'))),
        data: (tags) {
          if (tags.isEmpty) {
            return Center(child: Text(context.l10n.tagsEmpty));
          }
          final sorted = sortTagsByName(tags);
          final usage = ref.watch(tagUsageProvider).valueOrNull ?? const {};
          return ListView.builder(
            itemCount: sorted.length,
            itemBuilder: (context, index) => _TagTile(
              tag: sorted[index],
              allTags: sorted,
              usageCount: usage[sorted[index].id] ?? 0,
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: context.l10n.tagsCreate,
        onPressed: () => _onCreateTag(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Opens the create-tag dialog and saves the result -- RQ-TAG-002 / DEC-TAG-005.
  Future<void> _onCreateTag(BuildContext context, WidgetRef ref) async {
    final tags = ref.read(tagListProvider).valueOrNull ?? const <Tag>[];
    final name = await showTagEditDialog(context, tags: tags);
    if (name == null || name.isEmpty) return;

    final tag = Tag(id: const Uuid().v4(), name: name);
    await ref.read(tagManagementNotifierProvider.notifier).saveTag(tag);
  }
}

// ---------------------------------------------------------------------------
// Tag tile
// ---------------------------------------------------------------------------

/// One row in the tag list -- RQ-TAG-001 / DEC-TAG-004.
///
/// Trailing actions: rename (DEC-TAG-005) and delete (DEC-TAG-006).
class _TagTile extends ConsumerWidget {
  const _TagTile({
    required this.tag,
    required this.allTags,
    required this.usageCount,
  });

  final Tag tag;
  final List<Tag> allTags;

  /// Number of items using [tag] -- RQ-TAG-006.
  final int usageCount;

  // RQ-TAG-001
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      leading: const Icon(Icons.label),
      title: Text(tag.name),
      subtitle: Text(context.l10n.tagsUsage(usageCount)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: context.l10n.tagsRename,
            onPressed: () => _onRenameTag(context, ref),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: context.l10n.tagsDelete,
            onPressed: () => _onDeleteTag(context, ref),
          ),
        ],
      ),
    );
  }

  /// Fetches item count, opens rename dialog, and saves -- DEC-TAG-005 / RQ-TAG-003.
  Future<void> _onRenameTag(BuildContext context, WidgetRef ref) async {
    final itemCount = await ref
        .read(tagRepositoryProvider)
        .getItemCountForTag(tag.id);
    if (!context.mounted) return;

    final newName = await showTagEditDialog(
      context,
      tags: allTags,
      existing: tag,
      itemCount: itemCount,
    );
    if (newName == null || newName.isEmpty) return;

    final updated = tag.copyWith(name: newName);
    await ref.read(tagManagementNotifierProvider.notifier).saveTag(updated);
  }

  /// Opens the delete confirmation dialog -- DEC-TAG-006 / RQ-TAG-003 / RQ-TAG-004.
  Future<void> _onDeleteTag(BuildContext context, WidgetRef ref) async {
    await showTagDeleteDialog(context, ref, tag);
  }
}
