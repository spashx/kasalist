// RQ-MED-005 / RQ-MED-006 / DEC-MED-007
// In-memory MediaStore for unit and widget tests.
// Generated with Claude Code

import 'dart:typed_data';

import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/services/media_store.dart';

/// Stores bytes in a map and records every call that matters to tests.
class FakeMediaStore implements MediaStore {
  final Map<String, Uint8List> files = {};
  final List<String> deletedKeys = [];
  final List<String> deletedItemFolders = [];
  int _counter = 0;
  bool tempPurged = false;

  String _newKey(String itemId, String ext) => '$itemId/fake-${_counter++}$ext';

  static String _ext(String name) {
    final dot = name.lastIndexOf('.');
    return dot < 0 ? '' : name.substring(dot);
  }

  @override
  Future<String> importFile(
    String sourcePath, {
    required String itemId,
    required MediaType type,
  }) async {
    final key = _newKey(itemId, _ext(sourcePath));
    files[key] = Uint8List.fromList(sourcePath.codeUnits);
    return key;
  }

  @override
  Future<String> importLegacyFile(
    String absolutePath, {
    required String itemId,
    required MediaType type,
  }) => importFile(absolutePath, itemId: itemId, type: type);

  @override
  Future<String> importBytes(
    Uint8List bytes, {
    required String itemId,
    required String fileName,
    required MediaType type,
  }) async {
    final key = _newKey(itemId, _ext(fileName));
    files[key] = bytes;
    return key;
  }

  @override
  Future<String> duplicate(
    String storageKey, {
    required String targetItemId,
  }) async {
    final key = _newKey(targetItemId, _ext(storageKey));
    files[key] = files[storageKey] ?? Uint8List(0);
    return key;
  }

  @override
  Future<Uint8List> read(String storageKey) async {
    final bytes = files[storageKey];
    if (bytes == null) throw StateError('missing $storageKey');
    return bytes;
  }

  @override
  Future<Uint8List> readThumbnail(String storageKey) => read(storageKey);

  @override
  Future<String> exportToTemp(
    String storageKey, {
    required String fileName,
  }) async => '/tmp/fake/$fileName';

  @override
  Future<void> delete(Iterable<String> storageKeys) async {
    for (final key in storageKeys) {
      deletedKeys.add(key);
      files.remove(key);
    }
  }

  @override
  Future<void> deleteItemFolder(String itemId) async {
    deletedItemFolders.add(itemId);
    files.removeWhere((key, _) => key.startsWith('$itemId/'));
  }

  @override
  Future<void> purgeTemp() async => tempPurged = true;

  @override
  Future<int> collectGarbage(Set<String> referencedKeys) async {
    final orphans = files.keys
        .where((k) => !referencedKeys.contains(k))
        .toList();
    for (final key in orphans) {
      files.remove(key);
    }
    return orphans.length;
  }

  @override
  Future<String> tempDirectoryPath() async => '/tmp/fake';
}
