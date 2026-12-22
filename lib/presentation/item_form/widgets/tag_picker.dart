// RQ-OBJ-008 / RQ-TAG-005 / DEC-OBJ-004 / DEC-SCR-012 / RQ-DSN-001
// Tag picker widget: displays all existing tags as selectable chips.
// Allows inline creation of a new tag via an AlertDialog.
// Generated with Claude Code (v2.0 changes)

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../domain/entities/tag.dart';
import '../../../domain/validation/tag_validation.dart';
import '../../../data/providers/repository_providers.dart';
import '../../common/l10n_extension.dart';

// ---------------------------------------------------------------------------
// Constants
// ---------------------------------------------------------------------------

const _uuid = Uuid();

// ---------------------------------------------------------------------------
// Internal stream provider -- scoped to this file
// ---------------------------------------------------------------------------

/// Exposes TagRepository.watchTags as an [AsyncValue] for [TagPicker].
final _tagListProvider = StreamProvider.autoDispose<List<Tag>>((ref) {
  return ref.watch(tagRepositoryProvider).watchTags();
});

// ---------------------------------------------------------------------------
// Widget
// ---------------------------------------------------------------------------

/// Inline tag selection and creation widget -- RQ-OBJ-008 / DEC-OBJ-004.
///
/// Displays all existing tags as toggle chips. Selected tags (by id) are
/// highlighted. A "New tag..." chip opens an [AlertDialog] for inline creation.
///
/// [selectedTagIds] -- currently selected tag ids.
/// [onToggle]       -- called when the user taps an existing tag chip.
/// [onTagCreated]   -- called after a new tag is persisted; receives the new tag.
class TagPicker extends ConsumerWidget {
  const TagPicker({
    super.key,
    required this.selectedTagIds,
    required this.onToggle,
    required this.onTagCreated,
  });

  final List<String> selectedTagIds;
  final void Function(String tagId, bool selected) onToggle;
  final void Function(Tag tag) onTagCreated;

  // RQ-OBJ-008
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tagsAsync = ref.watch(_tagListProvider);

    return tagsAsync.when(
      loading: () => const SizedBox(
        height: SemanticTokens.layoutRowCompact,
        child: Center(
          child: CircularProgressIndicator(
            strokeWidth: SemanticTokens.strokeEmphasis,
          ),
        ),
      ),
      error: (_, stack) => const SizedBox.shrink(),
      data: (tags) => Wrap(
        spacing: SemanticTokens.spaceSmall,
        runSpacing: SemanticTokens.spaceTight,
        children: [
          ...sortTagsByName(tags).map(
            (tag) => FilterChip(
              label: Text(tag.name),
              selected: selectedTagIds.contains(tag.id),
              onSelected: (selected) => onToggle(tag.id, selected),
            ),
          ),
          ActionChip(
            avatar: const Icon(Icons.add, size: SemanticTokens.iconSmall),
            label: Text(context.l10n.tagPickerNew),
            onPressed: () => _showCreateTagDialog(context, ref, tags),
          ),
        ],
      ),
    );
  }

  // RQ-OBJ-008
  Future<void> _showCreateTagDialog(
    BuildContext context,
    WidgetRef ref,
    List<Tag> tags,
  ) async {
    final nameController = TextEditingController();
    try {
      await _showDialog(context, ref, tags, nameController);
    } finally {
      nameController.dispose();
    }
  }

  // RQ-OBJ-008
  Future<void> _showDialog(
    BuildContext context,
    WidgetRef ref,
    List<Tag> tags,
    TextEditingController nameController,
  ) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) {
        String? errorText;
        return StatefulBuilder(
          builder: (sbContext, setState) => AlertDialog(
            title: Text(context.l10n.tagEditNewTitle),
            content: TextField(
              controller: nameController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: context.l10n.tagNameLabel,
                errorText: errorText,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(sbContext).pop(),
                child: Text(context.l10n.commonCancel),
              ),
              TextButton(
                onPressed: () async {
                  final name = nameController.text.trim();
                  if (name.isEmpty) {
                    setState(() => errorText = context.l10n.tagNameEmpty);
                    return;
                  }
                  if (!isTagNameAvailable(name, tags)) {
                    setState(() => errorText = context.l10n.tagNameDuplicate);
                    return;
                  }
                  final newTag = Tag(id: _uuid.v4(), name: name);
                  await ref.read(tagRepositoryProvider).saveTag(newTag);
                  onTagCreated(newTag);
                  if (sbContext.mounted) Navigator.of(sbContext).pop();
                },
                child: Text(context.l10n.commonCreate),
              ),
            ],
          ),
        );
      },
    );
  }
}
