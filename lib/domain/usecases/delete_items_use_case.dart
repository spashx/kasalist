// RQ-OBJ-010 / RQ-MED-005 / DEC-MED-010
// Use case: delete items and every media file they own.
// Pure Dart -- depends only on domain contracts.
// Generated with Claude Code

import '../repositories/item_repository.dart';
import '../services/media_store.dart';

/// Deletes items, then their media folders -- RQ-OBJ-010 / RQ-MED-005 / DEC-MED-010.
///
/// Rows are deleted first: if file deletion fails afterwards, the leftover
/// files are unreferenced and removed by the startup garbage collection.
class DeleteItemsUseCase {
  const DeleteItemsUseCase(this._items, this._media);

  final ItemRepository _items;
  final MediaStore _media;

  // RQ-OBJ-010 / RQ-MED-005
  Future<void> call(List<String> itemIds) async {
    if (itemIds.isEmpty) return;
    await _items.deleteItems(itemIds);
    for (final id in itemIds) {
      await _media.deleteItemFolder(id);
    }
  }
}
