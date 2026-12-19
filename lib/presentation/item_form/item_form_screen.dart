// RQ-OBJ-005 / RQ-OBJ-006 / RQ-OBJ-007 / RQ-OBJ-009 / RQ-OBJ-012 / RQ-OBJ-013
// RQ-OBJ-015 / RQ-MED-001 / RQ-MED-002 / RQ-MED-008 / DEC-OBJ-007 / DEC-SCR-010
// RQ-OCR-001 / RQ-OCR-002 / RQ-OCR-003 / RQ-OCR-005 / RQ-OCR-007 / DEC-OCR-007 / RQ-OBJ-021 / DEC-OBJ-009
// RQ-NFR-007 / DEC-DET-008
// Item create / edit form screen (v2): sectioned Material 3 cards, always
// enabled Save, error display after touch or submit, discard confirmation,
// and capture-first photo prompt in create mode.
// Generated with Claude Code (v2.0 changes)

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_shortcuts.dart';
import '../../core/formatting/app_formatters.dart';
import '../../data/providers/recognition_providers.dart';
import '../../data/providers/repository_providers.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/media_attachment.dart';
import '../common/l10n_extension.dart';
import 'item_form_controller.dart';
import 'recognition/item_recognition_flow.dart';
import 'services/media_picker_service.dart';
import 'widgets/custom_properties_section.dart';
import 'widgets/documents_section.dart';
import 'widgets/identification_section.dart';
import 'widgets/location_section.dart';
import 'widgets/notes_section.dart';
import 'widgets/photo_source_sheet.dart';
import 'widgets/photos_section.dart';
import 'widgets/purchase_section.dart';

/// Item creation / edit form screen -- RQ-OBJ-005 / RQ-OBJ-009 / DEC-SCR-010.
///
/// When [itemId] is null the screen operates in create mode (RQ-OBJ-005),
/// otherwise in edit mode (RQ-OBJ-009).
class ItemFormScreen extends ConsumerStatefulWidget {
  const ItemFormScreen({super.key, this.itemId});

  /// The id of the item to edit, or null for create mode.
  final String? itemId;

  // RQ-OBJ-009 / RQ-OBJ-005
  @override
  ConsumerState<ItemFormScreen> createState() => _ItemFormScreenState();
}

// RQ-OBJ-005 / RQ-OBJ-006 / RQ-OBJ-007 / RQ-OBJ-009 / RQ-OBJ-012 / RQ-OBJ-013
// RQ-OBJ-015 / RQ-MED-001 / RQ-MED-002 / RQ-MED-008
class _ItemFormScreenState extends ConsumerState<ItemFormScreen> {
  final _propertiesKey = GlobalKey<CustomPropertiesSectionState>();

  /// Capture-first prompt is shown at most once -- RQ-MED-002.
  bool _capturePrompted = false;

  /// Incremented when recognised values are applied, so that the sections
  /// owning text controllers are rebuilt from the state -- RQ-OCR-005.
  int _recognitionRevision = 0;

  static const String _identificationKey = 'identification';
  static const String _purchaseKey = 'purchase';

  // RQ-OBJ-005 / RQ-OBJ-006 / RQ-OBJ-007 / RQ-OBJ-009 / RQ-OBJ-012 / RQ-OBJ-013
  // RQ-OBJ-015 / RQ-MED-001 / RQ-MED-002 / RQ-MED-008
  ItemFormControllerProvider get _provider =>
      itemFormControllerProvider(itemId: widget.itemId);

  // RQ-OBJ-005 / RQ-OBJ-006 / RQ-OBJ-007 / RQ-OBJ-009 / RQ-OBJ-012 / RQ-OBJ-013
  // RQ-OBJ-015 / RQ-MED-001 / RQ-MED-002 / RQ-MED-008
  bool get _isEdit => widget.itemId != null;

  // RQ-OBJ-005 / RQ-OBJ-006 / RQ-OBJ-007 / RQ-OBJ-009 / RQ-OBJ-012 / RQ-OBJ-013
  // RQ-OBJ-015 / RQ-MED-001 / RQ-MED-002 / RQ-MED-008
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final asyncState = ref.watch(_provider);
    final notifier = ref.read(_provider.notifier);
    final dirty = asyncState.hasValue && notifier.isDirty;

    return PopScope(
      canPop: !dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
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
                _isEdit ? l10n.itemFormTitleEdit : l10n.itemFormTitleCreate,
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
    _scheduleCapturePrompt(notifier);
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

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.formPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PhotosSection(
            attachments: formState.mediaAttachments,
            notifier: notifier,
            pickerService: picker,
          ),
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
          PurchaseSection(
            key: ValueKey('$_purchaseKey$_recognitionRevision'),
            state: formState,
            notifier: notifier,
            errors: errors,
            formatters: formatters,
          ),
          LocationSection(state: formState, notifier: notifier),
          DocumentsSection(
            attachments: formState.mediaAttachments,
            notifier: notifier,
            pickerService: picker,
            onRecognise: recognitionAvailable
                ? (doc) => flow.recogniseDocument(context, doc)
                : null,
          ),
          CustomPropertiesSection(
            key: _propertiesKey,
            properties: formState.customProperties,
            notifier: notifier,
          ),
          NotesSection(state: formState, notifier: notifier),
        ],
      ),
    );
  }

  /// Capture-first: in create mode, offer the camera once -- RQ-MED-002.
  void _scheduleCapturePrompt(ItemFormController notifier) {
    if (_isEdit || _capturePrompted) return;
    _capturePrompted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final picker = ref.read(mediaPickerServiceProvider);
      if (!await picker.isCameraAvailable() || !mounted) return;
      // ignore: use_build_context_synchronously
      final picked = await showPhotoSourceSheet(context, picker);
      if (picked.isEmpty || !mounted) return;
      notifier.replaceMainPhoto(
        await notifier.importPickedMedia(
          picked.first,
          MediaType.photo,
          isMainPhoto: true,
        ),
      );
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
  Future<void> _onSave(BuildContext context) async {
    final notifier = ref.read(_provider.notifier);
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    // RQ-OBJ-015: commit pending custom-property rows first.
    final propertiesOk = _propertiesKey.currentState?.commitPending() ?? true;
    if (!propertiesOk) {
      notifier.markSubmitAttempted();
      messenger.showSnackBar(SnackBar(content: Text(l10n.itemFormFixErrors)));
      return;
    }

    final result = await notifier.save();
    if (!mounted) return;
    switch (result) {
      case ItemSaveSuccess():
        navigator.pop();
      case ItemSaveFailure(:final errors):
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              errors.isEmpty ? l10n.itemFormSaveFailed : l10n.itemFormFixErrors,
            ),
          ),
        );
    }
  }
}
