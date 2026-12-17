// RQ-BCK-002 / RQ-MED-005 / RQ-MED-006 / RQ-MED-007 / RQ-OBJ-017 / RQ-SEC-002 / RQ-SEC-003 / RQ-SEC-004 / DEC-MED-007 / DEC-MED-010 / DEC-MED-011
// MediaStore implementation: compressed photos, AES-256-GCM encrypted files,
// thumbnails, temporary decrypted copies and garbage collection.
// Generated with Claude Code

import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../domain/entities/media_attachment.dart';
import '../../domain/services/media_store.dart';
import 'media_cipher.dart';
import 'media_paths.dart';
import 'photo_processor.dart';

/// Encrypted, file-based [MediaStore] -- ADR-MED-002.
/// RQ-BCK-002 / RQ-MED-005 / RQ-MED-006 / RQ-MED-007 / RQ-OBJ-017 / RQ-SEC-002
/// RQ-SEC-003 / RQ-SEC-004
class EncryptedMediaStore implements MediaStore {
  EncryptedMediaStore({
    required MediaPaths paths,
    required MediaCipher cipher,
    PhotoProcessor processor = const PhotoProcessor(),
    Uuid uuid = const Uuid(),
  }) : _paths = paths,
       _cipher = cipher,
       _processor = processor,
       _uuid = uuid;

  final MediaPaths _paths;
  final MediaCipher _cipher;
  final PhotoProcessor _processor;
  final Uuid _uuid;

  static const String _partialSuffix = '.part';
  static const int _maxExtensionLength = 10;
  static final RegExp _unsafeFileNameChars = RegExp(r'[<>:"/\\|?*\x00-\x1F]');
  static const String _unsafeReplacement = '_';

  // -------------------------------------------------------------------------
  // Import
  // -------------------------------------------------------------------------

  // RQ-BCK-002 / RQ-MED-005 / RQ-MED-006 / RQ-MED-007 / RQ-OBJ-017 / RQ-SEC-002
  // RQ-SEC-003 / RQ-SEC-004
  @override
  Future<String> importFile(
    String sourcePath, {
    required String itemId,
    required MediaType type,
  }) async {
    final bytes = await File(sourcePath).readAsBytes();
    return _store(bytes, itemId: itemId, fileName: sourcePath, type: type);
  }

  // RQ-BCK-002 / RQ-MED-005 / RQ-MED-006 / RQ-MED-007 / RQ-OBJ-017 / RQ-SEC-002
  // RQ-SEC-003 / RQ-SEC-004
  @override
  Future<String> importLegacyFile(
    String absolutePath, {
    required String itemId,
    required MediaType type,
  }) async {
    // Legacy photos keep their pixels (no recompression, RQ-NFR-005); the
    // thumbnail is still generated. The source is NOT deleted here: the
    // caller deletes it once the database row points to the new key.
    final bytes = await File(absolutePath).readAsBytes();
    return _store(
      bytes,
      itemId: itemId,
      fileName: absolutePath,
      type: type,
      recompress: false,
    );
  }

  // RQ-BCK-002 / RQ-MED-005 / RQ-MED-006 / RQ-MED-007 / RQ-OBJ-017 / RQ-SEC-002
  // RQ-SEC-003 / RQ-SEC-004
  @override
  Future<String> importBytes(
    Uint8List bytes, {
    required String itemId,
    required String fileName,
    required MediaType type,
  }) => _store(bytes, itemId: itemId, fileName: fileName, type: type);

  /// Stores [bytes] exactly as given (no re-encoding) under a fresh key and
  /// regenerates the thumbnail of photos -- used by restore (RQ-BCK-002 /
  /// DEC-BCK-004) so that restored media are byte-identical to the backed-up ones.
  Future<String> importVerbatim(
    Uint8List bytes, {
    required String itemId,
    required String fileName,
    required MediaType type,
  }) => _store(
    bytes,
    itemId: itemId,
    fileName: fileName,
    type: type,
    recompress: false,
  );

  // RQ-BCK-002 / RQ-MED-005 / RQ-MED-006 / RQ-MED-007 / RQ-OBJ-017 / RQ-SEC-002
  // RQ-SEC-003 / RQ-SEC-004
  Future<String> _store(
    Uint8List bytes, {
    required String itemId,
    required String fileName,
    required MediaType type,
    bool recompress = true,
  }) async {
    var content = bytes;
    Uint8List? thumbnail;
    var extension = _safeExtension(fileName);

    if (type == MediaType.photo) {
      final processed = await _processor.normalize(bytes);
      // RQ-MED-007 / DEC-MED-007: a user photo must be stored as JPEG.
      if (recompress && !processed.isJpeg) {
        throw const UnsupportedPhotoException();
      }
      thumbnail = processed.thumbnail;
      if (recompress) {
        content = processed.bytes;
        if (processed.isJpeg) extension = PhotoProcessor.jpegExtension;
      }
    }

    final key = MediaPaths.buildKey(itemId, '${_uuid.v4()}$extension');
    await _writeEncrypted(_paths.fileOf(key), content);
    if (thumbnail != null) {
      await _writeEncrypted(_paths.thumbnailOf(key), thumbnail);
    }
    return key;
  }

  /// Lower-cased extension of [fileName] including the dot, or '' when the
  /// extension is missing or unreasonably long.
  /// RQ-BCK-002 / RQ-MED-005 / RQ-MED-006 / RQ-MED-007 / RQ-OBJ-017
  /// RQ-SEC-002 / RQ-SEC-003 / RQ-SEC-004
  static String _safeExtension(String fileName) {
    final ext = p.extension(fileName).toLowerCase();
    final safe = ext.replaceAll(_unsafeFileNameChars, '');
    return safe.length > _maxExtensionLength ? '' : safe;
  }

  // -------------------------------------------------------------------------
  // Copy / read
  // -------------------------------------------------------------------------

  // RQ-BCK-002 / RQ-MED-005 / RQ-MED-006 / RQ-MED-007 / RQ-OBJ-017 / RQ-SEC-002
  // RQ-SEC-003 / RQ-SEC-004
  @override
  Future<String> duplicate(
    String storageKey, {
    required String targetItemId,
  }) async {
    final source = _paths.fileOf(storageKey);
    final ext = p.extension(source.path);
    final newKey = MediaPaths.buildKey(targetItemId, '${_uuid.v4()}$ext');
    final target = _paths.fileOf(newKey);
    await target.parent.create(recursive: true);
    await source.copy(target.path);
    final thumb = _paths.thumbnailOf(storageKey);
    if (await thumb.exists()) {
      await thumb.copy(_paths.thumbnailOf(newKey).path);
    }
    return newKey;
  }

  // RQ-BCK-002 / RQ-MED-005 / RQ-MED-006 / RQ-MED-007 / RQ-OBJ-017 / RQ-SEC-002
  // RQ-SEC-003 / RQ-SEC-004
  @override
  Future<Uint8List> read(String storageKey) async {
    final data = await _paths.fileOf(storageKey).readAsBytes();
    return _cipher.decrypt(data);
  }

  // RQ-BCK-002 / RQ-MED-005 / RQ-MED-006 / RQ-MED-007 / RQ-OBJ-017 / RQ-SEC-002
  // RQ-SEC-003 / RQ-SEC-004
  @override
  Future<Uint8List> readThumbnail(String storageKey) async {
    final thumb = _paths.thumbnailOf(storageKey);
    if (await thumb.exists()) {
      return _cipher.decrypt(await thumb.readAsBytes());
    }
    return read(storageKey);
  }

  // RQ-BCK-002 / RQ-MED-005 / RQ-MED-006 / RQ-MED-007 / RQ-OBJ-017 / RQ-SEC-002
  // RQ-SEC-003 / RQ-SEC-004
  @override
  Future<String> exportToTemp(
    String storageKey, {
    required String fileName,
  }) async {
    final clear = await read(storageKey);
    final folder = Directory(p.join(_paths.tempPath, _uuid.v4()));
    await folder.create(recursive: true);
    final target = File(p.join(folder.path, sanitizeFileName(fileName)));
    await target.writeAsBytes(clear, flush: true);
    return target.path;
  }

  // RQ-BCK-002 / RQ-MED-005 / RQ-MED-006 / RQ-MED-007 / RQ-OBJ-017 / RQ-SEC-002
  // RQ-SEC-003 / RQ-SEC-004
  @override
  Future<String> tempDirectoryPath() async {
    await Directory(_paths.tempPath).create(recursive: true);
    return _paths.tempPath;
  }

  /// Replaces characters forbidden in Windows / Android file names.
  /// RQ-BCK-002 / RQ-MED-005 / RQ-MED-006 / RQ-MED-007 / RQ-OBJ-017
  /// RQ-SEC-002 / RQ-SEC-003 / RQ-SEC-004
  static String sanitizeFileName(String name) {
    final cleaned = name.replaceAll(_unsafeFileNameChars, _unsafeReplacement);
    return cleaned.trim().isEmpty ? _unsafeReplacement : cleaned;
  }

  // -------------------------------------------------------------------------
  // Deletion and maintenance
  // -------------------------------------------------------------------------

  // RQ-BCK-002 / RQ-MED-005 / RQ-MED-006 / RQ-MED-007 / RQ-OBJ-017 / RQ-SEC-002
  // RQ-SEC-003 / RQ-SEC-004
  @override
  Future<void> delete(Iterable<String> storageKeys) async {
    for (final key in storageKeys) {
      await _deleteIfExists(_paths.fileOf(key));
      await _deleteIfExists(_paths.thumbnailOf(key));
    }
  }

  // RQ-BCK-002 / RQ-MED-005 / RQ-MED-006 / RQ-MED-007 / RQ-OBJ-017 / RQ-SEC-002
  // RQ-SEC-003 / RQ-SEC-004
  @override
  Future<void> deleteItemFolder(String itemId) async {
    final folder = _paths.itemFolder(itemId);
    if (await folder.exists()) await folder.delete(recursive: true);
  }

  // RQ-BCK-002 / RQ-MED-005 / RQ-MED-006 / RQ-MED-007 / RQ-OBJ-017 / RQ-SEC-002
  // RQ-SEC-003 / RQ-SEC-004
  @override
  Future<void> purgeTemp() async {
    final temp = Directory(_paths.tempPath);
    if (await temp.exists()) await temp.delete(recursive: true);
  }

  // RQ-BCK-002 / RQ-MED-005 / RQ-MED-006 / RQ-MED-007 / RQ-OBJ-017 / RQ-SEC-002
  // RQ-SEC-003 / RQ-SEC-004
  @override
  Future<int> collectGarbage(Set<String> referencedKeys) async {
    final root = Directory(_paths.rootPath);
    if (!await root.exists()) return 0;

    var removed = 0;
    await for (final entity in root.list(recursive: true, followLinks: false)) {
      if (entity is! File) continue;
      if (_isReferenced(entity, referencedKeys)) continue;
      await entity.delete();
      removed++;
    }
    await for (final entity in root.list(followLinks: false)) {
      if (entity is Directory && await entity.list().isEmpty) {
        await entity.delete();
      }
    }
    return removed;
  }

  // RQ-BCK-002 / RQ-MED-005 / RQ-MED-006 / RQ-MED-007 / RQ-OBJ-017 / RQ-SEC-002
  // RQ-SEC-003 / RQ-SEC-004
  bool _isReferenced(File file, Set<String> referencedKeys) {
    var path = file.path;
    if (path.endsWith(MediaPaths.thumbnailSuffix)) {
      path = path.substring(0, path.length - MediaPaths.thumbnailSuffix.length);
    }
    final key = _paths.keyOf(File(path));
    return key != null && referencedKeys.contains(key);
  }

  // -------------------------------------------------------------------------
  // Helpers
  // -------------------------------------------------------------------------

  /// Writes encrypted [clear] to a temporary sibling then renames it, so a
  /// crash never leaves a truncated file under a valid key.
  /// RQ-BCK-002 / RQ-MED-005 / RQ-MED-006 / RQ-MED-007 / RQ-OBJ-017
  /// RQ-SEC-002 / RQ-SEC-003 / RQ-SEC-004
  Future<void> _writeEncrypted(File target, Uint8List clear) async {
    await target.parent.create(recursive: true);
    final partial = File('${target.path}$_partialSuffix');
    await partial.writeAsBytes(await _cipher.encrypt(clear), flush: true);
    await partial.rename(target.path);
  }

  // RQ-BCK-002 / RQ-MED-005 / RQ-MED-006 / RQ-MED-007 / RQ-OBJ-017 / RQ-SEC-002
  // RQ-SEC-003 / RQ-SEC-004
  static Future<void> _deleteIfExists(File file) async {
    if (await file.exists()) await file.delete();
  }
}
