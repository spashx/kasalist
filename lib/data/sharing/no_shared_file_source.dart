// RQ-MED-013 / DEC-MED-013
// Shared file source of the platforms that receive no share (Windows).
// Generated with Claude Code

import '../../domain/services/shared_file_source.dart';

/// [SharedFileSource] that never receives a file -- RQ-MED-013 / DEC-MED-013.
class NoSharedFileSource implements SharedFileSource {
  const NoSharedFileSource();

  // RQ-MED-013
  @override
  Future<List<String>> initialFiles() async => const [];

  // RQ-MED-013
  @override
  Stream<List<String>> get incomingFiles => const Stream.empty();

  // RQ-MED-013
  @override
  Future<void> release(Iterable<String> paths) async {}
}
