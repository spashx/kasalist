// RQ-MED-006 / RQ-MED-003 / RQ-MED-004 / RQ-MED-010 / DEC-DAT-014 / DEC-SCR-010 / RQ-DSN-001 / RQ-OCR-001 / RQ-OCR-007
// Documents card of the item form: typed document list, multi-add, delete.
// Generated with Claude Code (v2.0 changes)

import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../domain/entities/media_attachment.dart';
import '../../common/enum_labels.dart';
import '../../common/l10n_extension.dart';
import '../item_form_controller.dart';
import '../recognition/recognisable_document.dart';
import '../services/media_picker_service.dart';
import 'delete_media_dialog.dart';
import 'form_section_card.dart';
import 'import_guard.dart';

/// Documents section -- RQ-MED-003 / RQ-MED-010.
class DocumentsSection extends StatelessWidget {
  const DocumentsSection({
    super.key,
    required this.attachments,
    required this.notifier,
    required this.pickerService,
    this.onRecognise,
  });

  final List<MediaAttachment> attachments;
  final ItemFormController notifier;
  final MediaPickerService pickerService;

  /// Recognition of a document; null when recognition is unavailable, which
  /// hides the action -- RQ-OCR-001 / RQ-OCR-007.
  final ValueChanged<MediaAttachment>? onRecognise;

  // RQ-MED-003 / RQ-MED-010
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final documents = attachments
        .where((a) => a.type == MediaType.document)
        .toList();
    return FormSectionCard(
      title: l10n.itemFormSectionDocuments,
      children: [
        if (documents.isEmpty)
          Text(
            l10n.galleryNoDocuments,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        for (final doc in documents)
          _DocumentRow(
            key: ValueKey(doc.id),
            document: doc,
            onTypeChanged: (t) => notifier.setDocumentType(doc.id, t),
            onDelete: () => _delete(context, doc),
            onRecognise:
                onRecognise == null ||
                    RecognisableDocument.kindOf(doc.fileName) == null
                ? null
                : () => onRecognise!(doc),
          ),
        OutlinedButton.icon(
          icon: const Icon(Icons.note_add_outlined),
          label: Text(l10n.galleryAddDocument),
          onPressed: () => _add(context),
        ),
      ],
    );
  }

  // RQ-MED-003 / RQ-MED-010
  Future<void> _add(BuildContext context) async {
    final picked = await pickerService.pickDocuments();
    if (!context.mounted) return;
    await guardImport(context, () async {
      for (final file in picked) {
        notifier.addMediaAttachment(
          await notifier.importPickedMedia(
            file,
            MediaType.document,
            isMainPhoto: false,
          ),
        );
      }
    });
  }

  // RQ-MED-003 / RQ-MED-010
  Future<void> _delete(BuildContext context, MediaAttachment doc) async {
    if (await confirmMediaDeletion(context)) {
      notifier.removeMediaAttachment(doc.id);
    }
  }
}

// RQ-MED-006 / RQ-MED-003 / RQ-MED-004 / RQ-MED-010
class _DocumentRow extends StatelessWidget {
  const _DocumentRow({
    super.key,
    required this.document,
    required this.onTypeChanged,
    required this.onDelete,
    this.onRecognise,
  });

  final MediaAttachment document;
  final ValueChanged<DocumentType> onTypeChanged;
  final VoidCallback onDelete;

  /// Recognition of this image or PDF document, or null -- RQ-OCR-001.
  final VoidCallback? onRecognise;

  // RQ-MED-006 / RQ-MED-003 / RQ-MED-004 / RQ-MED-010
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        const Icon(Icons.insert_drive_file_outlined),
        const SizedBox(width: SemanticTokens.spaceSmall),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(document.fileName, overflow: TextOverflow.ellipsis),
              DropdownButton<DocumentType>(
                value: document.documentType ?? DocumentType.defaultType,
                isDense: true,
                isExpanded: true,
                underline: const SizedBox.shrink(),
                onChanged: (t) {
                  if (t != null) onTypeChanged(t);
                },
                items: [
                  for (final type in DocumentType.values)
                    DropdownMenuItem(
                      value: type,
                      child: Text(type.label(l10n)),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (onRecognise != null)
          IconButton(
            icon: const Icon(Icons.document_scanner_outlined),
            tooltip: l10n.recognitionRecogniseDocument,
            onPressed: onRecognise,
          ),
        IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: l10n.commonDelete,
          onPressed: onDelete,
        ),
      ],
    );
  }
}
