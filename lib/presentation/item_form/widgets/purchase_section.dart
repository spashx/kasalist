// RQ-OBJ-001 / RQ-OBJ-012 / RQ-OBJ-019 / RQ-OBJ-020 / DEC-NFR-016 / DEC-SCR-010
// Purchase and value card: acquisition date, place, amounts, condition, warranty.
// Generated with Claude Code

import 'package:flutter/material.dart';

import '../../../core/formatting/app_formatters.dart';
import '../../../domain/entities/item_condition.dart';
import '../../../domain/validation/item_validation.dart';
import '../../../domain/value_objects/money.dart';
import '../../common/enum_labels.dart';
import '../../common/l10n_extension.dart';
import '../../common/validation_messages.dart';
import '../item_form_controller.dart';
import 'date_form_field.dart';
import 'form_section_card.dart';
import 'identification_section.dart' show requiredMarker;
import 'money_form_field.dart';

/// Purchase and value section -- RQ-OBJ-019.
class PurchaseSection extends StatefulWidget {
  const PurchaseSection({
    super.key,
    required this.state,
    required this.notifier,
    required this.errors,
    required this.formatters,
  });

  final ItemFormState state;
  final ItemFormController notifier;
  final Map<String, ItemValidationError> errors;
  final AppFormatters formatters;

  // RQ-OBJ-019
  @override
  State<PurchaseSection> createState() => _PurchaseSectionState();
}

// RQ-OBJ-001 / RQ-OBJ-012 / RQ-OBJ-019 / RQ-OBJ-020
class _PurchaseSectionState extends State<PurchaseSection> {
  late final _place = TextEditingController(
    text: widget.state.purchasePlace ?? '',
  );

  // RQ-OBJ-001 / RQ-OBJ-012 / RQ-OBJ-019 / RQ-OBJ-020
  @override
  void dispose() {
    _place.dispose();
    super.dispose();
  }

  /// Initial field text in the locale decimal separator when parseable.
  /// RQ-OBJ-001 / RQ-OBJ-012 / RQ-OBJ-019 / RQ-OBJ-020
  String _initialAmount(String raw) {
    final parsed = Money.tryParse(raw);
    return parsed == null ? raw : widget.formatters.moneyInput(parsed);
  }

  // RQ-OBJ-001 / RQ-OBJ-012 / RQ-OBJ-019 / RQ-OBJ-020
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final notifier = widget.notifier;
    final state = widget.state;
    return FormSectionCard(
      title: l10n.itemFormSectionPurchase,
      children: [
        DateFormField(
          label: '${l10n.fieldAcquisitionDate}$requiredMarker',
          value: state.acquisitionDate,
          formatters: widget.formatters,
          onChanged: notifier.setAcquisitionDate,
        ),
        TextField(
          controller: _place,
          decoration: InputDecoration(labelText: l10n.fieldPurchasePlace),
          textInputAction: TextInputAction.next,
          onChanged: (v) =>
              notifier.setPurchasePlace(v.trim().isEmpty ? null : v.trim()),
        ),
        MoneyFormField(
          label: l10n.fieldPurchasePrice,
          initialText: _initialAmount(state.purchasePriceText),
          currencyCode: widget.formatters.currencyCode,
          errorText: widget.errors[ItemFormFields.purchasePrice]?.message(l10n),
          onChanged: notifier.setPurchasePrice,
          onTouched: () => notifier.markTouched(ItemFormFields.purchasePrice),
        ),
        MoneyFormField(
          label: l10n.fieldReplacementValue,
          initialText: _initialAmount(state.replacementValueText),
          currencyCode: widget.formatters.currencyCode,
          errorText: widget.errors[ItemFormFields.replacementValue]?.message(
            l10n,
          ),
          onChanged: notifier.setReplacementValue,
          onTouched: () =>
              notifier.markTouched(ItemFormFields.replacementValue),
        ),
        DropdownButtonFormField<ItemCondition?>(
          initialValue: state.condition,
          decoration: InputDecoration(labelText: l10n.fieldCondition),
          onChanged: notifier.setCondition,
          items: [
            DropdownMenuItem<ItemCondition?>(child: Text(l10n.commonNone)),
            for (final c in ItemCondition.values)
              DropdownMenuItem<ItemCondition?>(
                value: c,
                child: Text(c.label(l10n)),
              ),
          ],
        ),
        DateFormField(
          label: l10n.fieldWarrantyEnd,
          value: state.warrantyEndDate,
          formatters: widget.formatters,
          onChanged: notifier.setWarrantyEndDate,
          onCleared: () => notifier.setWarrantyEndDate(null),
        ),
      ],
    );
  }
}
