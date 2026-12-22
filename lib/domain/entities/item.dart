// RQ-OBJ-001 / RQ-OBJ-002 / RQ-OBJ-003 / RQ-OBJ-019 / RQ-SCR-006 / DEC-NFR-018 / DEC-DAT-014
// Immutable domain entity representing an asset inventory item.
// Pure Dart -- no dependency on Flutter, Drift, or any infrastructure package.
// v2.0: nine optional insurance-oriented properties (RQ-OBJ-001 amendment),
// clearable nullable fields in copyWith, and the value rule DEC-NFR-018.
// Generated with Claude Code

import '../value_objects/money.dart';
import 'item_condition.dart';
import 'media_attachment.dart';

/// Domain entity for an inventory item.
///
/// Mandatory fields (RQ-OBJ-001): name, category, acquisitionDate, mainPhoto.
/// Tags are referenced by id (RQ-OBJ-002); custom key/value pairs are
/// per-item and NOT shared across items (RQ-OBJ-003).
class Item {
  const Item({
    required this.id,
    required this.name,
    required this.category,
    required this.acquisitionDate,
    this.serialNumber,
    required this.tagIds,
    required this.customProperties,
    required this.mediaAttachments,
    required this.createdAt,
    required this.updatedAt,
    this.brand,
    this.model,
    this.purchasePrice,
    this.replacementValue,
    this.purchasePlace,
    this.room,
    this.condition,
    this.warrantyEndDate,
    this.notes,
  });

  final String id;
  final String name;
  final String category;
  final DateTime acquisitionDate;

  /// Optional serial number (RQ-OBJ-001).
  final String? serialNumber;

  /// Identifiers of associated tags -- RQ-OBJ-002.
  /// Values reference Tag.id in the TagRepository.
  final List<String> tagIds;

  /// Per-item custom key/value properties -- RQ-OBJ-003.
  /// Keys are scoped to this item; they are NOT a shared schema.
  final Map<String, String> customProperties;

  /// Photos and documents attached to this item (RQ-OBJ-001, RQ-MED-001).
  final List<MediaAttachment> mediaAttachments;

  final DateTime createdAt;
  final DateTime updatedAt;

  // -- v2.0 optional properties (RQ-OBJ-001 amendment) -----------------------

  final String? brand;
  final String? model;

  /// Purchase price in the inventory currency (RQ-OBJ-019).
  final Money? purchasePrice;

  /// Estimated replacement value in the inventory currency (RQ-OBJ-019).
  final Money? replacementValue;

  final String? purchasePlace;

  /// Room or location of the item (RQ-OBJ-001 / RQ-SCR-007).
  final String? room;

  final ItemCondition? condition;

  /// End of the manufacturer / seller warranty (RQ-OBJ-020).
  final DateTime? warrantyEndDate;

  /// Free multi-line notes.
  final String? notes;

  /// Value used for totals and reports -- RQ-SCR-006 / DEC-NFR-018:
  /// replacement value, else purchase price, else zero.
  Money get value => replacementValue ?? purchasePrice ?? Money.zero;

  /// The main photo attachment, or `null` when none is set (RQ-OBJ-001).
  MediaAttachment? get mainPhoto {
    for (final attachment in mediaAttachments) {
      if (attachment.isMainPhoto && attachment.type == MediaType.photo) {
        return attachment;
      }
    }
    return null;
  }

  static const Object _keep = Object();

  /// Returns a copy of this item with the given fields replaced.
  ///
  /// Nullable fields (`serialNumber`, `brand`, ..., `notes`) can be cleared by
  /// passing `null` explicitly; omitting them keeps the current value.
  /// RQ-OBJ-003 / RQ-OBJ-002 / RQ-OBJ-001
  Item copyWith({
    String? id,
    String? name,
    String? category,
    DateTime? acquisitionDate,
    Object? serialNumber = _keep,
    List<String>? tagIds,
    Map<String, String>? customProperties,
    List<MediaAttachment>? mediaAttachments,
    DateTime? createdAt,
    DateTime? updatedAt,
    Object? brand = _keep,
    Object? model = _keep,
    Object? purchasePrice = _keep,
    Object? replacementValue = _keep,
    Object? purchasePlace = _keep,
    Object? room = _keep,
    Object? condition = _keep,
    Object? warrantyEndDate = _keep,
    Object? notes = _keep,
  }) {
    T? pick<T>(Object? candidate, T? current) =>
        identical(candidate, _keep) ? current : candidate as T?;

    return Item(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      acquisitionDate: acquisitionDate ?? this.acquisitionDate,
      serialNumber: pick<String>(serialNumber, this.serialNumber),
      tagIds: tagIds ?? this.tagIds,
      customProperties: customProperties ?? this.customProperties,
      mediaAttachments: mediaAttachments ?? this.mediaAttachments,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      brand: pick<String>(brand, this.brand),
      model: pick<String>(model, this.model),
      purchasePrice: pick<Money>(purchasePrice, this.purchasePrice),
      replacementValue: pick<Money>(replacementValue, this.replacementValue),
      purchasePlace: pick<String>(purchasePlace, this.purchasePlace),
      room: pick<String>(room, this.room),
      condition: pick<ItemCondition>(condition, this.condition),
      warrantyEndDate: pick<DateTime>(warrantyEndDate, this.warrantyEndDate),
      notes: pick<String>(notes, this.notes),
    );
  }

  /// Identity is based solely on [id] -- two items with the same id are equal.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Item && runtimeType == other.runtimeType && id == other.id;

  // RQ-OBJ-003 / RQ-OBJ-002 / RQ-OBJ-001
  @override
  int get hashCode => id.hashCode;
}
