// RQ-SCR-014 / DEC-SCR-014 / DEC-SCR-016 / RQ-SET-003
// JSON encoding of the saved searches stored as one settings value.
// Generated with Claude Code

import 'dart:convert';

import '../../domain/dossier/dossier_status_filter.dart';
import '../../domain/value_objects/saved_search.dart';

/// Encodes saved searches as a JSON array of objects -- RQ-SCR-014 /
/// DEC-SCR-014. Never rename a field: stored databases and backups use them.
abstract final class SavedSearchCodec {
  SavedSearchCodec._();

  static const String _name = 'name';
  static const String _query = 'query';
  static const String _categories = 'categories';
  static const String _rooms = 'rooms';
  static const String _tagIds = 'tagIds';
  static const String _dossierStatuses = 'dossierStatuses';

  /// JSON text of [searches], order kept -- RQ-SCR-014 / DEC-SCR-014.
  static String encode(List<SavedSearch> searches) => jsonEncode([
    for (final s in searches)
      {
        _name: s.name,
        _query: s.query,
        _categories: s.categories.toList(),
        _rooms: s.rooms.toList(),
        _tagIds: s.tagIds.toList(),
        _dossierStatuses: [for (final d in s.dossierStatuses) d.name],
      },
  ]);

  /// Saved searches of [json]; malformed text gives an empty list and invalid
  /// entries or unknown statuses are skipped -- RQ-SCR-014 / DEC-SCR-016.
  static List<SavedSearch> decode(String? json) {
    if (json == null) return const [];
    final Object? root;
    try {
      root = jsonDecode(json);
    } on FormatException {
      return const [];
    }
    if (root is! List) return const [];
    return [
      for (final entry in root)
        if (_decodeEntry(entry) case final SavedSearch search) search,
    ];
  }

  /// One saved search, or null when [entry] has no usable name -- DEC-SCR-016.
  static SavedSearch? _decodeEntry(Object? entry) {
    if (entry is! Map) return null;
    final name = entry[_name];
    if (name is! String || name.trim().isEmpty) return null;
    final query = entry[_query];
    return SavedSearch(
      name: name,
      query: query is String ? query : '',
      categories: _strings(entry[_categories]),
      rooms: _strings(entry[_rooms]),
      tagIds: _strings(entry[_tagIds]),
      dossierStatuses: {
        for (final value in _strings(entry[_dossierStatuses]))
          ?DossierStatusFilter.fromName(value),
      },
    );
  }

  /// String elements of [value] when it is a list -- DEC-SCR-016.
  static Set<String> _strings(Object? value) =>
      value is List ? {...value.whereType<String>()} : const {};
}
