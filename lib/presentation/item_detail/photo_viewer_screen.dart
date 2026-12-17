// RQ-DET-002 / DEC-SCR-004 / RQ-DSN-001
// Full-screen photo viewer: swipe, pinch zoom, previous/next, arrow keys.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/design_tokens.dart';
import '../../domain/entities/media_attachment.dart';
import '../common/encrypted_media_image.dart';
import '../common/l10n_extension.dart';
import 'item_detail_provider.dart';
import 'item_photos.dart';

// RQ-DET-002
abstract final class _Layout {
  static const double maxScale = 5;
  static const Duration pageDuration = SemanticTokens.motionPage;
  static const Curve pageCurve = Curves.easeInOut;
}

/// Viewer over the photos of [itemId], opened at [initialIndex] -- RQ-DET-002.
class PhotoViewerScreen extends ConsumerWidget {
  const PhotoViewerScreen({
    super.key,
    required this.itemId,
    this.initialIndex = 0,
  });

  final String itemId;
  final int initialIndex;

  // RQ-DET-002
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(itemDetailProvider(itemId)).value;
    final photos = item == null
        ? const <MediaAttachment>[]
        : orderedPhotosOf(item);
    return PhotoViewer(
      storageKeys: [for (final p in photos) p.storageKey],
      initialIndex: initialIndex,
    );
  }
}

/// Full-screen viewer over [storageKeys] (swipe, zoom, arrows), usable from
/// the detail screen and from the item form -- RQ-DET-002.
class PhotoViewer extends StatefulWidget {
  const PhotoViewer({
    super.key,
    required this.storageKeys,
    this.initialIndex = 0,
  });

  final List<String> storageKeys;
  final int initialIndex;

  // RQ-DET-002
  @override
  State<PhotoViewer> createState() => _PhotoViewerState();
}

// RQ-DET-002
class _PhotoViewerState extends State<PhotoViewer> {
  late final PageController _controller;
  late int _current;

  // RQ-DET-002
  @override
  void initState() {
    super.initState();
    _current = widget.initialIndex < 0 ? 0 : widget.initialIndex;
    _controller = PageController(initialPage: _current);
  }

  // RQ-DET-002
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // RQ-DET-002
  void _go(int delta, int total) {
    final target = _current + delta;
    if (target < 0 || target >= total) return;
    _controller.animateToPage(
      target,
      duration: _Layout.pageDuration,
      curve: _Layout.pageCurve,
    );
  }

  // RQ-DET-002
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final photos = widget.storageKeys;
    final total = photos.length;
    final index = total == 0 ? 0 : _current.clamp(0, total - 1);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _go(-1, total),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _go(1, total),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: SemanticTokens.surfaceImmersive,
          appBar: AppBar(
            backgroundColor: SemanticTokens.surfaceImmersive,
            foregroundColor: SemanticTokens.textOnImmersive,
            title: total == 0
                ? null
                : Text(l10n.viewerCounter(index + 1, total)),
          ),
          body: total == 0
              ? Center(
                  child: Text(
                    l10n.detailNotFound,
                    style: const TextStyle(
                      color: SemanticTokens.textOnImmersive,
                    ),
                  ),
                )
              : Stack(
                  children: [
                    PageView.builder(
                      controller: _controller,
                      itemCount: total,
                      onPageChanged: (i) => setState(() => _current = i),
                      itemBuilder: (context, i) => InteractiveViewer(
                        maxScale: _Layout.maxScale,
                        child: Center(
                          child: MediaImage(
                            storageKey: photos[i],
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        color: SemanticTokens.textOnImmersive,
                        icon: const Icon(Icons.chevron_left),
                        tooltip: l10n.viewerPrevious,
                        onPressed: index > 0 ? () => _go(-1, total) : null,
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        color: SemanticTokens.textOnImmersive,
                        icon: const Icon(Icons.chevron_right),
                        tooltip: l10n.viewerNext,
                        onPressed: index < total - 1
                            ? () => _go(1, total)
                            : null,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
