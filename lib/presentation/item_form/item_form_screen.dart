// RQ-OBJ-005 / RQ-OBJ-006 / RQ-OBJ-007 / RQ-OBJ-009 / RQ-OBJ-012 / RQ-OBJ-013
// RQ-OBJ-015 / RQ-MED-001 / RQ-MED-002 / RQ-MED-008 / DEC-OBJ-007 / DEC-SCR-010
// RQ-OCR-001 / RQ-OCR-002 / RQ-OCR-003 / RQ-OCR-005 / RQ-OCR-007 / DEC-OCR-007 / RQ-OBJ-021 / DEC-OBJ-009
// RQ-NFR-007 / DEC-DET-008
// RQ-INV-001 / RQ-INV-002 / RQ-INV-003 / DEC-INV-001 / DEC-INV-002 / DEC-INV-003 / DEC-INV-004 / RQ-DSN-001
// RQ-MED-013 / RQ-MED-014 / DEC-MED-016 / DEC-MED-017
// RQ-DET-008 / RQ-OBJ-024 / DEC-DET-010
// Item create / edit form screen (v2): sectioned Material 3 cards, always
// enabled Save, error display after touch or submit, discard confirmation,
// and capture-first photo prompt in create mode.
// Generated with Claude Code (v2.0 changes)

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_shortcuts.dart';
import '../../core/formatting/app_formatters.dart';
import '../../core/theme/design_tokens.dart';
import '../../data/providers/external_file_providers.dart';
import '../../data/providers/recognition_providers.dart';
import '../../data/providers/repository_providers.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/item.dart';
import '../../domain/entities/media_attachment.dart';
import '../../domain/inventory/room_inventory.dart';
import '../../domain/value_objects/external_file_batch.dart';
import '../common/l10n_extension.dart';
import 'item_form_controller.dart';
import 'recognition/item_recognition_flow.dart';
import 'services/media_picker_service.dart';
import 'widgets/custom_properties_section.dart';
import 'widgets/documents_section.dart';
import 'widgets/file_drop_zone.dart';
import 'widgets/identification_section.dart';
import 'widgets/import_guard.dart';
import 'widgets/location_section.dart';
import 'widgets/notes_section.dart';
import 'item_form_section.dart';
import 'widgets/photo_source_sheet.dart';
import 'widgets/photos_section.dart';
import 'widgets/purchase_section.dart';
import 'widgets/room_inventory_summary_dialog.dart';

/// Item creation / edit form screen -- RQ-OBJ-005 / RQ-OBJ-009 / DEC-SCR-010.
///
/// When [itemId] is null the screen operates in create mode (RQ-OBJ-005),
/// otherwise in edit mode (RQ-OBJ-009). In create mode, a non-null
/// [inventoryRoom] runs a room inventory (RQ-INV-001 / DEC-INV-002).
/// Non-null [externalFiles] are attached when the form opens (RQ-MED-013 /
/// DEC-MED-016).
class ItemFormScreen extends ConsumerStatefulWidget {
  const ItemFormScreen({
    super.key,
    this.itemId,
    this.inventoryRoom,
    this.externalFiles,
    this.initialSection,
  });

  /// The id of the item to edit, or null for create mode.
  final String? itemId;

  /// Room of the room inventory, or null outside an inventory
  /// (RQ-INV-001 / DEC-INV-002).
  final String? inventoryRoom;

  /// Files shared from another application, attached when the form opens,
  /// or null -- RQ-MED-013 / DEC-MED-016.
  final ExternalFileBatch? externalFiles;

  /// Section brought into view once the form is shown, or null for the top
  /// -- RQ-DET-008 / RQ-OBJ-024 / DEC-DET-010.
  final ItemFormSection? initialSection;

  // RQ-OBJ-009 / RQ-OBJ-005
  @override
  ConsumerState<ItemFormScreen> createState() => _ItemFormScreenState();
}

// RQ-OBJ-005 / RQ-OBJ-006 / RQ-OBJ-007 / RQ-OBJ-009 / RQ-OBJ-012 / RQ-OBJ-013
// RQ-OBJ-015 / RQ-MED-001 / RQ-MED-002 / RQ-MED-008
class _ItemFormScreenState extends ConsumerState<ItemFormScreen> {
  /// Recreated for each inventory draft so no pending row survives
  /// (DEC-INV-003).
  var _propertiesKey = GlobalKey<CustomPropertiesSectionState>();

  /// Items saved during the room inventory; null outside an inventory
  /// (RQ-INV-002 / DEC-INV-001).
  RoomInventorySession? _inventory;

  /// One key per form section, to bring [ItemFormScreen.initialSection]
  /// into view -- RQ-DET-008 / DEC-DET-010.
  final Map<ItemFormSection, GlobalKey> _sectionKeys = {
    for (final section in ItemFormSection.values) section: GlobalKey(),
  };

  /// The [ItemFormScreen.initialSection] is scrolled to at most once --
  /// DEC-DET-010.
  bool _sectionScrolled = false;

  /// Capture-first prompt is shown at most once -- RQ-MED-002.
  bool _capturePrompted = false;

  /// The [ItemFormScreen.externalFiles] are imported at most once --
  /// RQ-MED-013 / DEC-MED-016.
  bool _externalFilesImported = false;

  /// True while a save runs, and once a successful Save closes the form, so
  /// that a repeated activation (double tap, held Ctrl+S) neither saves nor
  /// records the item twice -- RQ-OBJ-005 / RQ-INV-002 / RQ-NFR-007 /
  /// DEC-INV-003 / DEC-DET-008.
  bool _saving = false;

  /// Incremented when recognised values are applied, so that the sections
  /// owning text controllers are rebuilt from the state -- RQ-OCR-005.
  int _recognitionRevision = 0;

  static const String _identificationKey = 'identification';
  static const String _purchaseKey = 'purchase';

  // RQ-OBJ-005 / RQ-OBJ-006 / RQ-OBJ-007 / RQ-OBJ-009 / RQ-OBJ-012 / RQ-OBJ-013
  // RQ-OBJ-015 / RQ-MED-001 / RQ-MED-002 / RQ-MED-008
  ItemFormControllerProvider get _provider => itemFormControllerProvider(
    itemId: widget.itemId,
    initialRoom: _isEdit ? null : widget.inventoryRoom,
  );

  // RQ-OBJ-005 / RQ-OBJ-006 / RQ-OBJ-007 / RQ-OBJ-009 / RQ-OBJ-012 / RQ-OBJ-013
  // RQ-OBJ-015 / RQ-MED-001 / RQ-MED-002 / RQ-MED-008
  bool get _isEdit => widget.itemId != null;

  // RQ-INV-001 / DEC-INV-001
  @override
  void initState() {
    super.initState();
    final room = widget.inventoryRoom;
    if (!_isEdit && room != null) _inventory = RoomInventorySession(room);
  }

  // RQ-OBJ-005 / RQ-OBJ-006 / RQ-OBJ-007 / RQ-OBJ-009 / RQ-OBJ-012 / RQ-OBJ-013
  // RQ-OBJ-015 / RQ-MED-001 / RQ-MED-002 / RQ-MED-008
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final asyncState = ref.watch(_provider);
    final notifier = ref.read(_provider.notifier);
    final dirty = asyncState.hasValue && notifier.isDirty;
    final inventory = _inventory;

    return PopScope(
      // RQ-INV-003 / DEC-INV-004: in inventory mode, leaving ends the
      // inventory through the summary.
      canPop: inventory == null && !dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (inventory != null) {
          await _finishInventory(context);
          return;
        }
        final discard = await _confirmDiscard(context);
        if (discard && context.mounted) Navigator.of(context).pop();
      },
      // RQ-NFR-007 / DEC-DET-008: Ctrl+S runs the Save button's handler. The
      // focus node is autofocused in edit mode only: in create mode the name
      // field takes the focus (autofocusName).
      child: CallbackShortcuts(
        bindings: {AppShortcuts.saveItem: () => _onSave(context)},
        child: Focus(
          autofocus: _isEdit,
          child: Scaffold(
            appBar: AppBar(
              // Left-aligned title: a centred title collides with the Save
              // button on narrow phones (UI review of the v2 captures).
              centerTitle: false,
              title: Text(
                inventory != null
                    ? l10n.roomInventoryTitle(inventory.room)
                    : _isEdit
                    ? l10n.itemFormTitleEdit
                    : l10n.itemFormTitleCreate,
                overflow: TextOverflow.ellipsis,
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(
                    right: AppConstants.formPadding,
                  ),
                  child: FilledButton(
                    onPressed: () => _onSave(context),
                    child: Text(l10n.commonSave),
                  ),
                ),
              ],
            ),
            body: asyncState.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) =>
                  Center(child: Text(l10n.itemFormLoadError('$err'))),
              data: (formState) => _buildForm(context, formState, notifier),
            ),
            bottomNavigationBar: inventory == null
                ? null
                : _InventoryBar(
                    onFinish: () => _finishInventory(context),
                    onSaveAndNext: () => _onSaveAndNext(context),
                  ),
          ),
        ),
      ),
    );
  }

  // RQ-OBJ-005 / RQ-OBJ-006 / RQ-OBJ-007 / RQ-OBJ-009 / RQ-OBJ-012 / RQ-OBJ-013
  // RQ-OBJ-015 / RQ-MED-001 / RQ-MED-002 / RQ-MED-008
  Widget _buildForm(
    BuildContext context,
    ItemFormState formState,
    ItemFormController notifier,
  ) {
    _scheduleExternalImport(notifier);
    _scheduleCapturePrompt(notifier);
    _scheduleSectionScroll();
    final errors = notifier.visibleErrors;
    final currency =
        ref.watch(appSettingsProvider).value?.currencyCode ??
        SupportedCurrencies.defaultCode;
    final formatters = AppFormatters(context.l10n.localeName, currency);
    final picker = ref.read(mediaPickerServiceProvider);
    // RQ-OCR-001 / RQ-OCR-007 / DEC-OCR-003 / DEC-OCR-007
    final recognitionAvailable = ref
        .watch(textRecognitionServiceProvider)
        .isAvailable;
    final barcodeAvailable = ref
        .watch(barcodeReadingServiceProvider)
        .isAvailable;
    final flow = ItemRecognitionFlow(
      ref: ref,
      notifier: notifier,
      currentState: () => ref.read(_provider).requireValue,
      onApplied: () => setState(() => _recognitionRevision++),
    );

    // DEC-INV-003: keyed on the draft id, so the next inventory draft
    // rebuilds every field and the scroll position.
    // RQ-MED-014 / DEC-MED-017: files dropped onto the form (Windows).
    return FileDropZone(
      onFiles: (batch) =>
          guardImport(context, () => notifier.attachExternalFiles(batch)),
      child: SingleChildScrollView(
        key: ValueKey(formState.id),
        padding: const EdgeInsets.all(AppConstants.formPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _section(
              ItemFormSection.photos,
              PhotosSection(
                attachments: formState.mediaAttachments,
                notifier: notifier,
                pickerService: picker,
              ),
            ),
            _section(
              ItemFormSection.identification,
              IdentificationSection(
                key: ValueKey('$_identificationKey$_recognitionRevision'),
                state: formState,
                notifier: notifier,
                errors: errors,
                autofocusName: !_isEdit && _recognitionRevision == 0,
                onRecognisePhoto: recognitionAvailable
                    ? () => flow.recognisePhotoText(context)
                    : null,
                onReadBarcode: barcodeAvailable
                    ? () => flow.readBarcode(context)
                    : null,
              ),
            ),
            _section(
              ItemFormSection.purchase,
              PurchaseSection(
                key: ValueKey('$_purchaseKey$_recognitionRevision'),
                state: formState,
                notifier: notifier,
                errors: errors,
                formatters: formatters,
              ),
            ),
            _section(
              ItemFormSection.location,
              LocationSection(state: formState, notifier: notifier),
            ),
            _section(
              ItemFormSection.documents,
              DocumentsSection(
                attachments: formState.mediaAttachments,
                notifier: notifier,
                pickerService: picker,
                onRecognise: recognitionAvailable
                    ? (doc) => flow.recogniseDocument(context, doc)
                    : null,
              ),
            ),
            _section(
              ItemFormSection.custom,
              CustomPropertiesSection(
                key: _propertiesKey,
                properties: formState.customProperties,
                notifier: notifier,
              ),
            ),
            _section(
              ItemFormSection.notes,
              NotesSection(state: formState, notifier: notifier),
            ),
          ],
        ),
      ),
    );
  }

  /// [child] keyed for [section] when a section is targeted -- RQ-DET-008 /
  /// DEC-DET-010. Without target no global key is set, so that the next room
  /// inventory draft rebuilds every section instead of reparenting it
  /// (DEC-INV-003).
  Widget _section(ItemFormSection section, Widget child) =>
      widget.initialSection == null
      ? child
      : KeyedSubtree(key: _sectionKeys[section], child: child);

  /// Scrolls [ItemFormScreen.initialSection] into view once the form is
  /// shown -- RQ-DET-008 / RQ-OBJ-024 / DEC-DET-010.
  void _scheduleSectionScroll() {
    final section = widget.initialSection;
    if (section == null || _sectionScrolled) return;
    _sectionScrolled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _sectionKeys[section]?.currentContext;
      if (!mounted || target == null || !target.mounted) return;
      Scrollable.ensureVisible(target);
    });
  }

  /// Attaches the shared files once the form is shown, then releases their
  /// temporary copies -- RQ-MED-013 / DEC-MED-016 / DEC-MED-013.
  void _scheduleExternalImport(ItemFormController notifier) {
    final batch = widget.externalFiles;
    if (batch == null || _externalFilesImported) return;
    _externalFilesImported = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final source = ref.read(sharedFileSourceProvider);
      await guardImport(context, () => notifier.attachExternalFiles(batch));
      await source.release(batch.allPaths);
    });
  }

  /// Capture-first: in create mode, offer the camera once -- RQ-MED-002.
  void _scheduleCapturePrompt(ItemFormController notifier) {
    if (_isEdit || _capturePrompted) return;
    _capturePrompted = true;
    // RQ-MED-013 / DEC-MED-016: the user arrived with files to attach.
    if (widget.externalFiles?.isEmpty == false) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final picker = ref.read(mediaPickerServiceProvider);
      if (!await picker.isCameraAvailable() || !mounted) return;
      // ignore: use_build_context_synchronously
      final picked = await showPhotoSourceSheet(context, picker);
      if (picked.isEmpty || !mounted) return;
      // RQ-INV-002 / DEC-INV-003 (TASK-NFR-015): guarded, the import may be
      // discarded by "Save and next" or rejected (RQ-MED-007).
      await guardImport(context, () async {
        notifier.replaceMainPhoto(
          await notifier.importPickedMedia(
            picked.first,
            MediaType.photo,
            isMainPhoto: true,
          ),
        );
      });
    });
  }

  // RQ-OBJ-005 / RQ-OBJ-006 / RQ-OBJ-007 / RQ-OBJ-009 / RQ-OBJ-012 / RQ-OBJ-013
  // RQ-OBJ-015 / RQ-MED-001 / RQ-MED-002 / RQ-MED-008
  Future<bool> _confirmDiscard(BuildContext context) async {
    final l10n = context.l10n;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.itemFormDiscardTitle),
        content: Text(l10n.itemFormDiscardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonKeepEditing),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.commonDiscard),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  // RQ-OBJ-005 / RQ-OBJ-006 / RQ-OBJ-007 / RQ-OBJ-009 / RQ-OBJ-012 / RQ-OBJ-013
  // RQ-OBJ-015 / RQ-MED-001 / RQ-MED-002 / RQ-MED-008
  // RQ-INV-003 / DEC-INV-004: in inventory mode, Save saves the last item
  // and ends the inventory.
  Future<void> _onSave(BuildContext context) async {
    final navigator = Navigator.of(context);
    final saved = await _save(context);
    if (saved == null || !mounted) return;
    // The form is closing: ignore any further activation.
    _saving = true;
    if (_inventory == null) {
      navigator.pop();
      return;
    }
    _inventory = _inventory!.record(saved);
    // ignore: use_build_context_synchronously
    await _finishInventory(context, guardUnsaved: false);
  }

  /// Saves the draft and records it, then starts the next draft of the same
  /// room -- RQ-INV-002 / DEC-INV-003.
  Future<void> _onSaveAndNext(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final saved = await _save(context);
    if (saved == null || !mounted) return;
    ref.read(_provider.notifier).startNextDraft();
    setState(() {
      _inventory = _inventory!.record(saved);
      _propertiesKey = GlobalKey<CustomPropertiesSectionState>();
      _capturePrompted = false;
      _recognitionRevision = 0;
    });
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.roomInventoryItemSaved(saved.name))),
    );
  }

  /// Ends the room inventory: asks the discard confirmation when
  /// [guardUnsaved] and the draft has unsaved input (RQ-OBJ-013), shows the
  /// summary, then returns to the main screen -- RQ-INV-003 / DEC-INV-004.
  Future<void> _finishInventory(
    BuildContext context, {
    bool guardUnsaved = true,
  }) async {
    final navigator = Navigator.of(context);
    final notifier = ref.read(_provider.notifier);
    if (guardUnsaved && notifier.isDirty && !await _confirmDiscard(context)) {
      return;
    }
    if (!mounted) return;
    final currency =
        ref.read(appSettingsProvider).value?.currencyCode ??
        SupportedCurrencies.defaultCode;
    // ignore: use_build_context_synchronously
    final formatters = AppFormatters(context.l10n.localeName, currency);
    await showRoomInventorySummaryDialog(
      // ignore: use_build_context_synchronously
      context,
      session: _inventory!,
      formatters: formatters,
    );
    if (mounted) navigator.pop();
  }

  /// Commits pending property rows and saves the draft; returns the saved
  /// item, or null after showing why it was not saved, or at once while
  /// another save runs (DEC-INV-003 / DEC-DET-008) -- RQ-OBJ-005 /
  /// RQ-OBJ-015 / RQ-INV-002 / RQ-NFR-007.
  Future<Item?> _save(BuildContext context) async {
    if (_saving) return null;
    _saving = true;
    try {
      return await _saveDraft(context);
    } finally {
      _saving = false;
    }
  }

  /// Body of [_save] -- RQ-OBJ-005 / RQ-OBJ-015 / RQ-INV-002.
  Future<Item?> _saveDraft(BuildContext context) async {
    final navigator = Navigator.of(context);
    final notifier = ref.read(_provider.notifier);
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);

    // RQ-OBJ-015: commit pending custom-property rows first.
    final propertiesOk = _propertiesKey.currentState?.commitPending() ?? true;
    if (!propertiesOk) {
      notifier.markSubmitAttempted();
      messenger.showSnackBar(SnackBar(content: Text(l10n.itemFormFixErrors)));
      return null;
    }

    final result = await notifier.save();
    if (!mounted) return null;
    switch (result) {
      case ItemSaveSuccess(:final savedItem):
        return savedItem;
      case ItemSaveFailure(:final errors):
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              errors.isEmpty ? l10n.itemFormSaveFailed : l10n.itemFormFixErrors,
            ),
          ),
        );
        return null;
      // RQ-OBJ-022 / RQ-OBJ-009 / DEC-OBJ-012 (TASK-NFR-015): the edited item
      // was deleted meanwhile; it is not re-created and the form closes.
      case ItemSaveItemDeleted():
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.itemFormItemDeleted)),
        );
        navigator.pop();
        return null;
    }
  }
}

/// Bottom bar of the item form in room inventory mode: Finish and the primary
/// "Save and next" -- RQ-INV-002 / RQ-INV-003 / DEC-INV-003 / DEC-INV-004 /
/// RQ-DSN-001.
class _InventoryBar extends StatelessWidget {
  const _InventoryBar({required this.onFinish, required this.onSaveAndNext});

  final VoidCallback onFinish;
  final VoidCallback onSaveAndNext;

  static const double _padding = SemanticTokens.spaceDefault;
  static const double _gap = SemanticTokens.spaceMedium;

  // RQ-INV-002 / RQ-INV-003
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: Row(
          children: [
            OutlinedButton(
              onPressed: onFinish,
              child: Text(l10n.roomInventoryFinish),
            ),
            const SizedBox(width: _gap),
            Expanded(
              child: FilledButton.icon(
                onPressed: onSaveAndNext,
                icon: const Icon(Icons.playlist_add),
                label: Text(l10n.roomInventorySaveAndNext),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
