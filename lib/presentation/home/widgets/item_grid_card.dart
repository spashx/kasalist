// RQ-SCR-008 / RQ-SCR-010 / RQ-SCR-012 / RQ-OBJ-020 / RQ-SEL-001 / RQ-SEL-005 / DEC-SCR-007 / DEC-DET-003 / DEC-DOS-003 / RQ-DSN-001
// RQ-OBJ-021 / DEC-OBJ-011
// One card of the home grid: 4:3 thumbnail, name, value, warranty badge.
// Generated with Claude Code

import 'package:flutter/material.dart';

import '../../../core/formatting/app_formatters.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../domain/entities/item.dart';
import '../../common/incomplete_badge.dart';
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
  static const double _padding = SemanticTokens.spaceSmall;

  /// Outer margin of the card.
  static const double cardMargin = SemanticTokens.spaceTight;
  static const double _overlayInset = SemanticTokens.spaceTight;

  /// Photo-first card (direction "Galerie") -- RQ-SCR-012 / DEC-DOS-003.
  static const double _photoAspect = 1;
  static const double _chipRadius = SemanticTokens.radiusMedium;
  static const double _chipPaddingH = SemanticTokens.spaceSnug;
  static const double _chipPaddingV = SemanticTokens.spaceTight;
  static const double _nameGap = SemanticTokens.spaceSmall;
  static const double _selectedBorder = SemanticTokens.strokeEmphasis;
  static const int _nameMaxLines = 2;

  // RQ-SCR-008 / RQ-OBJ-021
  @override
  Widget build(BuildContext context) {
    final value = itemValueText(item, formatters);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final highlighted = isSelected || isCurrent;
    final radius = BorderRadius.circular(ComponentTokens.cardCorner);
    return Padding(
      key: ValueKey('item-card-${item.id}'),
      padding: const EdgeInsets.all(cardMargin),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        onLongPress: onLongPress,
        onSecondaryTap: onSecondaryTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: _photoAspect,
              child: Container(
                foregroundDecoration: highlighted
                    ? BoxDecoration(
                        borderRadius: radius,
                        border: Border.all(
                          color: scheme.primary,
                          width: _selectedBorder,
                        ),
                      )
                    : null,
                decoration: BoxDecoration(
                  color: theme.cardTheme.color,
                  borderRadius: radius,
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ItemThumbnail(item: item),
                    if (value != null)
                      Positioned(
                        left: _padding,
                        bottom: _padding,
                        child: _ValueChip(text: value),
                      ),
                    Positioned(
                      right: _overlayInset,
                      top: _overlayInset,
                      child: WarrantyBadge(endDate: item.warrantyEndDate),
                    ),
                    // RQ-OBJ-021 / DEC-OBJ-011: incomplete icon, bottom right.
                    Positioned(
                      right: _overlayInset,
                      bottom: _overlayInset,
                      child: IncompleteBadge(item: item, compact: true),
                    ),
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
            ),
            const SizedBox(height: _nameGap),
            Text(
              item.name,
              maxLines: _nameMaxLines,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Value overlaid on the photo -- RQ-SCR-012.
class _ValueChip extends StatelessWidget {
  const _ValueChip({required this.text});

  final String text;

  // RQ-SCR-012
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(ItemGridCard._chipRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ItemGridCard._chipPaddingH,
          vertical: ItemGridCard._chipPaddingV,
        ),
        child: Text(
          text,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
