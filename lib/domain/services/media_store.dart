// RQ-MED-005 / RQ-MED-006 / RQ-MED-007 / RQ-SEC-002 / RQ-SEC-003 / RQ-SEC-004 / DEC-MED-007
// Domain contract of the media store: the single owner of media bytes.
// Lives in Domain; implementation lives in Data (Clean Architecture DEC-NFR-009).
// This file must NEVER import from lib/data/ or lib/presentation/.
// Generated with Claude Code

import 'dart:typed_data';

import '../entities/media_attachment.dart';

/// A user photo import whose bytes cannot be decoded as an image is rejected
/// -- RQ-MED-007 / DEC-MED-007.
class UnsupportedPhotoException implements Exception {
  const UnsupportedPhotoException();

  // RQ-MED-007
  @override
  String toString() => 'UnsupportedPhotoException';
}

/// Stores, reads and deletes media files -- ADR-MED-002 DEC-MED-007.
///
/// A file is identified by its storage key (`<itemId>/<file>`, DEC-DAT-011).
/// Implementations compress photos (RQ-MED-007) and encrypt every file at
/// rest (RQ-SEC-003).
abstract interface class MediaStore {
  /// Imports the file at [sourcePath] for [itemId] and returns its key.
  /// Throws [UnsupportedPhotoException] for an undecodable photo (RQ-MED-007).
  Future<String> importFile(
    String sourcePath, {
    required String itemId,
    required MediaType type,
  });

  /// Imports a plaintext file left by v1.0 at [absolutePath] (ADR-DAT-004 DEC-DAT-012),
  /// copying it verbatim into the store (the source is left in place so that
  /// the caller can delete it after the database row is updated).
  /// Returns the new key.
  /// RQ-SEC-003 / RQ-MED-007
  Future<String> importLegacyFile(
    String absolutePath, {
    required String itemId,
    required MediaType type,
  });

  /// Stores [bytes] (already plaintext) for [itemId] under a new key keeping
  /// the extension of [fileName]. Used by restore (ADR-BCK-001).
  /// RQ-SEC-003 / RQ-MED-007
  Future<String> importBytes(
    Uint8List bytes, {
    required String itemId,
    required String fileName,
    required MediaType type,
  });

  /// Copies the file [storageKey] into the folder of [targetItemId]
  /// (RQ-OBJ-017) and returns the new key.
  Future<String> duplicate(String storageKey, {required String targetItemId});

  /// Returns the decrypted bytes of [storageKey].
  /// RQ-SEC-003 / RQ-MED-007
  Future<Uint8List> read(String storageKey);

  /// Returns the decrypted thumbnail of a photo, or the full file when no
  /// thumbnail exists.
  /// RQ-SEC-003 / RQ-MED-007
  Future<Uint8List> readThumbnail(String storageKey);

  /// Writes a decrypted copy of [storageKey] named [fileName] in the
  /// temporary export directory (RQ-SEC-004) and returns its path.
  Future<String> exportToTemp(String storageKey, {required String fileName});

  /// Deletes the given files (missing files are ignored) -- RQ-MED-006.
  Future<void> delete(Iterable<String> storageKeys);

  /// Deletes every file of [itemId] -- RQ-MED-005.
  Future<void> deleteItemFolder(String itemId);

  /// Empties the temporary export directory -- RQ-SEC-004.
  Future<void> purgeTemp();

  /// Deletes every stored file not listed in [referencedKeys] and returns the
  /// number of files removed (ADR-MED-002 DEC-MED-010).
  /// RQ-SEC-003 / RQ-MED-007
  Future<int> collectGarbage(Set<String> referencedKeys);

  /// Directory where temporary decrypted files are written (RQ-SEC-004).
  Future<String> tempDirectoryPath();
}
