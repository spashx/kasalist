// RQ-SCR-001 / RQ-SCR-008 / RQ-OBJ-020 / RQ-SEL-001 / RQ-SEL-005 / DEC-SCR-007 / RQ-DSN-001
// RQ-OBJ-021 / DEC-OBJ-011
// One row of the home list: thumbnail, name, "category · room", value, badge.
// Generated with Claude Code

import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/formatting/app_formatters.dart';
import '../../../domain/entities/item.dart';
import '../../common/incomplete_badge.dart';
import '../../common/warranty_badge.dart';
import 'item_display.dart';
import 'item_thumbnail.dart';

/// List row of [item] -- RQ-SCR-001 / RQ-SCR-008.
///
/// [isSelected] is the multi-selection state (checkbox, RQ-SEL-005);
/// [isCurrent] highlights the item shown in the detail pane (DEC-SCR-005).
class ItemListTile extends StatelessWidget {
  const ItemListTile({
    super.key,
    required this.item,
    required this.formatters,
    required this.isSelectionActive,
    required this.isSelected,
    required this.isCurrent,
    required this.onTap,
    required this.onLongPress,
    required this.onSecondaryTap,
  });

  final Item item;
  final AppFormatters formatters;
  final bool isSelectionActive;
  final bool isSelected;
  final bool isCurrent;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onSecondaryTap;

  static const double thumbnailSize = SemanticTokens.thumbnailMedium;

  /// Gap between the warranty and incomplete badges (RQ-OBJ-021).
  static const double _badgeGap = SemanticTokens.spaceTight;

  // RQ-SEL-005 / RQ-SCR-001 / RQ-SCR-008 / RQ-OBJ-021
  @override
  Widget build(BuildContext context) {
    final value = itemValueText(item, formatters);
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onSecondaryTap: onSecondaryTap,
      child: ListTile(
        key: ValueKey('item-tile-${item.id}'),
        selected: isSelected || isCurrent,
        selectedTileColor: isSelected ? scheme.primaryContainer : null,
        leading: isSelectionActive
            ? Checkbox(value: isSelected, onChanged: (_) => onTap())
            : ItemThumbnail(item: item, size: thumbnailSize),
        title: Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        // The warranty badge sits under the subtitle so that it never
        // truncates the item name (UI review of the v2 captures).
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              itemSubtitle(item),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            // RQ-OBJ-021 / DEC-OBJ-011: incomplete indicator beside the
            // warranty badge.
            Wrap(
              spacing: _badgeGap,
              runSpacing: _badgeGap,
              children: [
                WarrantyBadge(endDate: item.warrantyEndDate),
                IncompleteBadge(item: item),
              ],
            ),
          ],
        ),
        trailing: value == null ? null : Text(value),
        onTap: onTap,
        onLongPress: onLongPress,
      ),
    );
  }
}
