// RQ-MED-013 / DEC-MED-013
// Configurable SharedFileSource fake shared by the external file intake tests.
// Generated with Claude Code

import 'dart:async';

import 'package:flutins/domain/services/shared_file_source.dart';

/// Returns configured initial files, emits pushed shares and records released
/// paths -- RQ-MED-013 / DEC-MED-013.
class FakeSharedFileSource implements SharedFileSource {
  FakeSharedFileSource({this.initial = const []});

  List<String> initial;
  final StreamController<List<String>> _incoming =
      StreamController<List<String>>.broadcast();
  final List<String> released = [];

  /// Simulates a share received while the application runs -- RQ-MED-013.
  void share(List<String> paths) => _incoming.add(paths);

  // RQ-MED-013
  @override
  Future<List<String>> initialFiles() async => initial;

  // RQ-MED-013
  @override
  Stream<List<String>> get incomingFiles => _incoming.stream;

  // RQ-MED-013
  @override
  Future<void> release(Iterable<String> paths) async => released.addAll(paths);
}
