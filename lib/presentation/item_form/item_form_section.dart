// RQ-DET-008 / RQ-OBJ-024 / DEC-DET-010
// Sections of the item edit form that an entry point can bring into view.
// Generated with Claude Code

/// Section of the item form, in display order -- RQ-DET-008 / DEC-DET-010.
enum ItemFormSection {
  photos,
  identification,
  purchase,
  location,
  documents,
  custom,
  notes;

  /// Section named [name], or null when [name] is null or unknown
  /// (DEC-DET-010: an unknown value falls back to the top of the form).
  static ItemFormSection? fromName(String? name) {
    for (final section in values) {
      if (section.name == name) return section;
    }
    return null;
  }
}
