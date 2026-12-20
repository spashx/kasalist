// RQ-MED-006 / DEC-MED-010 / RQ-INV-002 / DEC-INV-003
// Tracks the media files imported and removed while an item form is open,
// so that unused files are deleted on save and on discard.
// Generated with Claude Code

import '../../domain/entities/media_attachment.dart';
import '../../domain/services/media_store.dart';

/// Thrown by an import whose editing session was replaced (next room
/// inventory draft) while it ran; its file is already deleted -- RQ-INV-002 /
/// RQ-MED-006 / DEC-INV-003 / DEC-MED-010.
class MediaImportDiscardedException implements Exception {
  const MediaImportDiscardedException();
}

/// File bookkeeping for one editing session -- RQ-MED-006 / DEC-MED-010.
class MediaEditSession {
  MediaEditSession(this._store);

  final MediaStore _store;
  final Set<String> _original = {};
  final Set<String> _imported = {};
  bool _closed = false;

  /// Keys already persisted for the item when the session started.
  /// RQ-MED-006
  void registerOriginal(Iterable<String> keys) => _original.addAll(keys);

  /// Imports a file and remembers its key as created by this session.
  /// RQ-MED-006
  Future<String> importFile(
    String sourcePath, {
    required String itemId,
    required MediaType type,
  }) async {
    final key = await _store.importFile(sourcePath, itemId: itemId, type: type);
    if (_closed) {
      // Form discarded while the import was running: nobody will own it.
      await _store.delete({key});
      return key;
    }
    _imported.add(key);
    return key;
  }

  /// After a successful save: deletes every original or imported file that
  /// is no longer referenced by the saved item -- RQ-MED-006.
  Future<void> commit(Iterable<String> savedKeys) async {
    final saved = savedKeys.toSet();
    final unused = {..._original, ..._imported}.difference(saved);
    await _store.delete(unused);
    _original
      ..clear()
      ..addAll(saved);
    _imported.clear();
  }

  /// Form left without saving: deletes the files imported by this session
  /// (original files are untouched) -- RQ-MED-006.
  Future<void> discard() async {
    if (_closed) return;
    _closed = true;
    final toDelete = Set<String>.of(_imported);
    _imported.clear();
    await _store.delete(toDelete);
  }
}
