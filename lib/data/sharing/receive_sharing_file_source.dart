// RQ-MED-013 / DEC-MED-013
// Android shared file source over the receive_sharing_intent plugin.
// Generated with Claude Code

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../../domain/services/shared_file_source.dart';

/// [SharedFileSource] reading the Android `ACTION_SEND` /
/// `ACTION_SEND_MULTIPLE` intents through `receive_sharing_intent` --
/// RQ-MED-013 / DEC-MED-013.
///
/// The plugin copies a shared `content://` file into the application cache
/// directory; [release] deletes such copies only.
class ReceiveSharingFileSource implements SharedFileSource {
  ReceiveSharingFileSource({
    ReceiveSharingIntent? plugin,
    Future<Directory> Function()? cacheDirectory,
  }) : _plugin = plugin ?? ReceiveSharingIntent.instance,
       _cacheDirectory = cacheDirectory ?? getTemporaryDirectory;

  final ReceiveSharingIntent _plugin;
  final Future<Directory> Function() _cacheDirectory;

  /// Shared media types that carry a file path (text and URL shares do not).
  static const Set<SharedMediaType> _fileTypes = {
    SharedMediaType.image,
    SharedMediaType.file,
  };

  // RQ-MED-013
  @override
  Future<List<String>> initialFiles() async {
    final files = await _plugin.getInitialMedia();
    // The launch share is consumed: a later engine restart must not see it.
    await _plugin.reset();
    return _pathsOf(files);
  }

  // RQ-MED-013
  @override
  Stream<List<String>> get incomingFiles =>
      _plugin.getMediaStream().map(_pathsOf);

  // RQ-MED-013
  @override
  Future<void> release(Iterable<String> paths) async {
    final cache = p.canonicalize((await _cacheDirectory()).path);
    for (final path in paths) {
      if (!p.isWithin(cache, p.canonicalize(path))) continue;
      final file = File(path);
      if (await file.exists()) await file.delete();
    }
  }

  /// Paths of the file shares among [files] -- RQ-MED-013.
  static List<String> _pathsOf(List<SharedMediaFile> files) => [
    for (final f in files)
      if (_fileTypes.contains(f.type)) f.path,
  ];
}
