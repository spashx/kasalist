// RQ-EXP-003 / RQ-EXP-004 / DEC-EXP-007 / DEC-SCR-008
// Domain-level interface for saving an exported file where the user wants.
// Pure Dart -- no dependency on Flutter, file_picker, or any infrastructure.
// Generated with Claude Code (v2.0 changes)

/// Contract for copying a generated export to a user-chosen location
/// -- RQ-EXP-004 / DEC-SCR-008 / ISS-004.
///
/// The concrete implementation lives in lib/data/services/.
abstract interface class SaveLocationService {
  /// Lets the user pick a destination for the file at [sourcePath] (named
  /// [suggestedName] in the dialog) and copies the file there.
  ///
  /// Returns the saved path, or `null` when the user cancels.
  /// RQ-EXP-004 / RQ-EXP-003
  Future<String?> saveCopy(String sourcePath, {required String suggestedName});
}
