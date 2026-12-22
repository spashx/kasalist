// RQ-OBJ-017 / DEC-NFR-021
// Use case: duplicate an item with copies of its media files.
// Pure Dart -- depends only on domain contracts.
// Generated with Claude Code

import 'package:uuid/uuid.dart';

import '../entities/item.dart';
import '../entities/media_attachment.dart';
import '../repositories/item_repository.dart';
import '../services/media_store.dart';

/// Creates a copy of an item -- RQ-OBJ-017.
///
/// The copy gets a new id and the given name, no serial number (a serial
/// number identifies one physical object), and its own copies of every photo
/// and document in its own media folder.
class DuplicateItemUseCase {
  DuplicateItemUseCase(
    this._items,
    this._media, {
    String Function()? newId,
    DateTime Function()? now,
  }) : _newId = newId ?? (() => const Uuid().v4()),
       _now = now ?? DateTime.now;

  final ItemRepository _items;
  final MediaStore _media;
  final String Function() _newId;
  final DateTime Function() _now;

  /// Saves and returns the copy of [original] named [copyName] -- RQ-OBJ-017.
  Future<Item> call(Item original, {required String copyName}) async {
    final itemId = _newId();
    final timestamp = _now();
    final attachments = <MediaAttachment>[];
    for (final source in original.mediaAttachments) {
      final key = await _media.duplicate(
        source.storageKey,
        targetItemId: itemId,
      );
      attachments.add(
        source.copyWith(
          id: _newId(),
          itemId: itemId,
          storageKey: key,
          createdAt: timestamp,
        ),
      );
    }
    final copy = original.copyWith(
      id: itemId,
      name: copyName,
      serialNumber: null,
      tagIds: List<String>.of(original.tagIds),
      customProperties: Map<String, String>.of(original.customProperties),
      mediaAttachments: attachments,
      createdAt: timestamp,
      updatedAt: timestamp,
    );
    await _items.saveItem(copy);
    return copy;
  }
}
