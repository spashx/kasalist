// RQ-SEC-003 / RQ-SCR-001 / RQ-MED-001 / DEC-MED-009
// ImageProvider decoding media decrypted by the MediaStore, and a widget
// wrapper with the standard broken-image fallback.
// Generated with Claude Code

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/media_providers.dart';
import '../../domain/services/media_store.dart';

/// Decrypts and decodes a stored photo -- RQ-SEC-003 / DEC-MED-009.
///
/// Equality is based on ([storageKey], [thumbnail]) so that Flutter's
/// ImageCache serves repeated displays without decrypting again.
@immutable
class EncryptedMediaImage extends ImageProvider<EncryptedMediaImage> {
  const EncryptedMediaImage(
    this.store,
    this.storageKey, {
    this.thumbnail = false,
  });

  final MediaStore store;
  final String storageKey;
  final bool thumbnail;

  static const double _scale = 1.0;

  // RQ-SEC-003
  @override
  Future<EncryptedMediaImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<EncryptedMediaImage>(this);

  // RQ-SEC-003
  @override
  ImageStreamCompleter loadImage(
    EncryptedMediaImage key,
    ImageDecoderCallback decode,
  ) {
    return MultiFrameImageStreamCompleter(
      codec: _loadCodec(key, decode),
      scale: _scale,
      debugLabel: key.storageKey,
    );
  }

  // RQ-SEC-003
  static Future<ui.Codec> _loadCodec(
    EncryptedMediaImage key,
    ImageDecoderCallback decode,
  ) async {
    final bytes = key.thumbnail
        ? await key.store.readThumbnail(key.storageKey)
        : await key.store.read(key.storageKey);
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    return decode(buffer);
  }

  @override
  bool operator ==(Object other) =>
      other is EncryptedMediaImage &&
      other.storageKey == storageKey &&
      other.thumbnail == thumbnail;

  // RQ-SEC-003
  @override
  int get hashCode => Object.hash(storageKey, thumbnail);
}

/// Displays a stored photo with a broken-image fallback -- DEC-MED-009.
/// RQ-SEC-003 / RQ-SCR-001 / RQ-MED-001
class MediaImage extends ConsumerWidget {
  const MediaImage({
    super.key,
    required this.storageKey,
    this.thumbnail = false,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.fallbackIconSize,
  });

  final String storageKey;
  final bool thumbnail;
  final BoxFit fit;
  final double? width;
  final double? height;
  final double? fallbackIconSize;

  // RQ-SEC-003 / RQ-SCR-001 / RQ-MED-001
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(mediaStoreProvider);
    return Image(
      image: EncryptedMediaImage(store, storageKey, thumbnail: thumbnail),
      fit: fit,
      width: width,
      height: height,
      gaplessPlayback: true,
      errorBuilder: (context, error, stackTrace) => SizedBox(
        width: width,
        height: height,
        child: Center(
          child: Icon(Icons.broken_image_outlined, size: fallbackIconSize),
        ),
      ),
    );
  }
}
