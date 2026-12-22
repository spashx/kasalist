// RQ-MED-001 / RQ-MED-002 / RQ-MED-008 / DEC-MED-003 / RQ-DSN-001
// Bottom sheet for choosing a photo source (camera or gallery).
// Conditionally hides the camera option when no camera is detected (RQ-MED-002).
// When only one option is available, skips the sheet entirely (DEC-MED-003).
// Generated with Claude Code (v2.0 changes)

import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../services/media_picker_service.dart';
import '../../common/l10n_extension.dart';

// ---------------------------------------------------------------------------
// Constants
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// Public API
// ---------------------------------------------------------------------------

/// Shows a photo source selection sheet -- DEC-MED-003.
///
/// When camera is unavailable (RQ-MED-002), opens the gallery picker
/// directly without showing a sheet. Returns the picked files, empty when
/// the user cancelled. With [multiple] the gallery allows selecting several
/// photos at once (RQ-MED-008); the camera always yields one.
Future<List<PickedFile>> showPhotoSourceSheet(
  BuildContext context,
  MediaPickerService pickerService, {
  bool multiple = false,
}) async {
  Future<List<PickedFile>> fromGallery() async {
    if (multiple) return pickerService.pickPhotosFromGallery();
    final file = await pickerService.pickPhotoFromGallery();
    return [?file];
  }

  Future<List<PickedFile>> fromCamera() async {
    final file = await pickerService.pickPhotoFromCamera();
    return [?file];
  }

  final hasCamera = await pickerService.isCameraAvailable();

  // DEC-MED-003: Skip sheet when only one option exists.
  if (!hasCamera) return fromGallery();

  if (!context.mounted) return const [];

  final _PhotoSource? source = await showModalBottomSheet<_PhotoSource>(
    context: context,
    builder: (BuildContext sheetContext) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: SemanticTokens.spaceMedium,
              ),
              child: Text(
                context.l10n.photoSourceTitle,
                style: Theme.of(sheetContext).textTheme.titleMedium,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: Text(context.l10n.photoSourceCamera),
              onTap: () => Navigator.of(sheetContext).pop(_PhotoSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(context.l10n.photoSourceGallery),
              onTap: () => Navigator.of(sheetContext).pop(_PhotoSource.gallery),
            ),
          ],
        ),
      );
    },
  );

  if (source == null) return const [];

  return switch (source) {
    _PhotoSource.camera => fromCamera(),
    _PhotoSource.gallery => fromGallery(),
  };
}

/// Internal enum for the two photo source options.
/// RQ-MED-001 / RQ-MED-002 / RQ-MED-008
enum _PhotoSource { camera, gallery }
