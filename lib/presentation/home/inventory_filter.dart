// RQ-SCR-007 / RQ-SCR-004 / DEC-SCR-006
// Value object and pure function applying the text query and the category /
// room / tag filters of the main screen. No Flutter or Riverpod dependency.
// Generated with Claude Code

import '../../domain/entities/item.dart';
import 'item_search_filter.dart';

/// Active category / room / tag filters -- RQ-SCR-007.
///
/// Inside one criterion the values are OR-ed; criteria are AND-ed (DEC-SCR-006).
/// An empty set means "no restriction" for that criterion.
class InventoryFilters {
  const InventoryFilters({
    this.categories = const {},
    this.rooms = const {},
    this.tagIds = const {},
  });

  static const InventoryFilters none = InventoryFilters();

  final Set<String> categories;
  final Set<String> rooms;
  final Set<String> tagIds;

  /// True when at least one criterion restricts the list.
  /// RQ-SCR-007
  bool get isActive =>
      categories.isNotEmpty || rooms.isNotEmpty || tagIds.isNotEmpty;

  // RQ-SCR-007
  InventoryFilters copyWith({
    Set<String>? categories,
    Set<String>? rooms,
    Set<String>? tagIds,
  }) => InventoryFilters(
    categories: categories ?? this.categories,
    rooms: rooms ?? this.rooms,
    tagIds: tagIds ?? this.tagIds,
  );

  /// True when [item] satisfies every active criterion -- RQ-SCR-007.
  bool matches(Item item) {
    if (categories.isNotEmpty && !categories.contains(item.category)) {
      return false;
    }
    if (rooms.isNotEmpty && !rooms.contains(item.room)) return false;
    if (tagIds.isNotEmpty && !item.tagIds.any(tagIds.contains)) return false;
    return true;
  }
}

/// Returns the items matching the text [query] and the [filters], keeping the
/// input order -- RQ-SCR-004 / RQ-SCR-007.
///
/// [tagNamesById] maps tag id to tag name (any case) so that the query also
/// matches tag names (DEC-SCR-003).
List<Item> applyInventoryFilters(
  List<Item> items,
  String query,
  InventoryFilters filters,
  Map<String, String> tagNamesById,
) {
  final lowerQuery = query.toLowerCase();
  final lowerTags = {
    for (final entry in tagNamesById.entries)
      entry.key: entry.value.toLowerCase(),
  };
  return items
      .where(
        (item) =>
            filters.matches(item) &&
            itemMatchesQuery(item, lowerQuery, lowerTags),
      )
      .toList();
}
