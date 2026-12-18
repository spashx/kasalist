// RQ-OCR-002 / RQ-OCR-003 / DEC-OCR-002 / RQ-DSN-001 / RQ-LNG-001
// Sheet choosing the photo to recognise: a new camera photo or an attached photo.
// Generated with Claude Code

import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../domain/entities/media_attachment.dart';
import '../../common/encrypted_media_image.dart';
import '../../common/l10n_extension.dart';

/// Photo chosen for a recognition -- RQ-OCR-002 / RQ-OCR-003.
sealed class PhotoRecognitionSource {
  const PhotoRecognitionSource();
}

/// A new photo taken with the camera, never attached to the item.
class CameraPhotoSource extends PhotoRecognitionSource {
  const CameraPhotoSource();
}

/// A photo already attached to the item.
class AttachedPhotoSource extends PhotoRecognitionSource {
  const AttachedPhotoSource(this.photo);

  final MediaAttachment photo;
}

/// Opens the source choice, or returns null when there is no source or the
/// user cancels -- RQ-OCR-002 / RQ-OCR-003.
Future<PhotoRecognitionSource?> showPhotoRecognitionSource(
  BuildContext context, {
  required String title,
  required bool cameraAvailable,
  required List<MediaAttachment> photos,
}) async {
  if (!cameraAvailable && photos.isEmpty) return null;
  return showModalBottomSheet<PhotoRecognitionSource>(
    context: context,
    isScrollControlled: true,
    builder: (_) => PhotoRecognitionSourceSheet(
      title: title,
      cameraAvailable: cameraAvailable,
      photos: photos,
    ),
  );
}

/// Source choice sheet -- RQ-OCR-002 / RQ-OCR-003.
class PhotoRecognitionSourceSheet extends StatelessWidget {
  const PhotoRecognitionSourceSheet({
    super.key,
    required this.title,
    required this.cameraAvailable,
    required this.photos,
  });

  /// Key of the camera option -- RQ-OCR-002.
  static const Key cameraKey = ValueKey('recognition-source-camera');

  static const String _photoPrefix = 'recognition-source-photo';

  /// Key of the option of an attached photo -- RQ-OCR-002.
  static Key photoKey(String attachmentId) =>
      ValueKey('$_photoPrefix-$attachmentId');

  final String title;
  final bool cameraAvailable;
  final List<MediaAttachment> photos;

  // RQ-OCR-002 / RQ-OCR-003 / RQ-DSN-001
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: SemanticTokens.spaceMedium,
            ),
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                if (cameraAvailable)
                  ListTile(
                    key: cameraKey,
                    leading: const Icon(Icons.camera_alt_outlined),
                    title: Text(l10n.photoSourceCamera),
                    onTap: () =>
                        Navigator.of(context).pop(const CameraPhotoSource()),
                  ),
                for (final photo in photos)
                  ListTile(
                    key: photoKey(photo.id),
                    leading: SizedBox.square(
                      dimension: SemanticTokens.thumbnailSmall,
                      child: MediaImage(
                        storageKey: photo.storageKey,
                        thumbnail: true,
                      ),
                    ),
                    title: Text(
                      photo.fileName,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () =>
                        Navigator.of(context).pop(AttachedPhotoSource(photo)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
