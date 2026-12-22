// RQ-MED-013 / DEC-MED-013
// Domain contract: files shared to the application by other applications.
// This file must NEVER import from lib/data/ or lib/presentation/.
// Generated with Claude Code

/// Source of the files shared to the application by other applications --
/// RQ-MED-013 / DEC-MED-013.
abstract interface class SharedFileSource {
  /// Paths of the files shared when the application was launched by a share;
  /// empty otherwise -- RQ-MED-013.
  Future<List<String>> initialFiles();

  /// Paths of the files of each share received while the application runs --
  /// RQ-MED-013.
  Stream<List<String>> get incomingFiles;

  /// Called once [paths] are imported or abandoned: deletes the temporary
  /// copies made by the platform, never a source file -- RQ-MED-013.
  Future<void> release(Iterable<String> paths);
}
