// RQ-DET-001 / RQ-DET-002 / DEC-SCR-004
// Ordered list of the photos of an item shared by the detail and the viewer.
// Generated with Claude Code

import '../../domain/entities/item.dart';
import '../../domain/entities/media_attachment.dart';

/// Photos of [item]: main photo first, then the others by sort order
/// -- RQ-DET-002.
List<MediaAttachment> orderedPhotosOf(Item item) {
  final main = item.mainPhoto;
  final others =
      item.mediaAttachments
          .where((a) => a.type == MediaType.photo && a.id != main?.id)
          .toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  return [?main, ...others];
}

/// Documents of [item] by sort order -- RQ-DET-003.
List<MediaAttachment> documentsOf(Item item) =>
    item.mediaAttachments.where((a) => a.type == MediaType.document).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
