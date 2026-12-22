// RQ-OBJ-001 / RQ-OBJ-008 / RQ-OBJ-018 / DEC-SCR-010
// Location and tags card: room with suggestions and the tag picker.
// Generated with Claude Code

import 'package:flutter/material.dart';

import '../../common/l10n_extension.dart';
import '../item_form_controller.dart';
import 'autocomplete_text_field.dart';
import 'form_section_card.dart';
import 'tag_picker.dart';

/// Location and tags section -- RQ-OBJ-008 / RQ-OBJ-018.
class LocationSection extends StatelessWidget {
  const LocationSection({
    super.key,
    required this.state,
    required this.notifier,
  });

  final ItemFormState state;
  final ItemFormController notifier;

  // RQ-OBJ-008 / RQ-OBJ-018
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FormSectionCard(
      title: l10n.itemFormSectionLocation,
      children: [
        AutocompleteTextField(
          initialText: state.room ?? '',
          label: l10n.fieldRoom,
          options: notifier.existingRooms,
          onChanged: (v) =>
              notifier.setRoom(v.trim().isEmpty ? null : v.trim()),
        ),
        Text(l10n.fieldTags, style: Theme.of(context).textTheme.labelLarge),
        TagPicker(
          selectedTagIds: state.tagIds,
          onToggle: (tagId, selected) =>
              selected ? notifier.addTag(tagId) : notifier.removeTag(tagId),
          onTagCreated: (tag) => notifier.addTag(tag.id),
        ),
      ],
    );
  }
}
