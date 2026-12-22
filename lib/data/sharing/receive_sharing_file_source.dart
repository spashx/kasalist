// RQ-MED-013 / DEC-MED-013 / DEC-MED-016
// Android shared file source over the receive_sharing_intent plugin.
// Generated with Claude Code

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../../domain/services/shared_file_source.dart';
import '../../domain/value_objects/external_file_batch.dart';
import '../../domain/value_objects/external_file_signature.dart';

/// [SharedFileSource] reading the Android `ACTION_SEND` /
/// `ACTION_SEND_MULTIPLE` intents through `receive_sharing_intent` --
/// RQ-MED-013 / DEC-MED-013.
///
/// The plugin copies a shared `content://` file into the application cache
/// directory; [release] deletes such copies only. A copy without a recognised
/// extension is renamed with the extension of its reported MIME type, or else
/// of its first bytes, so that it is classified by type (DEC-MED-016,
/// TASK-NFR-015).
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
      _plugin.getMediaStream().asyncMap(_pathsOf);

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

  /// Paths of the file shares among [files], typed by [_typed] -- RQ-MED-013
  /// / DEC-MED-016.
  Future<List<String>> _pathsOf(List<SharedMediaFile> files) async => [
    for (final f in files)
      if (_fileTypes.contains(f.type)) await _typed(f),
  ];

  /// Path of [file], renamed with the extension of its MIME type or content
  /// when it is a cache copy without a recognised extension -- RQ-MED-013 /
  /// DEC-MED-016.
  Future<String> _typed(SharedMediaFile file) async {
    final path = file.path;
    if (_hasKnownExtension(path)) return path;
    final cache = p.canonicalize((await _cacheDirectory()).path);
    final copy = File(path);
    if (!p.isWithin(cache, p.canonicalize(path)) || !await copy.exists()) {
      return path;
    }
    final extension =
        ExternalFileSignature.extensionForMimeType(file.mimeType) ??
        ExternalFileSignature.extensionForHeader(await _headerOf(copy));
    if (extension == null) return path;
    final renamed = await copy.rename('$path$_extensionSeparator$extension');
    return renamed.path;
  }

  static const String _extensionSeparator = '.';

  /// Whether the extension of [path] is one the classification knows
  /// -- RQ-MED-013 / DEC-MED-016.
  static bool _hasKnownExtension(String path) {
    final extension = p.extension(path).toLowerCase().replaceFirst(
      _extensionSeparator,
      '',
    );
    return ExternalFileBatch.imageExtensions.contains(extension) ||
        ExternalFileBatch.undecodableImageExtensions.contains(extension) ||
        extension == ExternalFileBatch.pdfExtension;
  }

  /// First [ExternalFileSignature.headerLength] bytes of [file] -- RQ-MED-013.
  static Future<List<int>> _headerOf(File file) async {
    final handle = await file.open();
    try {
      return await handle.read(ExternalFileSignature.headerLength);
    } finally {
      await handle.close();
    }
  }
}
