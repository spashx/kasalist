// RQ-OBJ-001 (v2.0 amendment) / DEC-DAT-014
// Physical condition of an inventory item.
// Pure Dart -- no dependency on Flutter or any infrastructure package.
// Generated with Claude Code

/// Condition of an item, from best to worst -- RQ-OBJ-001 / DEC-DAT-014.
///
/// Persisted by [name]; never rename a value without a data migration.
enum ItemCondition {
  newItem,
  veryGood,
  good,
  fair,
  poor;

  /// Returns the condition whose [name] equals [value], or `null` when
  /// [value] is null or unknown (forward compatibility with newer backups).
  /// RQ-OBJ-001
  static ItemCondition? fromName(String? value) {
    if (value == null) return null;
    for (final condition in values) {
      if (condition.name == value) return condition;
    }
    return null;
  }
}
