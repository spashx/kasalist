// RQ-SEL-006 / DEC-SEL-006 / RQ-OBJ-018 / RQ-OBJ-008 / RQ-DSN-001
// RQ-INV-001 / DEC-INV-005: value dialog reused to choose the inventoried room.
// Dialogs choosing the room, category or tag assigned to the selection.
// Generated with Claude Code

import 'package:flutter/material.dart';

import '../../common/l10n_extension.dart';
import '../../item_form/widgets/autocomplete_text_field.dart';
import '../../item_form/widgets/tag_picker.dart';

/// Asks a free-text value with suggestions [options] (rooms or categories);
/// returns the trimmed value, or null when cancelled -- RQ-SEL-006 / DEC-SEL-006.
///
/// Apply stays disabled while the value is blank (RQ-OBJ-001: the category is
/// mandatory; an empty room is not an assignment). [confirmLabel] replaces
/// "Apply" (RQ-INV-001 / DEC-INV-005).
Future<String?> showAssignValueDialog(
  BuildContext context, {
  required String title,
  required String label,
  required List<String> options,
  String? confirmLabel,
}) {
  return showDialog<String>(
    context: context,
    builder: (dialogContext) {
      var value = '';
      return StatefulBuilder(
        builder: (context, setState) {
          final trimmed = value.trim();
          return AlertDialog(
            title: Text(title),
            content: AutocompleteTextField(
              initialText: '',
              label: label,
              options: options,
              textInputAction: TextInputAction.done,
              onChanged: (text) => setState(() => value = text),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(context.l10n.commonCancel),
              ),
              TextButton(
                onPressed: trimmed.isEmpty
                    ? null
                    : () => Navigator.of(dialogContext).pop(trimmed),
                child: Text(confirmLabel ?? context.l10n.selectionApply),
              ),
            ],
          );
        },
      );
    },
  );
}

/// Asks one tag (existing or created inline with [TagPicker]); returns its
/// id, or null when cancelled -- RQ-SEL-006 / DEC-SEL-006 / RQ-OBJ-008.
Future<String?> showAssignTagDialog(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (dialogContext) {
      String? tagId;
      return StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(context.l10n.selectionAddTag),
          content: SingleChildScrollView(
            child: TagPicker(
              selectedTagIds: [?tagId],
              onToggle: (id, selected) =>
                  setState(() => tagId = selected ? id : null),
              onTagCreated: (tag) => setState(() => tagId = tag.id),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(context.l10n.commonCancel),
            ),
            TextButton(
              onPressed: tagId == null
                  ? null
                  : () => Navigator.of(dialogContext).pop(tagId),
              child: Text(context.l10n.selectionApply),
            ),
          ],
        ),
      );
    },
  );
}
