// RQ-TAG-005 / DEC-SCR-012
// Domain validation of tag names (uniqueness, case-insensitive, trimmed).
// Pure Dart -- no dependency on Flutter, Drift, or any infrastructure package.
// Generated with Claude Code

import '../entities/tag.dart';

/// Returns true when [name] can be used for a tag -- RQ-TAG-005 / DEC-SCR-012.
///
/// The name is trimmed and compared case-insensitively against [tags]. A
/// blank name is never available. When renaming, pass the tag's own id as
/// [excludeId] so that an unchanged name stays valid.
bool isTagNameAvailable(String name, Iterable<Tag> tags, {String? excludeId}) {
  final wanted = name.trim().toLowerCase();
  if (wanted.isEmpty) return false;
  return !tags.any(
    (tag) => tag.id != excludeId && tag.name.trim().toLowerCase() == wanted,
  );
}

/// Returns [tags] sorted alphabetically, case-insensitive -- RQ-TAG-001 /
/// DEC-SCR-012. The input is not modified.
List<Tag> sortTagsByName(Iterable<Tag> tags) {
  return [...tags]
    ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
}
