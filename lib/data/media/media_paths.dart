// RQ-SEC-002 / RQ-SEC-004 / DEC-DAT-011 / DEC-MED-007
// Resolves storage keys to files under the private media root.
// Generated with Claude Code

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Thrown when a storage key is malformed or escapes the media root.
/// RQ-SEC-002 / RQ-SEC-004
class InvalidStorageKeyException implements Exception {
  const InvalidStorageKeyException(this.key);

  final String key;

  // RQ-SEC-002 / RQ-SEC-004
  @override
  String toString() => 'InvalidStorageKeyException: "$key"';
}

/// File-system layout of the media store -- RQ-SEC-002 / DEC-DAT-011 / DEC-MED-007.
///
/// - Media root: `<application support>/media/<itemId>/<file>`
/// - Temporary decrypted copies: `<temporary>/flutins_tmp/` (RQ-SEC-004)
class MediaPaths {
  const MediaPaths({required this.rootPath, required this.tempPath});

  static const String mediaFolderName = 'media';
  static const String tempFolderName = 'flutins_tmp';

  /// Separator used inside storage keys, on every platform (DEC-DAT-011).
  static const String keySeparator = '/';

  /// Suffix of the encrypted thumbnail stored next to a photo (DEC-MED-007).
  static const String thumbnailSuffix = '.thumb';

  static const String _parentSegment = '..';

  /// Absolute path of the media root.
  final String rootPath;

  /// Absolute path of the temporary export directory.
  final String tempPath;

  /// Resolves the platform directories (RQ-SEC-002).
  static Future<MediaPaths> resolve() async {
    final support = await getApplicationSupportDirectory();
    final temp = await getTemporaryDirectory();
    return MediaPaths(
      rootPath: p.join(support.path, mediaFolderName),
      tempPath: p.join(temp.path, tempFolderName),
    );
  }

  /// Builds a storage key from an item id and a file name.
  /// RQ-SEC-004 / RQ-SEC-002
  static String buildKey(String itemId, String fileName) {
    final key = '$itemId$keySeparator$fileName';
    validateKey(key);
    return key;
  }

  /// Throws [InvalidStorageKeyException] unless [key] is exactly
  /// `<segment>/<segment>` with no empty, `.` or `..` segment and no
  /// platform separator inside a segment (prevents path traversal).
  /// RQ-SEC-004 / RQ-SEC-002
  static void validateKey(String key) {
    final segments = key.split(keySeparator);
    final valid =
        segments.length == 2 &&
        segments.every(
          (s) =>
              s.isNotEmpty &&
              s != '.' &&
              s != _parentSegment &&
              !s.contains('\\') &&
              !s.contains(':'),
        );
    if (!valid) throw InvalidStorageKeyException(key);
  }

  /// Returns the item id part of a valid [key].
  /// RQ-SEC-004 / RQ-SEC-002
  static String itemIdOf(String key) {
    validateKey(key);
    return key.split(keySeparator).first;
  }

  /// Returns true when [value] looks like an absolute path written by v1.0
  /// rather than a storage key (DEC-DAT-012).
  /// RQ-SEC-004 / RQ-SEC-002
  static bool isLegacyAbsolutePath(String value) =>
      p.isAbsolute(value) ||
      p.windows.isAbsolute(value) ||
      p.posix.isAbsolute(value);

  /// Absolute file of [key].
  /// RQ-SEC-004 / RQ-SEC-002
  File fileOf(String key) {
    validateKey(key);
    return File(p.joinAll([rootPath, ...key.split(keySeparator)]));
  }

  /// Absolute thumbnail file of [key].
  /// RQ-SEC-004 / RQ-SEC-002
  File thumbnailOf(String key) => File('${fileOf(key).path}$thumbnailSuffix');

  /// Folder holding every file of [itemId].
  /// RQ-SEC-004 / RQ-SEC-002
  Directory itemFolder(String itemId) {
    validateKey(buildKey(itemId, 'x'));
    return Directory(p.join(rootPath, itemId));
  }

  /// Converts an absolute file under the root back to its storage key, or
  /// returns null when [file] is not exactly two levels below the root.
  /// RQ-SEC-004 / RQ-SEC-002
  String? keyOf(File file) {
    final relative = p.relative(file.path, from: rootPath);
    final segments = p.split(relative);
    if (segments.length != 2) return null;
    return segments.join(keySeparator);
  }
}
