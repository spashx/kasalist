// RQ-DAT-001 / RQ-MED-001 / RQ-MED-003 / RQ-MED-004 / RQ-MED-010 / DEC-DAT-010 / DEC-DAT-011
// Table for media attachments (photos and documents) linked to an item.

import 'package:drift/drift.dart';

import 'items_table.dart';

/// Persisted columns for a media attachment -- RQ-MED-001 / RQ-MED-003.
///
/// @DataClassName('MediaAttachmentRow') prevents collision with the domain
/// entity MediaAttachment.
/// [type] stores the string representation of MediaType ('photo' or 'document').
/// ON DELETE CASCADE removes all attachments when the parent item is deleted.
@DataClassName('MediaAttachmentRow')
class MediaAttachments extends Table {
  // RQ-MED-001 / RQ-MED-003
  TextColumn get id => text()();
  // RQ-MED-001 / RQ-MED-003
  TextColumn get itemId =>
      text().references(Items, #id, onDelete: KeyAction.cascade)();

  /// 'photo' or 'document' -- matches MediaType.name (RQ-MED-001 / RQ-MED-003).
  TextColumn get type => text()();

  // RQ-MED-001 / RQ-MED-003
  TextColumn get fileName => text()();

  /// Storage key relative to the media root since schema v2 (DEC-DAT-011); absolute
  /// path in v1 databases until the legacy migration (DEC-DAT-012) rewrites it.
  /// RQ-MED-001 / RQ-MED-003
  TextColumn get filePath => text()();

  /// True only for the mandatory primary photo (RQ-OBJ-001).
  BoolColumn get isMainPhoto => boolean().withDefault(const Constant(false))();

  /// Milliseconds since epoch (UTC).
  /// RQ-MED-001 / RQ-MED-003
  IntColumn get createdAt => integer()();

  /// DocumentType.name for documents, null for photos (RQ-MED-010 / DEC-DAT-010).
  TextColumn get documentType => text().nullable()();

  /// Display order in the gallery (DEC-DAT-010).
  /// RQ-MED-001 / RQ-MED-003
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  // RQ-MED-001 / RQ-MED-003
  @override
  Set<Column> get primaryKey => {id};
}
