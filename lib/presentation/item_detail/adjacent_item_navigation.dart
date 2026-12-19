// RQ-DET-007 / DEC-DET-006 / DEC-DET-007 / RQ-DSN-001
// Previous / next controls and swipe detector of the detail view.
// Generated with Claude Code

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../common/l10n_extension.dart';
import 'adjacent_items_provider.dart';

/// Previous and next icon buttons, disabled at the ends of the displayed list
/// -- RQ-DET-007 / DEC-DET-006.
///
/// When [spread] is true the buttons sit at both ends of the available width
/// (narrow bottom bar); otherwise they are packed (wide pane action row).
class AdjacentItemButtons extends ConsumerWidget {
  const AdjacentItemButtons({
    super.key,
    required this.itemId,
    required this.onNavigate,
    this.spread = false,
  });

  final String itemId;
  final ValueChanged<String> onNavigate;
  final bool spread;

  // RQ-DET-007 / DEC-DET-006
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final adjacent = ref.watch(adjacentItemsProvider(itemId));
    final previousId = adjacent.previousId;
    final nextId = adjacent.nextId;
    return Row(
      mainAxisSize: spread ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: spread
          ? MainAxisAlignment.spaceBetween
          : MainAxisAlignment.start,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left),
          tooltip: l10n.detailPreviousItem,
          onPressed: previousId == null ? null : () => onNavigate(previousId),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          tooltip: l10n.detailNextItem,
          onPressed: nextId == null ? null : () => onNavigate(nextId),
        ),
      ],
    );
  }
}

/// Moves to the next item on a fling towards the left and to the previous
/// item on a fling towards the right -- RQ-DET-007 / DEC-DET-007.
///
/// Only horizontal drags are claimed: vertical scrolling and the horizontal
/// thumbnail strip (deeper, so first in the gesture arena) keep working.
class AdjacentItemSwipe extends ConsumerWidget {
  const AdjacentItemSwipe({
    super.key,
    required this.itemId,
    required this.onNavigate,
    required this.child,
  });

  final String itemId;
  final ValueChanged<String> onNavigate;
  final Widget child;

  // RQ-DET-007 / DEC-DET-007
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adjacent = ref.watch(adjacentItemsProvider(itemId));
    return GestureDetector(
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity.abs() < kMinFlingVelocity) return;
        final target = velocity < 0 ? adjacent.nextId : adjacent.previousId;
        if (target != null) onNavigate(target);
      },
      child: child,
    );
  }
}
