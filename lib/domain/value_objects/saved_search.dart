// RQ-SCR-014 / DEC-SCR-014 / DEC-SCR-015
// Named combination of search text and filters kept in the user settings.
// Pure Dart -- no dependency on Flutter or any infrastructure package.
// Generated with Claude Code

import '../dossier/dossier_status_filter.dart';

/// Saved search text and filters -- RQ-SCR-014 / DEC-SCR-014.
class SavedSearch {
  const SavedSearch({
    required this.name,
    this.query = '',
    this.categories = const {},
    this.rooms = const {},
    this.tagIds = const {},
    this.dossierStatuses = const {},
  });

  /// Display name, unique ignoring case and padding (DEC-SCR-015).
  final String name;
  final String query;
  final Set<String> categories;
  final Set<String> rooms;
  final Set<String> tagIds;
  final Set<DossierStatusFilter> dossierStatuses;

  /// Comparison key of a name: trimmed, lower case -- DEC-SCR-015.
  static String nameKey(String name) => name.trim().toLowerCase();

  /// Comparison key of this search's name -- DEC-SCR-015.
  String get key => nameKey(name);

  // RQ-SCR-014
  static bool _sameSet<T>(Set<T> a, Set<T> b) =>
      a.length == b.length && a.containsAll(b);

  // RQ-SCR-014
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SavedSearch &&
          name == other.name &&
          query == other.query &&
          _sameSet(categories, other.categories) &&
          _sameSet(rooms, other.rooms) &&
          _sameSet(tagIds, other.tagIds) &&
          _sameSet(dossierStatuses, other.dossierStatuses);

  // RQ-SCR-014
  @override
  int get hashCode => Object.hash(
    name,
    query,
    Object.hashAllUnordered(categories),
    Object.hashAllUnordered(rooms),
    Object.hashAllUnordered(tagIds),
    Object.hashAllUnordered(dossierStatuses),
  );
}
