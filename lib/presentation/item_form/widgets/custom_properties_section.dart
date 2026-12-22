// RQ-OBJ-003 / RQ-OBJ-014 / RQ-OBJ-015 / DEC-LNG-003 / DEC-SCR-010 / RQ-DSN-001
// Custom properties card: editable key/value rows, rename, inline key errors,
// pending rows committed on save.
// Generated with Claude Code

import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../domain/validation/item_validation.dart';
import '../../common/l10n_extension.dart';
import '../../common/validation_messages.dart';
import '../item_form_controller.dart';
import 'form_section_card.dart';

/// One editable row; [committedKey] is null while the row is pending.
/// RQ-OBJ-003 / RQ-OBJ-014 / RQ-OBJ-015
class _Row {
  _Row({this.committedKey, String key = '', String value = ''})
    : keyController = TextEditingController(text: key),
      valueController = TextEditingController(text: value);

  String? committedKey;
  ItemValidationError? error;
  final TextEditingController keyController;
  final TextEditingController valueController;

  // RQ-OBJ-003 / RQ-OBJ-014 / RQ-OBJ-015
  bool get isPending => committedKey == null;
  // RQ-OBJ-003 / RQ-OBJ-014 / RQ-OBJ-015
  bool get hasInput =>
      keyController.text.trim().isNotEmpty ||
      valueController.text.trim().isNotEmpty;

  // RQ-OBJ-003 / RQ-OBJ-014 / RQ-OBJ-015
  void dispose() {
    keyController.dispose();
    valueController.dispose();
  }
}

/// Custom properties section -- RQ-OBJ-003 / RQ-OBJ-014 / RQ-OBJ-015.
class CustomPropertiesSection extends StatefulWidget {
  const CustomPropertiesSection({
    super.key,
    required this.properties,
    required this.notifier,
  });

  /// Properties of the draft when the form opened (rows are then owned here).
  final Map<String, String> properties;
  final ItemFormController notifier;

  // RQ-OBJ-003 / RQ-OBJ-014 / RQ-OBJ-015
  @override
  State<CustomPropertiesSection> createState() =>
      CustomPropertiesSectionState();
}

/// State exposing [commitPending] to the form screen -- RQ-OBJ-015.
class CustomPropertiesSectionState extends State<CustomPropertiesSection> {
  late final List<_Row> _rows = [
    for (final e in widget.properties.entries)
      _Row(committedKey: e.key, key: e.key, value: e.value),
  ];

  // RQ-OBJ-015
  @override
  void dispose() {
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  /// Commits every pending row with a valid key -- RQ-OBJ-015.
  ///
  /// Returns false when a row carries an error (empty or duplicate key) that
  /// the user must fix before saving -- RQ-OBJ-014.
  bool commitPending() {
    setState(() {
      for (final row in _rows.where((r) => r.isPending && r.hasInput)) {
        final key = row.keyController.text;
        final error = widget.notifier.commitPendingProperty(
          key,
          row.valueController.text.trim(),
        );
        row.error = error;
        if (error == null) row.committedKey = key.trim();
      }
    });
    _syncPending();
    return _rows.every((r) => r.error == null);
  }

  // RQ-OBJ-015
  void _syncPending() => widget.notifier.setHasPendingProperty(
    _rows.any((r) => r.isPending && r.hasInput),
  );

  // RQ-OBJ-015
  void _onKeyChanged(_Row row, String text) {
    setState(() {
      if (row.isPending) {
        row.error = text.trim().isEmpty
            ? null
            : widget.notifier.validatePropertyKey(text);
      } else {
        final error = widget.notifier.renameCustomProperty(
          row.committedKey!,
          text,
        );
        row.error = error;
        if (error == null) row.committedKey = text.trim();
      }
    });
    _syncPending();
  }

  // RQ-OBJ-015
  void _onValueChanged(_Row row, String text) {
    final key = row.committedKey;
    if (key != null) widget.notifier.setCustomProperty(key, text);
    _syncPending();
  }

  // RQ-OBJ-015
  void _remove(_Row row) {
    final key = row.committedKey;
    if (key != null) widget.notifier.removeCustomProperty(key);
    setState(() => _rows.remove(row));
    row.dispose();
    _syncPending();
  }

  // RQ-OBJ-015
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FormSectionCard(
      title: l10n.itemFormSectionCustom,
      children: [
        for (final row in _rows)
          Row(
            key: ObjectKey(row),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: row.keyController,
                  decoration: InputDecoration(
                    hintText: l10n.itemFormHintCustomKey,
                    errorText: row.error?.message(l10n),
                  ),
                  onChanged: (v) => _onKeyChanged(row, v),
                ),
              ),
              const SizedBox(width: SemanticTokens.spaceSmall),
              Expanded(
                child: TextField(
                  controller: row.valueController,
                  decoration: InputDecoration(
                    hintText: l10n.itemFormHintCustomValue,
                  ),
                  onChanged: (v) => _onValueChanged(row, v),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                tooltip: l10n.itemFormRemoveProperty,
                onPressed: () => _remove(row),
              ),
            ],
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            icon: const Icon(Icons.add),
            label: Text(l10n.itemFormAddProperty),
            onPressed: () => setState(() => _rows.add(_Row())),
          ),
        ),
      ],
    );
  }
}
