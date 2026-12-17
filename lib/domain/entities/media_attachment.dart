// RQ-MED-001 / RQ-MED-002 / RQ-MED-003 / RQ-MED-004 / RQ-MED-010 / DEC-DAT-011 / DEC-DAT-014
// Immutable domain entity for a media attachment (photo or document).
// Pure Dart -- no dependency on Flutter or any infrastructure package.
// v2.0: filePath replaced by a relative storageKey (DEC-DAT-011); document type and
// sort order added (RQ-MED-010 / DEC-DAT-014).
// Generated with Claude Code

/// Distinguishes photos from documents -- RQ-MED-001 / RQ-MED-003.
enum MediaType { photo, document }

/// Nature of a proof document -- RQ-MED-010 / DEC-DAT-014.
///
/// Persisted by [name]; never rename a value without a data migration.
enum DocumentType {
  invoice,
  warranty,
  manual,
  certificate,
  other;

  /// Default type for a newly added document (RQ-MED-010).
  static const DocumentType defaultType = DocumentType.other;

  /// Returns the type whose [name] equals [value], or `null` when unknown.
  /// RQ-MED-010
  static DocumentType? fromName(String? value) {
    if (value == null) return null;
    for (final type in values) {
      if (type.name == value) return type;
    }
    return null;
  }
}

/// A photo or document attached to an inventory item.
///
/// Every item must have exactly one attachment where [isMainPhoto] is true
/// (RQ-OBJ-001). Additional photos and all documents have [isMainPhoto] false.
class MediaAttachment {
  const MediaAttachment({
    required this.id,
    required this.itemId,
    required this.type,
    required this.fileName,
    required this.storageKey,
    required this.isMainPhoto,
    required this.createdAt,
    this.documentType,
    this.sortOrder = 0,
  });

  final String id;
  final String itemId;
  final MediaType type;

  /// Original file name, shown to the user and used in exports.
  final String fileName;

  /// Location of the encrypted file, relative to the media root (DEC-DAT-011).
  ///
  /// Always `<itemId>/<file>` with `/` separators. Only the media store
  /// resolves it to a real path (ADR-MED-002 DEC-MED-007).
  final String storageKey;

  /// True only for the mandatory primary photo (RQ-OBJ-001).
  final bool isMainPhoto;

  final DateTime createdAt;

  /// Type of a document (RQ-MED-010); always null for photos.
  final DocumentType? documentType;

  /// Display order inside the item gallery (0 first).
  final int sortOrder;

  static const Object _keep = Object();

  /// Returns a copy of this attachment with the given fields replaced.
  ///
  /// [documentType] may be set to `null` explicitly.
  /// RQ-OBJ-001
  MediaAttachment copyWith({
    String? id,
    String? itemId,
    MediaType? type,
    String? fileName,
    String? storageKey,
    bool? isMainPhoto,
    DateTime? createdAt,
    Object? documentType = _keep,
    int? sortOrder,
  }) {
    return MediaAttachment(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      type: type ?? this.type,
      fileName: fileName ?? this.fileName,
      storageKey: storageKey ?? this.storageKey,
      isMainPhoto: isMainPhoto ?? this.isMainPhoto,
      createdAt: createdAt ?? this.createdAt,
      documentType: identical(documentType, _keep)
          ? this.documentType
          : documentType as DocumentType?,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  /// Identity is based solely on [id].
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaAttachment &&
          runtimeType == other.runtimeType &&
          id == other.id;

  // RQ-OBJ-001
  @override
  int get hashCode => id.hashCode;
}
