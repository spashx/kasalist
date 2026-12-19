// RQ-SCR-007 / RQ-SCR-004 / DEC-SCR-006 / RQ-SCR-013 / DEC-SCR-013
// Value object and pure function applying the text query and the category /
// room / tag / dossier status filters of the main screen. No Flutter or
// Riverpod dependency.
// Generated with Claude Code

import '../../domain/dossier/dossier_status_filter.dart';
import '../../domain/entities/item.dart';
import 'item_search_filter.dart';

/// Active category / room / tag / dossier status filters -- RQ-SCR-007 /
/// RQ-SCR-013.
///
/// Inside one criterion the values are OR-ed; criteria are AND-ed (DEC-SCR-006).
/// An empty set means "no restriction" for that criterion.
class InventoryFilters {
  const InventoryFilters({
    this.categories = const {},
    this.rooms = const {},
    this.tagIds = const {},
    this.dossierStatuses = const {},
  });

  static const InventoryFilters none = InventoryFilters();

  final Set<String> categories;
  final Set<String> rooms;
  final Set<String> tagIds;

  /// Dossier statuses, OR-ed like the other criteria (RQ-SCR-013 /
  /// DEC-SCR-013).
  final Set<DossierStatusFilter> dossierStatuses;

  /// True when at least one criterion restricts the list.
  /// RQ-SCR-007 / RQ-SCR-013
  bool get isActive =>
      categories.isNotEmpty ||
      rooms.isNotEmpty ||
      tagIds.isNotEmpty ||
      dossierStatuses.isNotEmpty;

  // RQ-SCR-007 / RQ-SCR-013
  InventoryFilters copyWith({
    Set<String>? categories,
    Set<String>? rooms,
    Set<String>? tagIds,
    Set<DossierStatusFilter>? dossierStatuses,
  }) => InventoryFilters(
    categories: categories ?? this.categories,
    rooms: rooms ?? this.rooms,
    tagIds: tagIds ?? this.tagIds,
    dossierStatuses: dossierStatuses ?? this.dossierStatuses,
  );

  /// True when [item] satisfies every active criterion at [now] (warranty
  /// rule) -- RQ-SCR-007 / RQ-SCR-013 / DEC-SCR-013.
  bool matches(Item item, DateTime now) {
    if (categories.isNotEmpty && !categories.contains(item.category)) {
      return false;
    }
    if (rooms.isNotEmpty && !rooms.contains(item.room)) return false;
    if (tagIds.isNotEmpty && !item.tagIds.any(tagIds.contains)) return false;
    if (dossierStatuses.isNotEmpty &&
        !dossierStatuses.any((s) => matchesDossierStatus(item, s, now))) {
      return false;
    }
    return true;
  }
}

/// Returns the items matching the text [query] and the [filters], keeping the
/// input order -- RQ-SCR-004 / RQ-SCR-007 / RQ-SCR-013.
///
/// [tagNamesById] maps tag id to tag name (any case) so that the query also
/// matches tag names (DEC-SCR-003). [now] (default: current time) dates the
/// warranty rule (DEC-SCR-013).
List<Item> applyInventoryFilters(
  List<Item> items,
  String query,
  InventoryFilters filters,
  Map<String, String> tagNamesById, {
  DateTime? now,
}) {
  final at = now ?? DateTime.now();
  final lowerQuery = query.toLowerCase();
  final lowerTags = {
    for (final entry in tagNamesById.entries)
      entry.key: entry.value.toLowerCase(),
  };
  return items
      .where(
        (item) =>
            filters.matches(item, at) &&
            itemMatchesQuery(item, lowerQuery, lowerTags),
      )
      .toList();
}
