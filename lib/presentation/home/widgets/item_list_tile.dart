// RQ-SCR-001 / RQ-SCR-008 / RQ-OBJ-020 / RQ-SEL-001 / RQ-SEL-005 / D-103
// One row of the home list: thumbnail, name, "category · room", value, badge.
// Generated with Claude Code

import 'package:flutter/material.dart';

import '../../../core/formatting/app_formatters.dart';
import '../../../domain/entities/item.dart';
import '../../common/warranty_badge.dart';
import 'item_display.dart';
import 'item_thumbnail.dart';

/// List row of [item] -- RQ-SCR-001 / RQ-SCR-008.
///
/// [isSelected] is the multi-selection state (checkbox, RQ-SEL-005);
/// [isCurrent] highlights the item shown in the detail pane (D-101).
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

  static const double thumbnailSize = 56;
  static const double _gap = 8;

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
        subtitle: Text(
          itemSubtitle(item),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (value != null) Text(value),
            if (value != null) const SizedBox(height: _gap / 2),
            WarrantyBadge(endDate: item.warrantyEndDate),
          ],
        ),
        onTap: onTap,
        onLongPress: onLongPress,
      ),
    );
  }
}
