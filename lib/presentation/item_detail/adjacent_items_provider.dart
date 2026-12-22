// RQ-DET-007 / DEC-DET-004
// Previous and next items of a detail view, in displayed-list order.
// Generated with Claude Code

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/item.dart';
import '../home/displayed_items_provider.dart';

part 'adjacent_items_provider.g.dart';

/// Ids of the items around the displayed one; null at an end of the list or
/// when the item is not displayed -- RQ-DET-007 / DEC-DET-004.
class AdjacentItems {
  const AdjacentItems({this.previousId, this.nextId});

  /// No neighbour on either side.
  static const AdjacentItems none = AdjacentItems();

  final String? previousId;
  final String? nextId;

  /// True when neither neighbour exists -- RQ-DET-007 / DEC-DET-004.
  bool get isEmpty => previousId == null && nextId == null;
}

/// Neighbours of [itemId] in [displayed] -- RQ-DET-007 / DEC-DET-004.
AdjacentItems adjacentItemsOf(List<Item> displayed, String itemId) {
  final index = displayed.indexWhere((item) => item.id == itemId);
  if (index < 0) return AdjacentItems.none;
  final lastIndex = displayed.length - 1;
  return AdjacentItems(
    previousId: index > 0 ? displayed[index - 1].id : null,
    nextId: index < lastIndex ? displayed[index + 1].id : null,
  );
}

/// Neighbours of [itemId] in the displayed list (search, filters, sort) --
/// RQ-DET-007 / DEC-DET-004.
@riverpod
AdjacentItems adjacentItems(Ref ref, String itemId) => adjacentItemsOf(
  ref.watch(displayedItemsProvider).valueOrNull ?? const [],
  itemId,
);
