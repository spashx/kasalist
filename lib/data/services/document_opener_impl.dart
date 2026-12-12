// RQ-DET-003 / RQ-EXP-006 / D-71
// Platform implementation of DocumentOpener: open_filex on Android,
// explorer.exe on Windows.
// Generated with Claude Code

import 'dart:io';

import 'package:open_filex/open_filex.dart';

import '../../domain/services/document_opener.dart';

/// Signature of a process launcher, injectable for tests.
typedef ProcessStarter =
    Future<Process> Function(String executable, List<String> arguments);

/// Signature of the Android opener, injectable for tests.
typedef AndroidFileOpener = Future<OpenResult> Function(String filePath);

/// Opens documents with the OS default application -- D-71.
class DocumentOpenerImpl implements DocumentOpener {
  DocumentOpenerImpl({
    bool? isWindows,
    ProcessStarter? startProcess,
    AndroidFileOpener? openOnAndroid,
  }) : _isWindows = isWindows ?? Platform.isWindows,
       _startProcess = startProcess ?? Process.start,
       _openOnAndroid = openOnAndroid ?? ((path) => OpenFilex.open(path));

  /// Windows shell that opens a file with its associated application.
  static const String windowsExplorer = 'explorer.exe';

  final bool _isWindows;
  final ProcessStarter _startProcess;
  final AndroidFileOpener _openOnAndroid;

  @override
  Future<void> open(String filePath) async {
    if (_isWindows) {
      await _startProcess(windowsExplorer, [filePath]);
      return;
    }
    final result = await _openOnAndroid(filePath);
    if (result.type != ResultType.done) {
      throw DocumentOpenException(result.message);
    }
  }
}
