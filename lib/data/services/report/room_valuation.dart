// RQ-EXP-013 / DEC-EXP-019 / DEC-NFR-018
// Room valuation of the PDF report: items grouped by room, items without room
// last, declared values, room subtotals and grand total.
// Generated with Claude Code

import '../../../domain/entities/item.dart';
import '../../../domain/value_objects/money.dart';

/// Items of one room with their subtotal -- RQ-EXP-013 / DEC-EXP-019.
class RoomValuationGroup {
  const RoomValuationGroup(this.room, this.items);

  /// Trimmed room name, or the "No room" label.
  final String room;

  /// Items in report order; each is valued at [Item.value] (DEC-NFR-018).
  final List<Item> items;

  /// Sum of the declared values of [items] -- RQ-EXP-013.
  Money get subtotal => items.fold(Money.zero, (sum, i) => sum + i.value);
}

/// Room groups of a report -- RQ-EXP-013 / DEC-EXP-019.
class RoomValuation {
  const RoomValuation(this.groups);

  final List<RoomValuationGroup> groups;

  /// Sum of every room subtotal -- RQ-EXP-013.
  Money get grandTotal => groups.fold(Money.zero, (sum, g) => sum + g.subtotal);
}

/// Groups [items] by trimmed room in order of first appearance, items with a
/// blank or missing room last under [noRoomLabel] -- RQ-EXP-013 / DEC-EXP-019.
RoomValuation buildRoomValuation(
  List<Item> items, {
  required String noRoomLabel,
}) {
  final rooms = <String, List<Item>>{};
  final withoutRoom = <Item>[];
  for (final item in items) {
    final room = item.room?.trim() ?? '';
    if (room.isEmpty) {
      withoutRoom.add(item);
    } else {
      rooms.putIfAbsent(room, () => []).add(item);
    }
  }
  return RoomValuation([
    for (final MapEntry(:key, :value) in rooms.entries)
      RoomValuationGroup(key, value),
    if (withoutRoom.isNotEmpty) RoomValuationGroup(noRoomLabel, withoutRoom),
  ]);
}
