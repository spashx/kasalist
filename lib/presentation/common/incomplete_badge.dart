// RQ-OBJ-021 / DEC-OBJ-011 / RQ-DSN-001 / DEC-OBJ-010
// RQ-OBJ-023 / RQ-OBJ-024 / DEC-OBJ-015 / DEC-OBJ-016
// Indicator flagging an item that misses a completeness criterion; a tap
// opens the missing-information panel.
// Generated with Claude Code

import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';
import '../../domain/entities/item.dart';
import '../../domain/validation/item_completeness.dart';
import '../../l10n/generated/app_localizations.dart';
import 'l10n_extension.dart';
import 'missing_info_sheet.dart';

/// Incomplete indicator of [item]; renders nothing when the item is complete
/// (RQ-OBJ-021 / RQ-OBJ-023 / DEC-OBJ-011 / DEC-OBJ-016).
///
/// A chip with the label and the met count by default (list tile, detail
/// view); only the icon when [compact] is true (grid card). A tap opens the
/// missing-information panel (RQ-OBJ-024); the tooltip lists what is missing.
class IncompleteBadge extends StatelessWidget {
  const IncompleteBadge({super.key, required this.item, this.compact = false});

  final Item item;
  final bool compact;

  /// Icon of the indicator -- RQ-OBJ-021.
  static const IconData icon = Icons.report_gmailerrorred_outlined;

  static const double _chipIconSize = SemanticTokens.iconSmall;
  static const double _compactIconSize = SemanticTokens.iconMedium;
  static const double _compactPadding = SemanticTokens.spaceTight;
  static const double _countGap = SemanticTokens.spaceTight;
  static const String _listSeparator = ', ';

  /// Tooltip text listing the [missing] criteria -- RQ-OBJ-024 / DEC-OBJ-016.
  static String tooltipOf(
    Set<IncompleteField> missing,
    AppLocalizations l10n,
  ) => l10n.incompleteTooltip(
    IncompleteField.values
        .where(missing.contains)
        .map((f) => MissingInfoSheet.labelOf(f, l10n))
        .join(_listSeparator),
  );

  // RQ-OBJ-021 / RQ-OBJ-023 / RQ-OBJ-024 / DEC-OBJ-011 / DEC-OBJ-016
  @override
  Widget build(BuildContext context) {
    final missing = incompleteFieldsOf(item);
    if (missing.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final count = l10n.incompleteCount(
      metCriteriaOf(item),
      completenessCriteriaCount,
    );
    void openPanel() => MissingInfoSheet.show(context, item);
    final scheme = Theme.of(context).colorScheme;
    final background = scheme.secondaryContainer;
    final foreground = scheme.onSecondaryContainer;
    final Widget badge = compact
        ? Material(
            color: background,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: openPanel,
              child: Padding(
                padding: const EdgeInsets.all(_compactPadding),
                child: Icon(
                  icon,
                  size: _compactIconSize,
                  color: foreground,
                  semanticLabel: '${l10n.incompleteLabel} $count',
                ),
              ),
            ),
          )
        : ActionChip(
            onPressed: openPanel,
            avatar: Icon(icon, size: _chipIconSize, color: foreground),
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.incompleteLabel, style: TextStyle(color: foreground)),
                const SizedBox(width: _countGap),
                Text(
                  count,
                  style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            backgroundColor: background,
            side: BorderSide.none,
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          );
    return Tooltip(message: tooltipOf(missing, l10n), child: badge);
  }
}
