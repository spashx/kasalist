// RQ-OBJ-007 / RQ-SCR-002 / RQ-SCR-003 / RQ-SCR-005 / DEC-OBJ-001 / DEC-NFR-019
// Sort configuration value objects for the item list.
// Pure Dart -- no dependency on Flutter, Drift, or Riverpod.
// v2.0: sortable fields of the RQ-SCR-002 amendment, item comparator with
// missing values last (DEC-NFR-019), name-based (de)serialisation (RQ-SCR-005).
// Generated with Claude Code

import '../entities/item.dart';

/// The item property by which the list can be sorted -- RQ-SCR-002 / DEC-OBJ-001.
///
/// Persisted by [name] (RQ-SCR-005); never rename a value.
enum ItemSortField {
  name,
  category,
  acquisitionDate,
  purchasePrice,
  replacementValue,
  room,
  createdAt;

  /// Returns the field whose [name] equals [value], or `null` when unknown.
  /// RQ-SCR-005 / RQ-SCR-002
  static ItemSortField? fromName(String? value) {
    for (final field in values) {
      if (field.name == value) return field;
    }
    return null;
  }
}

/// Sort direction.
/// RQ-OBJ-007 / RQ-SCR-002 / RQ-SCR-003 / RQ-SCR-005
enum SortDirection {
  ascending,
  descending;

  /// Returns the direction whose [name] equals [value], or `null` when unknown.
  /// RQ-OBJ-007 / RQ-SCR-002 / RQ-SCR-003 / RQ-SCR-005
  static SortDirection? fromName(String? value) {
    for (final direction in values) {
      if (direction.name == value) return direction;
    }
    return null;
  }
}

/// Returns the comparable sort key of [item] for [field], or `null` when the
/// item has no value for that field (DEC-NFR-019).
/// RQ-OBJ-007 / RQ-SCR-002 / RQ-SCR-003 / RQ-SCR-005
Comparable<Object>? _sortKey(Item item, ItemSortField field) {
  String? text(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed.toLowerCase();
  }

  return switch (field) {
        ItemSortField.name => text(item.name),
        ItemSortField.category => text(item.category),
        ItemSortField.acquisitionDate => item.acquisitionDate,
        ItemSortField.purchasePrice => item.purchasePrice?.minorUnits,
        ItemSortField.replacementValue => item.replacementValue?.minorUnits,
        ItemSortField.room => text(item.room),
        ItemSortField.createdAt => item.createdAt,
      }
      as Comparable<Object>?;
}

/// Immutable combination of [ItemSortField] and [SortDirection] -- DEC-OBJ-001.
///
/// The default sort (RQ-SCR-003) is [ItemSortField.name] / [SortDirection.ascending].
class SortOption {
  const SortOption({required this.field, required this.direction});

  /// Default sort: ascending alphabetical by name (RQ-SCR-003).
  static const SortOption defaultSort = SortOption(
    field: ItemSortField.name,
    direction: SortDirection.ascending,
  );

  final ItemSortField field;
  final SortDirection direction;

  /// Returns a copy with [direction] toggled between ascending and descending.
  /// RQ-SCR-003
  SortOption toggleDirection() => SortOption(
    field: field,
    direction: direction == SortDirection.ascending
        ? SortDirection.descending
        : SortDirection.ascending,
  );

  /// Returns a copy with [field] changed; direction resets to ascending.
  /// RQ-SCR-003
  SortOption withField(ItemSortField field) =>
      SortOption(field: field, direction: SortDirection.ascending);

  /// Compares two items according to this option -- RQ-SCR-002 / DEC-NFR-019.
  ///
  /// Items without a value for [field] are placed last whatever the
  /// direction; ties (including two missing values) are broken by name
  /// ascending, then by id for a total, stable order.
  int compare(Item a, Item b) {
    final keyA = _sortKey(a, field);
    final keyB = _sortKey(b, field);

    int result;
    if (keyA == null && keyB == null) {
      result = 0;
    } else if (keyA == null) {
      return 1;
    } else if (keyB == null) {
      return -1;
    } else {
      result = keyA.compareTo(keyB);
      if (direction == SortDirection.descending) result = -result;
    }

    if (result != 0) return result;
    final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
    return byName != 0 ? byName : a.id.compareTo(b.id);
  }

  /// Sorts a copy of [items] with [compare].
  /// RQ-SCR-003
  List<Item> sorted(Iterable<Item> items) =>
      List<Item>.of(items)..sort(compare);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SortOption &&
          field == other.field &&
          direction == other.direction;

  // RQ-SCR-003
  @override
  int get hashCode => Object.hash(field, direction);
}
