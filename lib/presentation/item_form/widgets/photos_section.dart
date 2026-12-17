// RQ-DET-002 / RQ-OBJ-001 / RQ-MED-001 / RQ-MED-002 / RQ-MED-004 / RQ-MED-008 / RQ-MED-009 / DEC-MED-004 / DEC-MED-012 / RQ-DSN-001
// Photos card of the item form: main photo, additional photo grid, multi-add.
// Generated with Claude Code (v2.0 changes)

import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/media_attachment.dart';
import '../../common/encrypted_media_image.dart';
import '../../common/l10n_extension.dart';
import '../../item_detail/photo_viewer_screen.dart';
import '../item_form_controller.dart';
import '../services/media_picker_service.dart';
import 'delete_media_dialog.dart';
import 'form_section_card.dart';
import 'import_guard.dart';
import 'photo_source_sheet.dart';

const int _gridColumns = 3;
const double _gridSpacing = SemanticTokens.spaceTight;
const double _brokenIconLarge = SemanticTokens.iconHeroSmall;
const double _brokenIconSmall = SemanticTokens.iconLarge;

/// Photos section -- RQ-MED-001 / RQ-MED-008 / RQ-MED-009.
class PhotosSection extends StatelessWidget {
  const PhotosSection({
    super.key,
    required this.attachments,
    required this.notifier,
    required this.pickerService,
    this.errorText,
  });

  final List<MediaAttachment> attachments;
  final ItemFormController notifier;
  final MediaPickerService pickerService;

  /// Visible error of the mandatory main photo (RQ-OBJ-012).
  final String? errorText;

  // RQ-MED-001 / RQ-MED-008 / RQ-MED-009
  MediaAttachment? get _main => attachments
      .where((a) => a.isMainPhoto && a.type == MediaType.photo)
      .firstOrNull;

  // RQ-MED-001 / RQ-MED-008 / RQ-MED-009
  List<MediaAttachment> get _extras => attachments
      .where((a) => a.type == MediaType.photo && !a.isMainPhoto)
      .toList();

  // RQ-MED-001 / RQ-MED-008 / RQ-MED-009
  void _openViewer(BuildContext context, int index) {
    final keys = [
      for (final p in [?_main, ..._extras]) p.storageKey,
    ];
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PhotoViewer(storageKeys: keys, initialIndex: index),
      ),
    );
  }

  // RQ-MED-001 / RQ-MED-008 / RQ-MED-009
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final extras = _extras;
    final firstExtraIndex = _main == null ? 0 : 1;
    return FormSectionCard(
      title: l10n.itemFormSectionPhotos,
      children: [
        _MainPhoto(
          photo: _main,
          onTap: () =>
              _main == null ? _pickMain(context) : _openViewer(context, 0),
          onReplace: () => _pickMain(context),
          hasError: errorText != null,
        ),
        if (errorText != null)
          Text(
            errorText!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        if (extras.isEmpty)
          Text(l10n.galleryNoPhotos, style: theme.textTheme.bodySmall)
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: _gridColumns,
              crossAxisSpacing: _gridSpacing,
              mainAxisSpacing: _gridSpacing,
            ),
            itemCount: extras.length,
            itemBuilder: (context, i) => _PhotoTile(
              photo: extras[i],
              onOpen: () => _openViewer(context, firstExtraIndex + i),
              onSetMain: () => notifier.setMainPhoto(extras[i].id),
              onDelete: () => _delete(context, extras[i]),
            ),
          ),
        OutlinedButton.icon(
          icon: const Icon(Icons.add_a_photo_outlined),
          label: Text(l10n.galleryAddPhoto),
          onPressed: () => _addPhotos(context),
        ),
      ],
    );
  }

  // RQ-MED-001 / RQ-MED-008 / RQ-MED-009
  Future<void> _pickMain(BuildContext context) async {
    final picked = await showPhotoSourceSheet(context, pickerService);
    if (picked.isEmpty || !context.mounted) return;
    await guardImport(context, () async {
      final photo = await notifier.importPickedMedia(
        picked.first,
        MediaType.photo,
        isMainPhoto: true,
      );
      notifier.replaceMainPhoto(photo);
    });
  }

  // RQ-MED-001 / RQ-MED-008 / RQ-MED-009
  Future<void> _addPhotos(BuildContext context) async {
    final picked = await showPhotoSourceSheet(
      context,
      pickerService,
      multiple: true,
    );
    if (!context.mounted) return;
    await guardImport(context, () async {
      for (final file in picked) {
        notifier.addMediaAttachment(
          await notifier.importPickedMedia(
            file,
            MediaType.photo,
            isMainPhoto: false,
          ),
        );
      }
    });
  }

  // RQ-MED-001 / RQ-MED-008 / RQ-MED-009
  Future<void> _delete(BuildContext context, MediaAttachment photo) async {
    if (await confirmMediaDeletion(context)) {
      notifier.removeMediaAttachment(photo.id);
    }
  }
}

// RQ-DET-002 / RQ-OBJ-001 / RQ-MED-001 / RQ-MED-002 / RQ-MED-004 / RQ-MED-008
// RQ-MED-009
class _MainPhoto extends StatelessWidget {
  const _MainPhoto({
    required this.photo,
    required this.onTap,
    required this.onReplace,
    required this.hasError,
  });

  final MediaAttachment? photo;

  /// Opens the viewer (photo present) or picks a photo (placeholder).
  final VoidCallback onTap;

  /// Explicit replace action, shown over an existing photo.
  final VoidCallback onReplace;
  final bool hasError;

  // RQ-DET-002 / RQ-OBJ-001 / RQ-MED-001 / RQ-MED-002 / RQ-MED-004 / RQ-MED-008
  // RQ-MED-009
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppConstants.photoTileRadius);
    return InkWell(
      onTap: onTap,
      borderRadius: radius,
      child: ClipRRect(
        borderRadius: radius,
        child: Container(
          height: AppConstants.photoPlaceholderHeight,
          decoration: photo == null
              ? BoxDecoration(
                  border: Border.all(
                    color: hasError ? scheme.error : scheme.outline,
                  ),
                  borderRadius: radius,
                )
              : null,
          child: photo == null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.add_a_photo_outlined,
                        size: SemanticTokens.iconXLarge,
                      ),
                      const SizedBox(height: SemanticTokens.spaceSmall),
                      Text(
                        '${context.l10n.fieldMainPhoto} *',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(context.l10n.itemFormMainPhotoHint),
                    ],
                  ),
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    MediaImage(
                      storageKey: photo!.storageKey,
                      fallbackIconSize: _brokenIconLarge,
                    ),
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: IconButton.filledTonal(
                        icon: const Icon(Icons.edit),
                        tooltip: context.l10n.itemFormReplaceMainPhoto,
                        onPressed: onReplace,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

// RQ-DET-002 / RQ-OBJ-001 / RQ-MED-001 / RQ-MED-002 / RQ-MED-004 / RQ-MED-008
// RQ-MED-009
class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.photo,
    required this.onOpen,
    required this.onSetMain,
    required this.onDelete,
  });

  final MediaAttachment photo;
  final VoidCallback onOpen;
  final VoidCallback onSetMain;
  final VoidCallback onDelete;

  // RQ-DET-002 / RQ-OBJ-001 / RQ-MED-001 / RQ-MED-002 / RQ-MED-004 / RQ-MED-008
  // RQ-MED-009
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppConstants.photoTileRadius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          MediaImage(
            storageKey: photo.storageKey,
            thumbnail: true,
            fallbackIconSize: _brokenIconSmall,
          ),
          Positioned.fill(child: InkWell(onTap: onOpen)),
          Positioned(
            top: 0,
            right: 0,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton.filledTonal(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.star_outline),
                  tooltip: l10n.itemFormSetAsMain,
                  onPressed: onSetMain,
                ),
                IconButton.filledTonal(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.delete_outline),
                  tooltip: l10n.commonDelete,
                  onPressed: onDelete,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
