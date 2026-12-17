// RQ-OBJ-001 / RQ-OBJ-019
// Test helper: builds Item and MediaAttachment instances with sane defaults.
// Generated with Claude Code

import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/value_objects/money.dart';

final DateTime testDate = DateTime(2024, 1, 15);

/// Builds an [Item]; every v2 field is optional.
/// RQ-OBJ-001 / RQ-OBJ-019
Item makeItem({
  String id = 'item-1',
  String name = 'MacBook Pro',
  String category = 'Electronics',
  DateTime? acquisitionDate,
  DateTime? createdAt,
  List<MediaAttachment> mediaAttachments = const [],
  Money? purchasePrice,
  Money? replacementValue,
  String? room,
}) {
  return Item(
    id: id,
    name: name,
    category: category,
    acquisitionDate: acquisitionDate ?? testDate,
    tagIds: const [],
    customProperties: const {},
    mediaAttachments: mediaAttachments,
    createdAt: createdAt ?? testDate,
    updatedAt: testDate,
    purchasePrice: purchasePrice,
    replacementValue: replacementValue,
    room: room,
  );
}

/// Builds a [MediaAttachment].
/// RQ-OBJ-001 / RQ-OBJ-019
MediaAttachment makeAttachment({
  String id = 'att-1',
  String itemId = 'item-1',
  MediaType type = MediaType.photo,
  String fileName = 'photo.jpg',
  String? storageKey,
  bool isMainPhoto = false,
  DocumentType? documentType,
}) {
  return MediaAttachment(
    id: id,
    itemId: itemId,
    type: type,
    fileName: fileName,
    storageKey: storageKey ?? '$itemId/$id.jpg',
    isMainPhoto: isMainPhoto,
    createdAt: testDate,
    documentType: documentType,
  );
}
