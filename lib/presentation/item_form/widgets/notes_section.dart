// RQ-OBJ-001 / DEC-SCR-010
// Notes card of the item form: free multi-line text.
// Generated with Claude Code

import 'package:flutter/material.dart';

import '../../common/l10n_extension.dart';
import '../item_form_controller.dart';
import 'form_section_card.dart';

/// Minimum visible lines of the notes field.
const int _notesMinLines = 3;

/// Notes section.
/// RQ-OBJ-001
class NotesSection extends StatefulWidget {
  const NotesSection({super.key, required this.state, required this.notifier});

  final ItemFormState state;
  final ItemFormController notifier;

  // RQ-OBJ-001
  @override
  State<NotesSection> createState() => _NotesSectionState();
}

// RQ-OBJ-001
class _NotesSectionState extends State<NotesSection> {
  late final _controller = TextEditingController(
    text: widget.state.notes ?? '',
  );

  // RQ-OBJ-001
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // RQ-OBJ-001
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FormSectionCard(
      title: l10n.itemFormSectionNotes,
      children: [
        TextField(
          controller: _controller,
          decoration: InputDecoration(labelText: l10n.fieldNotes),
          minLines: _notesMinLines,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          onChanged: (v) =>
              widget.notifier.setNotes(v.trim().isEmpty ? null : v),
        ),
      ],
    );
  }
}
