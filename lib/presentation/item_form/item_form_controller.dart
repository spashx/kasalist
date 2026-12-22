// RQ-OBJ-005 / RQ-OBJ-006 / RQ-OBJ-008 / RQ-OBJ-009 / RQ-OBJ-012 / RQ-OBJ-013
// RQ-OBJ-014 / RQ-OBJ-015 / RQ-OBJ-018 / RQ-OBJ-019 / RQ-MED-006 / RQ-MED-009
// RQ-MED-010 / DEC-OBJ-003 / DEC-OBJ-005 / DEC-OBJ-006 / DEC-LNG-003 / DEC-MED-010 / DEC-SCR-010 / RQ-OCR-005 / DEC-OCR-007
// RQ-INV-001 / RQ-INV-002 / DEC-INV-003
// RQ-MED-013 / RQ-MED-014 / DEC-MED-016 / RQ-OBJ-022 / DEC-OBJ-012
// Riverpod AsyncNotifier family managing the mutable draft state for the item
// create/edit form: v2 fields, dirty tracking, touched-field validation display,
// media and custom-property editing, and save.
// Generated with Claude Code (v2.0 changes)

import 'dart:async';

import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../../data/providers/media_providers.dart';
import '../../data/providers/repository_providers.dart';
import '../../domain/entities/item.dart';
import '../../domain/entities/item_condition.dart';
import '../../domain/entities/media_attachment.dart';
import '../../domain/repositories/item_repository.dart';
import '../../domain/recognition/field_candidate.dart';
import '../../domain/recognition/recognised_field.dart';
import '../../domain/validation/item_validation.dart';
import '../../domain/value_objects/external_file_batch.dart';
import '../../domain/value_objects/money.dart';
import '../home/pending_deletion_notifier.dart';
import 'media_edit_session.dart';
import 'services/media_picker_service.dart';

part 'item_form_controller.g.dart';

// ---------------------------------------------------------------------------
// Result sealed types
// ---------------------------------------------------------------------------

/// Returned by [ItemFormController.save] -- avoids coupling UI to exceptions.
/// RQ-OBJ-005 / RQ-OBJ-006 / RQ-OBJ-008 / RQ-OBJ-009 / RQ-OBJ-012 / RQ-OBJ-013
/// RQ-OBJ-014 / RQ-OBJ-015 / RQ-OBJ-018 / RQ-OBJ-019 / RQ-MED-006 / RQ-MED-009
/// RQ-MED-010
sealed class ItemSaveResult {}

/// The draft was valid and successfully persisted.
/// RQ-OBJ-005 / RQ-OBJ-006 / RQ-OBJ-008 / RQ-OBJ-009 / RQ-OBJ-012 / RQ-OBJ-013
/// RQ-OBJ-014 / RQ-OBJ-015 / RQ-OBJ-018 / RQ-OBJ-019 / RQ-MED-006 / RQ-MED-009
/// RQ-MED-010
class ItemSaveSuccess extends ItemSaveResult {
  ItemSaveSuccess(this.savedItem);
  final Item savedItem;
}

/// Validation or persistence failed.
/// RQ-OBJ-005 / RQ-OBJ-006 / RQ-OBJ-008 / RQ-OBJ-009 / RQ-OBJ-012 / RQ-OBJ-013
/// RQ-OBJ-014 / RQ-OBJ-015 / RQ-OBJ-018 / RQ-OBJ-019 / RQ-MED-006 / RQ-MED-009
/// RQ-MED-010
class ItemSaveFailure extends ItemSaveResult {
  ItemSaveFailure(this.errors);

  /// Field-level validation errors (may be empty when failure is from the repo).
  final Map<String, ItemValidationError> errors;
}

/// Edit mode: the item was deleted (or its deletion is pending) while the
/// form was open; nothing was saved -- RQ-OBJ-022 / RQ-OBJ-009 / DEC-OBJ-012.
class ItemSaveItemDeleted extends ItemSaveResult {}

/// Imports a picked file into the media store and returns the attachment
/// to add to the draft -- RQ-MED-001 / RQ-MED-003 / DEC-MED-007.
typedef MediaImporter =
    Future<MediaAttachment> Function(
      PickedFile picked,
      MediaType type, {
      required bool isMainPhoto,
    });

/// Field identifiers of the v2 amount fields, used as validation keys
/// (RQ-OBJ-019). Mandatory field keys live in [ItemMandatoryFields].
abstract final class ItemFormFields {
  ItemFormFields._();

  static const String purchasePrice = 'purchasePrice';
  static const String replacementValue = 'replacementValue';
}

const _uuid = Uuid();

/// Mutable draft state held by [ItemFormController] -- RQ-OBJ-005 / DEC-OBJ-003 / DEC-OBJ-006.
///
/// Created fresh for each form navigation. In create mode, [createdAt] is null
/// and [toItem] stamps a fresh UTC timestamp. In edit mode (DEC-OBJ-006),
/// [ItemFormState.fromItem] preserves the original [createdAt].
///
/// Amounts are kept as the raw text typed by the user ([purchasePriceText],
/// [replacementValueText]) so that invalid input is reported, not lost
/// (RQ-OBJ-019).
class ItemFormState {
  ItemFormState({
    String? id,
    this.name = '',
    this.category = '',
    DateTime? acquisitionDate,
    this.serialNumber,
    List<String>? tagIds,
    Map<String, String>? customProperties,
    List<MediaAttachment>? mediaAttachments,
    this.createdAt,
    this.brand,
    this.model,
    this.purchasePriceText = '',
    this.replacementValueText = '',
    this.purchasePlace,
    this.room,
    this.condition,
    this.warrantyEndDate,
    this.notes,
    this.touchedFields = const {},
    this.submitAttempted = false,
    this.hasPendingProperty = false,
  }) : id = id ?? _uuid.v4(),
       acquisitionDate = acquisitionDate ?? DateTime.now(),
       tagIds = tagIds ?? const [],
       customProperties = customProperties ?? const {},
       mediaAttachments = mediaAttachments ?? const [];

  /// Constructs a form state pre-populated from an existing [Item] -- DEC-OBJ-006.
  factory ItemFormState.fromItem(Item item) {
    return ItemFormState(
      id: item.id,
      name: item.name,
      category: item.category,
      acquisitionDate: item.acquisitionDate,
      serialNumber: item.serialNumber,
      tagIds: List<String>.from(item.tagIds),
      customProperties: Map<String, String>.from(item.customProperties),
      mediaAttachments: List<MediaAttachment>.from(item.mediaAttachments),
      createdAt: item.createdAt,
      brand: item.brand,
      model: item.model,
      purchasePriceText: item.purchasePrice?.toDecimalString() ?? '',
      replacementValueText: item.replacementValue?.toDecimalString() ?? '',
      purchasePlace: item.purchasePlace,
      room: item.room,
      condition: item.condition,
      warrantyEndDate: item.warrantyEndDate,
      notes: item.notes,
    );
  }

  final String id;
  final String name;
  final String category;
  final DateTime acquisitionDate;
  final String? serialNumber;
  final List<String> tagIds;
  final Map<String, String> customProperties;
  final List<MediaAttachment> mediaAttachments;

  /// Original creation timestamp -- null in create mode, preserved in edit mode (DEC-OBJ-006).
  final DateTime? createdAt;

  // -- v2.0 fields (RQ-OBJ-001 amendment) ------------------------------------

  final String? brand;
  final String? model;

  /// Raw text of the purchase price field (RQ-OBJ-019).
  final String purchasePriceText;

  /// Raw text of the replacement value field (RQ-OBJ-019).
  final String replacementValueText;
  final String? purchasePlace;
  final String? room;
  final ItemCondition? condition;
  final DateTime? warrantyEndDate;
  final String? notes;

  // -- Presentation bookkeeping (not part of the item) -----------------------

  /// Fields the user has interacted with -- RQ-OBJ-012.
  final Set<String> touchedFields;

  /// True once the user pressed Save -- RQ-OBJ-012.
  final bool submitAttempted;

  /// True while a custom-property row has been typed but not committed
  /// (RQ-OBJ-015); counts as unsaved input for [ItemFormController.isDirty].
  final bool hasPendingProperty;

  /// Parsed purchase price, or null when empty or invalid (RQ-OBJ-019).
  Money? get purchasePrice => Money.tryParse(purchasePriceText);

  /// Parsed replacement value, or null when empty or invalid (RQ-OBJ-019).
  Money? get replacementValue => Money.tryParse(replacementValueText);

  // RQ-OBJ-019 / RQ-OBJ-005
  ItemFormState copyWith({
    String? name,
    String? category,
    DateTime? acquisitionDate,
    Object? serialNumber = _sentinel,
    List<String>? tagIds,
    Map<String, String>? customProperties,
    List<MediaAttachment>? mediaAttachments,
    Object? brand = _sentinel,
    Object? model = _sentinel,
    String? purchasePriceText,
    String? replacementValueText,
    Object? purchasePlace = _sentinel,
    Object? room = _sentinel,
    Object? condition = _sentinel,
    Object? warrantyEndDate = _sentinel,
    Object? notes = _sentinel,
    Set<String>? touchedFields,
    bool? submitAttempted,
    bool? hasPendingProperty,
  }) {
    T? pick<T>(Object? candidate, T? current) =>
        identical(candidate, _sentinel) ? current : candidate as T?;

    return ItemFormState(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      acquisitionDate: acquisitionDate ?? this.acquisitionDate,
      serialNumber: pick<String>(serialNumber, this.serialNumber),
      tagIds: tagIds ?? this.tagIds,
      customProperties: customProperties ?? this.customProperties,
      mediaAttachments: mediaAttachments ?? this.mediaAttachments,
      createdAt: createdAt,
      brand: pick<String>(brand, this.brand),
      model: pick<String>(model, this.model),
      purchasePriceText: purchasePriceText ?? this.purchasePriceText,
      replacementValueText: replacementValueText ?? this.replacementValueText,
      purchasePlace: pick<String>(purchasePlace, this.purchasePlace),
      room: pick<String>(room, this.room),
      condition: pick<ItemCondition>(condition, this.condition),
      warrantyEndDate: pick<DateTime>(warrantyEndDate, this.warrantyEndDate),
      notes: pick<String>(notes, this.notes),
      touchedFields: touchedFields ?? this.touchedFields,
      submitAttempted: submitAttempted ?? this.submitAttempted,
      hasPendingProperty: hasPendingProperty ?? this.hasPendingProperty,
    );
  }

  /// True when [other] holds the same editable draft (ignores touched /
  /// submit bookkeeping) -- RQ-OBJ-013.
  bool sameDraftAs(ItemFormState other) {
    return name == other.name &&
        category == other.category &&
        acquisitionDate == other.acquisitionDate &&
        serialNumber == other.serialNumber &&
        brand == other.brand &&
        model == other.model &&
        purchasePriceText == other.purchasePriceText &&
        replacementValueText == other.replacementValueText &&
        purchasePlace == other.purchasePlace &&
        room == other.room &&
        condition == other.condition &&
        warrantyEndDate == other.warrantyEndDate &&
        notes == other.notes &&
        _sameList(tagIds, other.tagIds) &&
        _sameMap(customProperties, other.customProperties) &&
        _sameList(_mediaSignature(this), _mediaSignature(other));
  }

  // RQ-OBJ-019 / RQ-OBJ-005
  static List<String> _mediaSignature(ItemFormState s) => [
    for (final a in s.mediaAttachments)
      '${a.id}|${a.isMainPhoto}|${a.documentType?.name}|${a.sortOrder}',
  ];

  // RQ-OBJ-019 / RQ-OBJ-005
  static bool _sameList(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  // RQ-OBJ-019 / RQ-OBJ-005
  static bool _sameMap(Map<String, String> a, Map<String, String> b) {
    if (a.length != b.length) return false;
    final aKeys = a.keys.toList();
    final bKeys = b.keys.toList();
    return _sameList(aKeys, bKeys) && aKeys.every((k) => a[k] == b[k]);
  }

  /// Returns the current form state as a domain [Item].
  ///
  /// In edit mode [createdAt] is preserved (DEC-OBJ-006); in create mode a fresh
  /// UTC timestamp is used for both createdAt and updatedAt.
  /// RQ-OBJ-019 / RQ-OBJ-005
  Item toItem() {
    final now = DateTime.now().toUtc();
    return Item(
      id: id,
      name: name,
      category: category,
      acquisitionDate: acquisitionDate.toUtc(),
      serialNumber: serialNumber,
      tagIds: tagIds,
      customProperties: customProperties,
      mediaAttachments: mediaAttachments,
      createdAt: createdAt ?? now,
      updatedAt: now,
      brand: brand,
      model: model,
      purchasePrice: purchasePrice,
      replacementValue: replacementValue,
      purchasePlace: purchasePlace,
      room: room,
      condition: condition,
      warrantyEndDate: warrantyEndDate?.toUtc(),
      notes: notes,
    );
  }
}

/// Sentinel value used by ItemFormState.copyWith to distinguish
/// "not provided" from "explicitly set to null" for nullable serialNumber.
const _sentinel = Object();

// ---------------------------------------------------------------------------
// Controller
// ---------------------------------------------------------------------------

/// Manages the mutable draft [ItemFormState] during item create/edit -- DEC-OBJ-003 / DEC-OBJ-005.
///
/// Parameterised by [itemId]:
/// - `null` (create mode): build returns a blank [ItemFormState], whose room is
///   [initialRoom] in room inventory mode (RQ-INV-001 / DEC-INV-003).
/// - non-null (edit mode -- RQ-OBJ-009): build loads the item from the
///   repository and returns [ItemFormState.fromItem].
///
/// Auto-disposed: each form navigation gets a fresh draft; no stale data leaks.
@riverpod
class ItemFormController extends _$ItemFormController {
  /// Tracks files imported / removed during this editing session (DEC-MED-010).
  MediaEditSession? _session;

  /// Snapshot of the draft when the form opened -- RQ-OBJ-013.
  ItemFormState? _initial;

  List<String> _categories = const [];
  List<String> _rooms = const [];

  /// Distinct, sorted categories already used by items -- RQ-OBJ-018.
  List<String> get existingCategories => _categories;

  /// Distinct, sorted rooms already used by items -- RQ-OBJ-018.
  List<String> get existingRooms => _rooms;

  // RQ-OBJ-009 / RQ-INV-001 / DEC-INV-003
  @override
  Future<ItemFormState> build({String? itemId, String? initialRoom}) async {
    final session = MediaEditSession(ref.read(mediaStoreProvider));
    _session = session;
    // RQ-MED-006: leaving the form without saving discards imported files;
    // DEC-INV-003: of the current session, replaced by startNextDraft.
    ref.onDispose(() => _session?.discard());

    final ItemRepository repo = ref.read(itemRepositoryProvider);
    await _loadSuggestions(repo);

    if (itemId == null) return _freshDraft();

    final item = await repo.getItemById(itemId);
    if (item == null) {
      throw StateError('Item not found: $itemId');
    }
    session.registerOriginal(item.mediaAttachments.map((a) => a.storageKey));
    final loaded = ItemFormState.fromItem(item);
    _initial = loaded;
    return loaded;
  }

  /// Blank draft pre-filled with [initialRoom], also taken as the
  /// unsaved-changes snapshot (RQ-OBJ-013) -- RQ-OBJ-005 / RQ-INV-001 / DEC-INV-003.
  ItemFormState _freshDraft() {
    final fresh = ItemFormState(room: initialRoom);
    _initial = fresh;
    return fresh;
  }

  /// After a successful save in room inventory mode: replaces the draft by a
  /// fresh one (new id, same room) with a new media session -- RQ-INV-002 /
  /// DEC-INV-003.
  ///
  /// The previous session is closed: an import still running for the saved
  /// item has its file deleted and throws [MediaImportDiscardedException]
  /// (RQ-MED-006 / DEC-MED-010, TASK-NFR-015).
  void startNextDraft() {
    final previous = _session;
    _session = MediaEditSession(ref.read(mediaStoreProvider));
    unawaited(previous?.discard());
    state = AsyncData(_freshDraft());
  }

  // RQ-OBJ-009
  Future<void> _loadSuggestions(ItemRepository repo) async {
    try {
      final items = await repo.watchItems().first;
      _categories = distinctSorted(items.map((i) => i.category));
      _rooms = distinctSorted(items.map((i) => i.room ?? ''));
    } catch (_) {
      // Suggestions are a convenience; the form works without them.
    }
  }

  /// Distinct (case-insensitive), trimmed, sorted non-empty values; shared
  /// with the batch assignment dialogs -- RQ-OBJ-009 / RQ-OBJ-018 / RQ-SEL-006 / DEC-SEL-006.
  static List<String> distinctSorted(Iterable<String> values) {
    final byLower = <String, String>{};
    for (final v in values) {
      final t = v.trim();
      if (t.isNotEmpty) byLower.putIfAbsent(t.toLowerCase(), () => t);
    }
    return byLower.values.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  /// Imports [picked] into the encrypted media store and returns the new
  /// attachment (not yet added to the draft) -- RQ-MED-001 / RQ-MED-007.
  ///
  /// Throws [MediaImportDiscardedException] when the next inventory draft
  /// started meanwhile: the file was deleted by the closed session
  /// (RQ-INV-002 / DEC-INV-003, TASK-NFR-015).
  Future<MediaAttachment> importPickedMedia(
    PickedFile picked,
    MediaType type, {
    required bool isMainPhoto,
  }) async {
    final itemId = state.requireValue.id;
    final session = _session!;
    final key = await session.importFile(
      picked.filePath,
      itemId: itemId,
      type: type,
    );
    if (!identical(session, _session)) {
      throw const MediaImportDiscardedException();
    }
    return MediaAttachment(
      id: _uuid.v4(),
      itemId: itemId,
      type: type,
      fileName: picked.fileName,
      storageKey: key,
      isMainPhoto: isMainPhoto,
      createdAt: DateTime.now().toUtc(),
      documentType: type == MediaType.document
          ? DocumentType.defaultType
          : null,
    );
  }

  /// Imports the files of [batch] through [importPickedMedia]: photos first,
  /// the first one becoming the main photo when the draft has none, then
  /// documents. A failed file does not stop the others; the first failure is
  /// rethrown at the end -- RQ-MED-013 / RQ-MED-014 / RQ-MED-007 / DEC-MED-016.
  /// The start of the next inventory draft stops the batch at once with
  /// [MediaImportDiscardedException] (RQ-INV-002 / DEC-INV-003, TASK-NFR-015).
  Future<void> attachExternalFiles(ExternalFileBatch batch) async {
    Object? firstError;
    StackTrace? firstStack;
    Future<void> attach(String path, MediaType type) async {
      try {
        final hasMain = state.requireValue.mediaAttachments.any(
          (a) => a.isMainPhoto && a.type == MediaType.photo,
        );
        final asMain = type == MediaType.photo && !hasMain;
        final attachment = await importPickedMedia(
          PickedFile(fileName: p.basename(path), filePath: path),
          type,
          isMainPhoto: asMain,
        );
        asMain ? replaceMainPhoto(attachment) : addMediaAttachment(attachment);
      } on MediaImportDiscardedException {
        rethrow;
      } on Object catch (error, stack) {
        firstError ??= error;
        firstStack ??= stack;
      }
    }

    for (final path in batch.photoPaths) {
      await attach(path, MediaType.photo);
    }
    for (final path in batch.documentPaths) {
      await attach(path, MediaType.document);
    }
    final error = firstError;
    if (error != null) Error.throwWithStackTrace(error, firstStack!);
  }

  // RQ-OBJ-009
  void _update(ItemFormState Function(ItemFormState current) change) {
    state = AsyncData(change(state.requireValue));
  }

  // -------------------------------------------------------------------------
  // Mutations -- RQ-OBJ-005
  // -------------------------------------------------------------------------

  void setName(String value) => _update((s) => s.copyWith(name: value));

  // RQ-OBJ-009
  void setCategory(String value) => _update((s) => s.copyWith(category: value));

  // RQ-OBJ-009
  void setAcquisitionDate(DateTime value) =>
      _update((s) => s.copyWith(acquisitionDate: value));

  // RQ-OBJ-009
  void setSerialNumber(String? value) =>
      _update((s) => s.copyWith(serialNumber: value));

  // RQ-OBJ-009
  void setBrand(String? value) => _update((s) => s.copyWith(brand: value));

  // RQ-OBJ-009
  void setModel(String? value) => _update((s) => s.copyWith(model: value));

  /// Sets the raw purchase price text -- RQ-OBJ-019.
  void setPurchasePrice(String text) =>
      _update((s) => s.copyWith(purchasePriceText: text));

  /// Sets the raw replacement value text -- RQ-OBJ-019.
  void setReplacementValue(String text) =>
      _update((s) => s.copyWith(replacementValueText: text));

  // RQ-OBJ-009
  void setPurchasePlace(String? value) =>
      _update((s) => s.copyWith(purchasePlace: value));

  // RQ-OBJ-009
  void setRoom(String? value) => _update((s) => s.copyWith(room: value));

  // RQ-OBJ-009
  void setCondition(ItemCondition? value) =>
      _update((s) => s.copyWith(condition: value));

  /// Sets or clears (null) the warranty end date -- RQ-OBJ-020.
  void setWarrantyEndDate(DateTime? value) =>
      _update((s) => s.copyWith(warrantyEndDate: value));

  // RQ-OBJ-009
  void setNotes(String? value) => _update((s) => s.copyWith(notes: value));

  /// Copies confirmed recognition values into the draft, without saving --
  /// RQ-OCR-005 / DEC-OCR-007. Fields without a candidate are unchanged; a
  /// date candidate without a date is ignored.
  void applyRecognisedValues(List<FieldCandidate> candidates) {
    _update((current) {
      var s = current;
      for (final c in candidates) {
        s = switch (c.field) {
          RecognisedField.name => s.copyWith(name: c.value),
          RecognisedField.category => s.copyWith(category: c.value),
          RecognisedField.brand => s.copyWith(brand: c.value),
          RecognisedField.model => s.copyWith(model: c.value),
          RecognisedField.serialNumber => s.copyWith(serialNumber: c.value),
          RecognisedField.purchasePlace => s.copyWith(purchasePlace: c.value),
          RecognisedField.purchasePrice => s.copyWith(
            purchasePriceText: c.value,
          ),
          RecognisedField.purchaseDate =>
            c.date == null ? s : s.copyWith(acquisitionDate: c.date),
          RecognisedField.warrantyEndDate =>
            c.date == null ? s : s.copyWith(warrantyEndDate: c.date),
        };
      }
      return s;
    });
  }

  // -------------------------------------------------------------------------
  // Tag mutations -- RQ-OBJ-008
  // -------------------------------------------------------------------------

  void addTag(String tagId) {
    final current = state.requireValue;
    if (current.tagIds.contains(tagId)) return;
    state = AsyncData(current.copyWith(tagIds: [...current.tagIds, tagId]));
  }

  // RQ-OBJ-009
  void removeTag(String tagId) {
    final current = state.requireValue;
    state = AsyncData(
      current.copyWith(
        tagIds: current.tagIds.where((id) => id != tagId).toList(),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Custom properties -- RQ-OBJ-003 / RQ-OBJ-014 / RQ-OBJ-015
  // -------------------------------------------------------------------------

  void setCustomProperty(String key, String value) {
    final current = state.requireValue;
    final updated = Map<String, String>.from(current.customProperties)
      ..[key] = value;
    state = AsyncData(current.copyWith(customProperties: updated));
  }

  // RQ-OBJ-009
  void removeCustomProperty(String key) {
    final current = state.requireValue;
    final updated = Map<String, String>.from(current.customProperties)
      ..remove(key);
    state = AsyncData(current.copyWith(customProperties: updated));
  }

  /// Validates a property key against the other keys of the draft --
  /// RQ-OBJ-014. [ignoreKey] is the key being renamed, if any.
  ItemValidationError? validatePropertyKey(String key, {String? ignoreKey}) {
    final others = state.requireValue.customProperties.keys.where(
      (k) => k != ignoreKey,
    );
    return ItemValidator.validatePropertyKey(key, others);
  }

  /// Renames [oldKey] to [newKey] keeping its value and position -- RQ-OBJ-014.
  ///
  /// Returns the validation error (and changes nothing) when [newKey] is
  /// empty or duplicates another key.
  ItemValidationError? renameCustomProperty(String oldKey, String newKey) {
    final trimmed = newKey.trim();
    final error = validatePropertyKey(trimmed, ignoreKey: oldKey);
    if (error != null) return error;
    final current = state.requireValue;
    if (!current.customProperties.containsKey(oldKey)) return null;
    final renamed = <String, String>{
      for (final e in current.customProperties.entries)
        (e.key == oldKey ? trimmed : e.key): e.value,
    };
    state = AsyncData(current.copyWith(customProperties: renamed));
    return null;
  }

  /// Adds a pending property row if [key] is valid -- RQ-OBJ-015.
  ///
  /// Returns the validation error, or null when committed.
  ItemValidationError? commitPendingProperty(String key, String value) {
    final error = validatePropertyKey(key);
    if (error != null) return error;
    setCustomProperty(key.trim(), value);
    return null;
  }

  /// Tells the draft whether a custom-property row is typed but uncommitted.
  /// RQ-OBJ-009
  void setHasPendingProperty(bool value) {
    final current = state.requireValue;
    if (current.hasPendingProperty == value) return;
    state = AsyncData(current.copyWith(hasPendingProperty: value));
  }

  // -------------------------------------------------------------------------
  // Media -- RQ-OBJ-001 / RQ-MED-001 / RQ-MED-009 / RQ-MED-010
  // -------------------------------------------------------------------------

  void addMediaAttachment(MediaAttachment attachment) {
    final current = state.requireValue;
    state = AsyncData(
      current.copyWith(
        mediaAttachments: [...current.mediaAttachments, attachment],
      ),
    );
  }

  // RQ-OBJ-009
  void removeMediaAttachment(String attachmentId) {
    final current = state.requireValue;
    state = AsyncData(
      current.copyWith(
        mediaAttachments: current.mediaAttachments
            .where((a) => a.id != attachmentId)
            .toList(),
      ),
    );
  }

  /// Replaces the current main photo by [photo] (flagged as main); the old
  /// file is deleted on save -- RQ-MED-001.
  void replaceMainPhoto(MediaAttachment photo) {
    final current = state.requireValue;
    state = AsyncData(
      current.copyWith(
        mediaAttachments: [
          ...current.mediaAttachments.where(
            (a) => !(a.isMainPhoto && a.type == MediaType.photo),
          ),
          photo.copyWith(isMainPhoto: true),
        ],
      ),
    );
  }

  /// Makes [attachmentId] the main photo; the previous main photo becomes an
  /// additional photo -- RQ-MED-009.
  void setMainPhoto(String attachmentId) {
    final current = state.requireValue;
    final target = current.mediaAttachments
        .where((a) => a.id == attachmentId && a.type == MediaType.photo)
        .firstOrNull;
    if (target == null) return;
    state = AsyncData(
      current.copyWith(
        mediaAttachments: [
          for (final a in current.mediaAttachments)
            if (a.type == MediaType.photo)
              a.copyWith(isMainPhoto: a.id == attachmentId)
            else
              a,
        ],
      ),
    );
  }

  /// Sets the document type of a document attachment -- RQ-MED-010.
  void setDocumentType(String attachmentId, DocumentType type) {
    final current = state.requireValue;
    state = AsyncData(
      current.copyWith(
        mediaAttachments: [
          for (final a in current.mediaAttachments)
            if (a.id == attachmentId && a.type == MediaType.document)
              a.copyWith(documentType: type)
            else
              a,
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Dirty tracking, touched fields -- RQ-OBJ-012 / RQ-OBJ-013
  // -------------------------------------------------------------------------

  /// True when the draft differs from the state when the form opened, or a
  /// property row is pending -- RQ-OBJ-013.
  bool get isDirty {
    if (!state.hasValue) return false;
    final current = state.requireValue;
    final initial = _initial;
    if (initial == null) return false;
    return current.hasPendingProperty || !current.sameDraftAs(initial);
  }

  /// Marks [field] as interacted with so its error becomes visible -- RQ-OBJ-012.
  void markTouched(String field) {
    final current = state.requireValue;
    if (current.touchedFields.contains(field)) return;
    state = AsyncData(
      current.copyWith(touchedFields: {...current.touchedFields, field}),
    );
  }

  /// Makes every error visible without saving -- RQ-OBJ-012.
  void markSubmitAttempted() =>
      _update((s) => s.copyWith(submitAttempted: true));

  // -------------------------------------------------------------------------
  // Validation -- RQ-OBJ-006 / RQ-OBJ-019
  // -------------------------------------------------------------------------

  /// Live validation errors for the current draft -- RQ-OBJ-006 / RQ-OBJ-019.
  ///
  /// Returns an empty map when the state is not yet loaded or the draft is valid.
  Map<String, ItemValidationError> get errors {
    if (!state.hasValue) return const {};
    final current = state.requireValue;
    final result = ItemValidator.validate(current.toItem());
    if (_isInvalidAmount(current.purchasePriceText)) {
      result[ItemFormFields.purchasePrice] = ItemValidationError.invalidAmount;
    }
    if (_isInvalidAmount(current.replacementValueText)) {
      result[ItemFormFields.replacementValue] =
          ItemValidationError.invalidAmount;
    }
    return result;
  }

  // RQ-OBJ-009
  static bool _isInvalidAmount(String text) =>
      text.trim().isNotEmpty && Money.tryParse(text) == null;

  /// Errors the user should currently see: those of touched fields, or all
  /// of them after a save attempt -- RQ-OBJ-012.
  Map<String, ItemValidationError> get visibleErrors {
    if (!state.hasValue) return const {};
    final current = state.requireValue;
    final all = errors;
    if (current.submitAttempted) return all;
    return {
      for (final e in all.entries)
        if (current.touchedFields.contains(e.key)) e.key: e.value,
    };
  }

  /// True when [errors] is empty and the state is loaded -- RQ-OBJ-006.
  bool get isValid => state.hasValue && errors.isEmpty;

  // -------------------------------------------------------------------------
  // Persistence -- RQ-OBJ-005
  // -------------------------------------------------------------------------

  /// Validates and persists the draft. Returns [ItemSaveSuccess] or [ItemSaveFailure],
  /// or [ItemSaveItemDeleted] for the edit of a deleted item (RQ-OBJ-022 / DEC-OBJ-012).
  ///
  /// Marks the draft as submitted so every error becomes visible (RQ-OBJ-012).
  /// Does NOT navigate -- the form screen is responsible for navigation after
  /// receiving [ItemSaveSuccess].
  Future<ItemSaveResult> save() async {
    markSubmitAttempted();
    final validationErrors = errors;
    if (validationErrors.isNotEmpty) {
      return ItemSaveFailure(validationErrors);
    }

    final item = state.requireValue.toItem();
    final ItemRepository repo = ref.read(itemRepositoryProvider);
    try {
      // RQ-OBJ-022 / DEC-OBJ-012: an edit must not re-create a deleted item.
      if (itemId != null && await _isDeleted(repo, item.id)) {
        return ItemSaveItemDeleted();
      }
      await repo.saveItem(item);
      // RQ-MED-006: delete files removed or replaced during the session.
      await _session?.commit(item.mediaAttachments.map((a) => a.storageKey));
      return ItemSaveSuccess(item);
    } catch (_) {
      return ItemSaveFailure(const {});
    }
  }

  /// Whether the edited item [id] is gone or pending deletion; checked after
  /// the read so that a deletion still running counts -- RQ-OBJ-022 / DEC-OBJ-012.
  Future<bool> _isDeleted(ItemRepository repo, String id) async {
    final stored = await repo.getItemById(id);
    return stored == null ||
        ref.read(pendingDeletionNotifierProvider).contains(id);
  }
}
