// RQ-SEL-006 / DEC-SEL-005
// Use case: assign a room, a category or a tag to several items at once.
// Pure Dart -- depends only on domain contracts.
// Generated with Claude Code

import '../entities/item.dart';
import '../repositories/item_repository.dart';

/// One attribute value applied to every selected item -- RQ-SEL-006 / DEC-SEL-005.
sealed class ItemAttributeAssignment {
  const ItemAttributeAssignment();

  /// Returns [item] with the assigned attribute; other properties unchanged.
  /// RQ-SEL-006 / DEC-SEL-005
  Item applyTo(Item item);
}

/// Replaces the room of each item -- RQ-SEL-006 / DEC-SEL-005.
final class RoomAssignment extends ItemAttributeAssignment {
  const RoomAssignment(this.room);

  final String room;

  // RQ-SEL-006 / DEC-SEL-005
  @override
  Item applyTo(Item item) => item.copyWith(room: room);
}

/// Replaces the category of each item -- RQ-SEL-006 / DEC-SEL-005.
final class CategoryAssignment extends ItemAttributeAssignment {
  const CategoryAssignment(this.category);

  final String category;

  // RQ-SEL-006 / DEC-SEL-005
  @override
  Item applyTo(Item item) => item.copyWith(category: category);
}

/// Adds a tag to the existing tags of each item, once -- RQ-SEL-006 / DEC-SEL-005.
final class TagAssignment extends ItemAttributeAssignment {
  const TagAssignment(this.tagId);

  final String tagId;

  // RQ-SEL-006 / DEC-SEL-005
  @override
  Item applyTo(Item item) => item.tagIds.contains(tagId)
      ? item
      : item.copyWith(tagIds: [...item.tagIds, tagId]);
}

/// Applies an [ItemAttributeAssignment] to items, saving each one with the
/// regular [ItemRepository.saveItem] path -- RQ-SEL-006 / DEC-SEL-005.
///
/// `updatedAt` is refreshed as for a form save (DEC-OBJ-006); unknown ids
/// (item deleted meanwhile) are skipped.
class AssignItemsAttributeUseCase {
  AssignItemsAttributeUseCase(this._items, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final ItemRepository _items;
  final DateTime Function() _now;

  /// Returns the number of updated items -- RQ-SEL-006 / DEC-SEL-005.
  Future<int> call(
    List<String> itemIds,
    ItemAttributeAssignment assignment,
  ) async {
    var updated = 0;
    for (final id in itemIds) {
      final item = await _items.getItemById(id);
      if (item == null) continue;
      await _items.saveItem(
        assignment.applyTo(item).copyWith(updatedAt: _now().toUtc()),
      );
      updated++;
    }
    return updated;
  }
}
