// RQ-SCR-001 / RQ-SCR-008 / RQ-MED-001 / RQ-DSN-001
// Rounded thumbnail of an item's main photo, or a placeholder icon.
// Generated with Claude Code

import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../domain/entities/item.dart';
import '../../common/encrypted_media_image.dart';

/// Thumbnail of the main photo of [item] (never Image.file: media are
/// encrypted) -- RQ-SCR-001 / RQ-SCR-008.
///
/// Fills its parent when [size] is null (grid card), otherwise a square of
/// [size] pixels (list tile).
class ItemThumbnail extends StatelessWidget {
  const ItemThumbnail({super.key, required this.item, this.size});

  final Item item;
  final double? size;

  static const double _radius = SemanticTokens.radiusSmall;

  // RQ-SCR-001 / RQ-SCR-008
  @override
  Widget build(BuildContext context) {
    final mainPhoto = item.mainPhoto;
    final scheme = Theme.of(context).colorScheme;
    final Widget content = mainPhoto == null
        ? ColoredBox(
            color: scheme.surfaceContainerHighest,
            child: Center(
              child: Icon(
                Icons.image_not_supported_outlined,
                color: scheme.onSurfaceVariant,
              ),
            ),
          )
        : MediaImage(
            storageKey: mainPhoto.storageKey,
            thumbnail: true,
            width: size,
            height: size,
          );
    return SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_radius),
        child: content,
      ),
    );
  }
}
