// RQ-OBJ-001 / RQ-OBJ-005 / RQ-OBJ-012 / RQ-OBJ-018 / DEC-SCR-010 / RQ-OCR-002 / RQ-OCR-003 / RQ-OCR-007 / RQ-DSN-001
// Identification card of the item form: name, category, brand, model, serial.
// Generated with Claude Code

import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../domain/validation/item_validation.dart';
import '../../common/enum_labels.dart';
import '../../common/l10n_extension.dart';
import '../../common/validation_messages.dart';
import '../item_form_controller.dart';
import 'autocomplete_text_field.dart';
import 'form_section_card.dart';

/// Suffix marking a mandatory field label (RQ-OBJ-006).
const String requiredMarker = ' *';

/// Identification section -- RQ-OBJ-005.
class IdentificationSection extends StatefulWidget {
  const IdentificationSection({
    super.key,
    required this.state,
    required this.notifier,
    required this.errors,
    required this.autofocusName,
    this.onRecognisePhoto,
    this.onReadBarcode,
  });

  final ItemFormState state;
  final ItemFormController notifier;

  /// Visible validation errors (RQ-OBJ-012).
  final Map<String, ItemValidationError> errors;

  /// True in create mode only.
  final bool autofocusName;

  /// Photo text recognition, or null when unavailable -- RQ-OCR-002 /
  /// RQ-OCR-007.
  final VoidCallback? onRecognisePhoto;

  /// Barcode reading, or null when unavailable -- RQ-OCR-003 / RQ-OCR-007.
  final VoidCallback? onReadBarcode;

  // RQ-OBJ-005
  @override
  State<IdentificationSection> createState() => _IdentificationSectionState();
}

// RQ-OBJ-001 / RQ-OBJ-005 / RQ-OBJ-012 / RQ-OBJ-018
class _IdentificationSectionState extends State<IdentificationSection> {
  late final _name = TextEditingController(text: widget.state.name);
  late final _brand = TextEditingController(text: widget.state.brand ?? '');
  late final _model = TextEditingController(text: widget.state.model ?? '');
  late final _serial = TextEditingController(
    text: widget.state.serialNumber ?? '',
  );

  // RQ-OBJ-001 / RQ-OBJ-005 / RQ-OBJ-012 / RQ-OBJ-018
  @override
  void dispose() {
    _name.dispose();
    _brand.dispose();
    _model.dispose();
    _serial.dispose();
    super.dispose();
  }

  // RQ-OBJ-001 / RQ-OBJ-005 / RQ-OBJ-012 / RQ-OBJ-018
  String? _nullIfBlank(String v) => v.trim().isEmpty ? null : v.trim();

  // RQ-OBJ-001 / RQ-OBJ-005 / RQ-OBJ-012 / RQ-OBJ-018
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final notifier = widget.notifier;
    final suggestions = <String>{
      ...predefinedCategories(l10n),
      ...notifier.existingCategories,
    }.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    return FormSectionCard(
      title: l10n.itemFormSectionIdentification,
      children: [
        // RQ-OCR-002 / RQ-OCR-003 / RQ-OCR-007
        if (widget.onRecognisePhoto != null || widget.onReadBarcode != null)
          Wrap(
            spacing: SemanticTokens.spaceSmall,
            runSpacing: SemanticTokens.spaceSmall,
            children: [
              if (widget.onRecognisePhoto != null)
                OutlinedButton.icon(
                  icon: const Icon(Icons.document_scanner_outlined),
                  label: Text(l10n.recognitionRecognisePhoto),
                  onPressed: widget.onRecognisePhoto,
                ),
              if (widget.onReadBarcode != null)
                OutlinedButton.icon(
                  icon: const Icon(Icons.qr_code_scanner_outlined),
                  label: Text(l10n.recognitionReadBarcode),
                  onPressed: widget.onReadBarcode,
                ),
            ],
          ),
        Focus(
          onFocusChange: (f) {
            if (!f) notifier.markTouched(ItemMandatoryFields.name);
          },
          child: TextField(
            controller: _name,
            autofocus: widget.autofocusName,
            decoration: InputDecoration(
              labelText: '${l10n.fieldName}$requiredMarker',
              errorText: widget.errors[ItemMandatoryFields.name]?.message(l10n),
            ),
            textInputAction: TextInputAction.next,
            onChanged: notifier.setName,
          ),
        ),
        AutocompleteTextField(
          initialText: widget.state.category,
          label: '${l10n.fieldCategory}$requiredMarker',
          options: suggestions,
          errorText: widget.errors[ItemMandatoryFields.category]?.message(l10n),
          onChanged: notifier.setCategory,
          onTouched: () => notifier.markTouched(ItemMandatoryFields.category),
        ),
        TextField(
          controller: _brand,
          decoration: InputDecoration(labelText: l10n.fieldBrand),
          textInputAction: TextInputAction.next,
          onChanged: (v) => notifier.setBrand(_nullIfBlank(v)),
        ),
        TextField(
          controller: _model,
          decoration: InputDecoration(labelText: l10n.fieldModel),
          textInputAction: TextInputAction.next,
          onChanged: (v) => notifier.setModel(_nullIfBlank(v)),
        ),
        TextField(
          controller: _serial,
          decoration: InputDecoration(labelText: l10n.fieldSerialNumber),
          textInputAction: TextInputAction.next,
          onChanged: (v) => notifier.setSerialNumber(_nullIfBlank(v)),
        ),
      ],
    );
  }
}
