// RQ-TAG-002 / RQ-TAG-003 / RQ-TAG-005 / DEC-TAG-005 / DEC-SCR-012 / RQ-DSN-001
// Modal dialog for creating a new tag or renaming an existing one.
// In rename mode, displays the number of affected items (RQ-TAG-003).
// Generated with Claude Code (v2.0 changes)

import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../domain/entities/tag.dart';
import '../../../domain/validation/tag_validation.dart';
import '../../common/l10n_extension.dart';

// ---------------------------------------------------------------------------
// Constants
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// Public API
// ---------------------------------------------------------------------------

/// Shows a dialog to create or rename a tag -- RQ-TAG-002 / DEC-TAG-005.
///
/// - **Create mode** (`existing` is null): empty field, title "New tag".
/// - **Rename mode** (`existing` is non-null): pre-filled field, title
///   "Rename tag", and an item-count warning if [itemCount] > 0 (RQ-TAG-003).
///
/// [tags] are all existing tags; Save is disabled while the trimmed name is
/// blank or already used (case-insensitive) by another tag -- RQ-TAG-005.
///
/// Returns the entered tag name on save, or `null` on cancel.
Future<String?> showTagEditDialog(
  BuildContext context, {
  required List<Tag> tags,
  Tag? existing,
  int itemCount = 0,
}) {
  return showDialog<String>(
    context: context,
    builder: (BuildContext dialogContext) {
      return _TagEditDialogContent(
        tags: tags,
        existing: existing,
        itemCount: itemCount,
      );
    },
  );
}

// ---------------------------------------------------------------------------
// Dialog widget (local StatefulWidget for text field tracking)
// ---------------------------------------------------------------------------

// RQ-TAG-002 / RQ-TAG-003 / RQ-TAG-005
class _TagEditDialogContent extends StatefulWidget {
  const _TagEditDialogContent({
    required this.tags,
    this.existing,
    this.itemCount = 0,
  });

  final List<Tag> tags;
  final Tag? existing;
  final int itemCount;

  // RQ-TAG-002 / RQ-TAG-003 / RQ-TAG-005
  @override
  State<_TagEditDialogContent> createState() => _TagEditDialogContentState();
}

// RQ-TAG-002 / RQ-TAG-003 / RQ-TAG-005
class _TagEditDialogContentState extends State<_TagEditDialogContent> {
  late final TextEditingController _controller;
  bool _isValid = false;
  bool _isDuplicate = false;

  // RQ-TAG-002 / RQ-TAG-003 / RQ-TAG-005
  bool get _isRenameMode => widget.existing != null;

  // RQ-TAG-002 / RQ-TAG-003 / RQ-TAG-005
  @override
  void initState() {
    super.initState();
    final initialText = widget.existing?.name ?? '';
    _controller = TextEditingController(text: initialText);
    _isValid = _validate(initialText);
    _controller.addListener(_onTextChanged);
  }

  // RQ-TAG-002 / RQ-TAG-003 / RQ-TAG-005
  bool _validate(String text) =>
      isTagNameAvailable(text, widget.tags, excludeId: widget.existing?.id);

  // RQ-TAG-002 / RQ-TAG-003 / RQ-TAG-005
  void _onTextChanged() {
    final text = _controller.text;
    final valid = _validate(text);
    final duplicate = !valid && text.trim().isNotEmpty;
    if (valid != _isValid || duplicate != _isDuplicate) {
      setState(() {
        _isValid = valid;
        _isDuplicate = duplicate;
      });
    }
  }

  // RQ-TAG-002 / RQ-TAG-003 / RQ-TAG-005
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // RQ-TAG-002 / RQ-TAG-003 / RQ-TAG-005
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        _isRenameMode
            ? context.l10n.tagEditRenameTitle
            : context.l10n.tagEditNewTitle,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_isRenameMode && widget.itemCount > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: SemanticTokens.spaceSmall),
              child: Text(
                context.l10n.tagEditAffected(widget.itemCount),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          TextField(
            controller: _controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: context.l10n.tagNameLabel,
              errorText: _isDuplicate ? context.l10n.tagNameDuplicate : null,
            ),
            onSubmitted: _isValid ? (_) => _onSave() : null,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.commonCancel),
        ),
        TextButton(
          onPressed: _isValid ? _onSave : null,
          child: Text(context.l10n.commonSave),
        ),
      ],
    );
  }

  // RQ-TAG-002 / RQ-TAG-003 / RQ-TAG-005
  void _onSave() {
    final trimmed = _controller.text.trim();
    if (_isValid) {
      Navigator.of(context).pop(trimmed);
    }
  }
}
