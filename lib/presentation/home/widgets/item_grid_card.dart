// RQ-SCR-008 / RQ-SCR-010 / RQ-OBJ-020 / RQ-SEL-001 / RQ-SEL-005 / D-103 / D-114
// One card of the home grid: 4:3 thumbnail, name, value, warranty badge.
// Generated with Claude Code

import 'package:flutter/material.dart';

import '../../../core/formatting/app_formatters.dart';
import '../../../domain/entities/item.dart';
import '../../common/warranty_badge.dart';
import 'item_display.dart';
import 'item_thumbnail.dart';

/// Grid card of [item] -- RQ-SCR-008.
class ItemGridCard extends StatelessWidget {
  const ItemGridCard({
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

  static const double thumbnailAspect = 4 / 3;
  static const double _padding = 8;

  /// Outer margin of the card.
  static const double cardMargin = 4;
  static const double _overlayInset = 4;

  @override
  Widget build(BuildContext context) {
    final value = itemValueText(item, formatters);
    final scheme = Theme.of(context).colorScheme;
    final highlighted = isSelected || isCurrent;
    return Card(
      key: ValueKey('item-card-${item.id}'),
      margin: const EdgeInsets.all(cardMargin),
      clipBehavior: Clip.antiAlias,
      color: isSelected
          ? scheme.primaryContainer
          : (isCurrent ? scheme.secondaryContainer : null),
      shape: highlighted
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: scheme.primary, width: 2),
            )
          : null,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        onSecondaryTap: onSecondaryTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: thumbnailAspect,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ItemThumbnail(item: item),
                  if (isSelectionActive)
                    Positioned(
                      top: _overlayInset,
                      left: _overlayInset,
                      child: Checkbox(
                        value: isSelected,
                        onChanged: (_) => onTap(),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(_padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  if (value != null) Text(value),
                  WarrantyBadge(endDate: item.warrantyEndDate),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
