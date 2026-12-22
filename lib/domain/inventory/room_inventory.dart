// RQ-INV-002 / RQ-INV-003 / DEC-INV-001 / DEC-INV-004
// Room inventory session: the room being captured, the items saved during
// the inventory and their summary. Pure Dart, immutable.
// Generated with Claude Code

import '../entities/item.dart';
import '../validation/item_completeness.dart';
import '../value_objects/money.dart';

/// Progress of one room inventory -- RQ-INV-002 / DEC-INV-001.
class RoomInventorySession {
  const RoomInventorySession(this.room, {this.items = const []});

  /// Room pre-filled on every item form of the inventory (RQ-INV-001).
  final String room;

  /// Items saved during the inventory, in save order (RQ-INV-002).
  final List<Item> items;

  /// New session with [item] appended -- RQ-INV-002 / DEC-INV-001.
  RoomInventorySession record(Item item) =>
      RoomInventorySession(room, items: [...items, item]);

  /// Figures of the items saved so far -- RQ-INV-003 / DEC-INV-004.
  RoomInventorySummary get summary => RoomInventorySummary.of(items);
}

/// Figures shown when a room inventory ends -- RQ-INV-003 / DEC-INV-004.
class RoomInventorySummary {
  const RoomInventorySummary({
    required this.itemCount,
    required this.incompleteCount,
    required this.totalValue,
  });

  /// Counts [items], their incomplete ones (RQ-OBJ-021 / DEC-OBJ-010) and sums
  /// their [Item.value] (RQ-SCR-006 / DEC-NFR-018) -- RQ-INV-003 / DEC-INV-004.
  factory RoomInventorySummary.of(Iterable<Item> items) {
    var count = 0;
    var incomplete = 0;
    var total = Money.zero;
    for (final item in items) {
      count++;
      if (isIncomplete(item)) incomplete++;
      total += item.value;
    }
    return RoomInventorySummary(
      itemCount: count,
      incompleteCount: incomplete,
      totalValue: total,
    );
  }

  final int itemCount;
  final int incompleteCount;

  /// Sum of the item values, DEC-NFR-018.
  final Money totalValue;
}
