// RQ-MED-014 / DEC-MED-017 / DEC-MED-016 / RQ-DSN-001 / ADR-DSN-001
// Drop zone of the item form: accepts files dropped from the file explorer on
// Windows and highlights the form while a drag hovers it.
// Generated with Claude Code

import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../data/providers/external_file_providers.dart';
import '../../../domain/value_objects/external_file_batch.dart';

/// Wraps [child] in a `desktop_drop` target when [fileDropSupportedProvider]
/// is true (Windows) and hands the dropped files, classified with the drop
/// policy, to [onFiles] -- RQ-MED-014 / DEC-MED-017.
class FileDropZone extends ConsumerStatefulWidget {
  const FileDropZone({super.key, required this.child, required this.onFiles});

  final Widget child;

  /// Receives the non-empty batch of dropped files -- RQ-MED-014.
  final ValueChanged<ExternalFileBatch> onFiles;

  /// Key of the hover highlight, for tests -- RQ-MED-014.
  static const Key highlightKey = Key('fileDropHighlight');

  // RQ-MED-014
  @override
  ConsumerState<FileDropZone> createState() => _FileDropZoneState();
}

// RQ-MED-014 / DEC-MED-017
class _FileDropZoneState extends ConsumerState<FileDropZone> {
  static const double _borderWidth = SemanticTokens.strokeEmphasis;
  static const double _corner = ComponentTokens.cardCorner;
  static const int _tintAlpha = SemanticTokens.attentionTintAlpha;

  bool _hovering = false;

  // RQ-MED-014
  void _setHovering(bool value) {
    if (_hovering != value) setState(() => _hovering = value);
  }

  // RQ-MED-014 / DEC-MED-016: dropped folders are ignored.
  void _onDropped(DropDoneDetails details) {
    _setHovering(false);
    final batch = ExternalFileBatch.classify([
      for (final item in details.files)
        if (item is DropItemFile) item.path,
    ], ExternalFileIntakePolicy.drop);
    if (!batch.isEmpty) widget.onFiles(batch);
  }

  // RQ-MED-014 / RQ-DSN-001
  @override
  Widget build(BuildContext context) {
    if (!ref.watch(fileDropSupportedProvider)) return widget.child;
    final primary = Theme.of(context).colorScheme.primary;
    return DropTarget(
      onDragEntered: (_) => _setHovering(true),
      onDragExited: (_) => _setHovering(false),
      onDragDone: _onDropped,
      child: Stack(
        children: [
          widget.child,
          if (_hovering)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  key: FileDropZone.highlightKey,
                  decoration: BoxDecoration(
                    color: primary.withAlpha(_tintAlpha),
                    border: Border.all(color: primary, width: _borderWidth),
                    borderRadius: BorderRadius.circular(_corner),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
