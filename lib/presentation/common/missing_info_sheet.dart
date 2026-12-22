// RQ-OBJ-024 / RQ-OBJ-023 / DEC-OBJ-016 / DEC-DET-010 / RQ-DSN-001
// Bottom sheet explaining why an item is incomplete and leading to the edit
// screen section of the first missing criterion.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/design_tokens.dart';
import '../../domain/entities/item.dart';
import '../../domain/validation/item_completeness.dart';
import '../../l10n/generated/app_localizations.dart';
import '../item_form/item_form_section.dart';
import 'l10n_extension.dart';

/// Missing-information panel of [item] -- RQ-OBJ-024 / DEC-OBJ-016.
class MissingInfoSheet extends StatelessWidget {
  const MissingInfoSheet({
    super.key,
    required this.item,
    required this.onComplete,
  });

  final Item item;

  /// Called with the section of the first missing criterion.
  final ValueChanged<ItemFormSection> onComplete;

  static const double _padding = SemanticTokens.spaceDefault;
  static const double _top = SemanticTokens.spaceNone;
  static const double _gap = SemanticTokens.spaceSmall;
  static const double _iconSize = SemanticTokens.iconMedium;
  static const IconData _metIcon = Icons.check_circle;
  static const IconData _missingIcon = Icons.radio_button_unchecked;

  /// Shows the panel of [item]; Complete opens its edit screen at the first
  /// missing section (RQ-OBJ-024 / DEC-OBJ-016 / DEC-DET-010).
  static Future<void> show(BuildContext context, Item item) {
    final router = GoRouter.of(context);
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => MissingInfoSheet(
        item: item,
        onComplete: (section) {
          Navigator.of(sheetContext).pop();
          router.push(AppRoutes.itemEditOf(item.id, section: section.name));
        },
      ),
    );
  }

  /// Key of the row of [field], [met] or missing -- RQ-OBJ-024.
  static Key rowKey(IncompleteField field, {required bool met}) =>
      ValueKey('missing-info-${field.name}-${met ? 'met' : 'missing'}');

  /// Edit form section where [field] is filled in -- RQ-OBJ-024 / DEC-DET-010.
  static ItemFormSection sectionOf(IncompleteField field) => switch (field) {
    IncompleteField.category => ItemFormSection.identification,
    IncompleteField.mainPhoto => ItemFormSection.photos,
    IncompleteField.proofDocument => ItemFormSection.documents,
    IncompleteField.declaredValue => ItemFormSection.purchase,
  };

  /// Label of [field] -- RQ-OBJ-023 / DEC-OBJ-016.
  static String labelOf(IncompleteField field, AppLocalizations l10n) =>
      switch (field) {
        IncompleteField.category => l10n.fieldCategory,
        IncompleteField.mainPhoto => l10n.fieldMainPhoto,
        IncompleteField.proofDocument => l10n.missingInfoProofDocument,
        IncompleteField.declaredValue => l10n.missingInfoDeclaredValue,
      };

  /// What satisfies [field], or null when its label says it all --
  /// RQ-OBJ-023 / DEC-OBJ-016.
  static String? _hintOf(IncompleteField field, AppLocalizations l10n) =>
      switch (field) {
        IncompleteField.proofDocument => l10n.missingInfoProofDocumentHint,
        IncompleteField.declaredValue => l10n.missingInfoDeclaredValueHint,
        _ => null,
      };

  // RQ-OBJ-024 / DEC-OBJ-016
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final missing = incompleteFieldsOf(item);
    final met = metCriteriaOf(item);
    final total = completenessCriteriaCount;
    final firstMissing = IncompleteField.values.where(missing.contains);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(_padding, _top, _padding, _padding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.missingInfoTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: _gap),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.missingInfoSummary(met, total),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: _gap),
                Text(
                  l10n.incompleteCount(met, total),
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: _gap),
            LinearProgressIndicator(value: met / total),
            const SizedBox(height: _gap),
            for (final field in IncompleteField.values)
              _criterionRow(context, field, met: !missing.contains(field)),
            if (firstMissing.isNotEmpty) ...[
              const SizedBox(height: _gap),
              FilledButton.icon(
                onPressed: () => onComplete(sectionOf(firstMissing.first)),
                icon: const Icon(Icons.edit_outlined),
                label: Text(l10n.missingInfoComplete),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // RQ-OBJ-024 / DEC-OBJ-016
  Widget _criterionRow(
    BuildContext context,
    IncompleteField field, {
    required bool met,
  }) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final hint = _hintOf(field, l10n);
    return ListTile(
      key: rowKey(field, met: met),
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        met ? _metIcon : _missingIcon,
        size: _iconSize,
        color: met ? scheme.primary : scheme.onSurfaceVariant,
        semanticLabel: met ? l10n.missingInfoMet : l10n.missingInfoMissing,
      ),
      title: Text(labelOf(field, l10n)),
      subtitle: hint == null ? null : Text(hint),
      trailing: met
          ? null
          : Text(
              l10n.missingInfoMissing,
              style: TextStyle(color: scheme.error),
            ),
    );
  }
}
