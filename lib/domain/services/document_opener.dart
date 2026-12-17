// RQ-DET-003 / RQ-EXP-006 / DEC-NFR-021
// Domain contract: open a file with the operating system default application.
// This file must NEVER import from lib/data/ or lib/presentation/.
// Generated with Claude Code

/// Opens a local file with the OS default application -- RQ-DET-003 / DEC-NFR-021.
abstract interface class DocumentOpener {
  /// Opens [filePath]; throws [DocumentOpenException] when no application
  /// can handle it or the platform refuses.
  /// RQ-DET-003 / RQ-EXP-006
  Future<void> open(String filePath);
}

/// Raised when a document cannot be opened.
/// RQ-DET-003 / RQ-EXP-006
class DocumentOpenException implements Exception {
  const DocumentOpenException(this.message);

  final String message;

  // RQ-DET-003 / RQ-EXP-006
  @override
  String toString() => message;
}
