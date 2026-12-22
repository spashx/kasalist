// RQ-OBJ-022 / DEC-OBJ-012
// Deferred deletion of confirmed items: the items are hidden at once and only
// deleted (rows and media, DEC-MED-010) once the undo delay has elapsed; a
// failed deletion is reported on [PendingDeletionNotifier.failures]
// (TASK-NFR-015).
// Generated with Claude Code

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/providers/media_providers.dart';
import '../../domain/usecases/delete_items_use_case.dart';

part 'pending_deletion_notifier.g.dart';

/// Handle of one confirmed deletion batch, passed back to
/// [PendingDeletionNotifier.undo] -- RQ-OBJ-022 / DEC-OBJ-012.
class PendingDeletion {
  const PendingDeletion(this.id, this.itemIds);

  /// Batch number, unique within the application run.
  final int id;
  final List<String> itemIds;
}

/// Ids of the items whose deletion is confirmed but still undoable
/// -- RQ-OBJ-022 / DEC-OBJ-012.
///
/// Kept alive so that a deletion started from a closed detail screen still
/// completes. Disposing the container (application closed) cancels the
/// timers: the items then simply remain stored.
@Riverpod(keepAlive: true)
class PendingDeletionNotifier extends _$PendingDeletionNotifier {
  final Map<int, (PendingDeletion, Timer)> _batches = {};
  final StreamController<int> _failures = StreamController<int>.broadcast();
  int _nextId = 0;

  /// Emits the item count of each batch whose deferred deletion failed; the
  /// items stay stored and are shown again -- RQ-OBJ-022 / DEC-OBJ-012.
  Stream<int> get failures => _failures.stream;

  // RQ-OBJ-022 / DEC-OBJ-012
  @override
  Set<String> build() {
    ref.onDispose(() {
      for (final (_, timer) in _batches.values) {
        timer.cancel();
      }
      _batches.clear();
      unawaited(_failures.close());
    });
    return const {};
  }

  /// Hides [itemIds] and deletes them after [deletionUndoDelay] unless
  /// [undo] is called first -- RQ-OBJ-022 / DEC-OBJ-012.
  PendingDeletion schedule(List<String> itemIds) {
    final deletion = PendingDeletion(_nextId++, List.unmodifiable(itemIds));
    final timer = Timer(deletionUndoDelay, () => _commit(deletion.id));
    _batches[deletion.id] = (deletion, timer);
    state = {...state, ...itemIds};
    return deletion;
  }

  /// Cancels [deletion] and shows its items again; false when it was
  /// already committed or undone -- RQ-OBJ-022 / DEC-OBJ-012.
  bool undo(PendingDeletion deletion) {
    final batch = _batches.remove(deletion.id);
    if (batch == null) return false;
    batch.$2.cancel();
    state = state.difference(deletion.itemIds.toSet());
    return true;
  }

  /// Runs the deletion of batch [id], then forgets its ids; a failure is
  /// reported on [failures] instead of escaping the timer callback
  /// -- RQ-OBJ-022 / RQ-MED-005 / DEC-OBJ-012.
  Future<void> _commit(int id) async {
    final batch = _batches.remove(id);
    if (batch == null) return;
    final ids = batch.$1.itemIds;
    try {
      await ref.read(deleteItemsUseCaseProvider).call(ids);
    } on Object {
      if (!_failures.isClosed) _failures.add(ids.length);
    } finally {
      state = state.difference(ids.toSet());
    }
  }
}
