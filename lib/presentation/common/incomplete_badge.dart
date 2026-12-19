// RQ-OBJ-021 / DEC-OBJ-011 / RQ-DSN-001 / DEC-OBJ-010
// Indicator flagging an item saved without category or main photo.
// Generated with Claude Code

import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';
import '../../domain/entities/item.dart';
import '../../domain/validation/item_completeness.dart';
import '../../l10n/generated/app_localizations.dart';
import 'l10n_extension.dart';

/// Incomplete indicator of [item]; renders nothing when the item is complete
/// (RQ-OBJ-021 / DEC-OBJ-011).
///
/// A labelled chip by default (list tile, detail view); only the icon when
/// [compact] is true (grid card). The tooltip names what to complete.
class IncompleteBadge extends StatelessWidget {
  const IncompleteBadge({super.key, required this.item, this.compact = false});

  final Item item;
  final bool compact;

  /// Icon of the indicator -- RQ-OBJ-021.
  static const IconData icon = Icons.report_gmailerrorred_outlined;

  static const double _chipIconSize = SemanticTokens.iconSmall;
  static const double _compactIconSize = SemanticTokens.iconMedium;
  static const double _compactPadding = SemanticTokens.spaceTight;

  /// Tooltip text for the [missing] fields -- RQ-OBJ-021 / DEC-OBJ-011.
  static String tooltipOf(Set<IncompleteField> missing, AppLocalizations l10n) {
    final noCategory = missing.contains(IncompleteField.category);
    final noPhoto = missing.contains(IncompleteField.mainPhoto);
    if (noCategory && noPhoto) return l10n.incompleteMissingBoth;
    return noCategory
        ? l10n.incompleteMissingCategory
        : l10n.incompleteMissingMainPhoto;
  }

  // RQ-OBJ-021 / DEC-OBJ-011
  @override
  Widget build(BuildContext context) {
    final missing = incompleteFieldsOf(item);
    if (missing.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final background = scheme.secondaryContainer;
    final foreground = scheme.onSecondaryContainer;
    final Widget badge = compact
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: background,
              shape: BoxShape.circle,
            ),
            child: Padding(
              padding: const EdgeInsets.all(_compactPadding),
              child: Icon(
                icon,
                size: _compactIconSize,
                color: foreground,
                semanticLabel: l10n.incompleteLabel,
              ),
            ),
          )
        : Chip(
            avatar: Icon(icon, size: _chipIconSize, color: foreground),
            label: Text(
              l10n.incompleteLabel,
              style: TextStyle(color: foreground),
            ),
            backgroundColor: background,
            side: BorderSide.none,
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          );
    return Tooltip(message: tooltipOf(missing, l10n), child: badge);
  }
}
