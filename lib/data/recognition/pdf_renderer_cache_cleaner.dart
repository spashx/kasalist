// RQ-OCR-008 / RQ-SEC-004 / DEC-OCR-012
// Removes the decrypted PDF copies and page images left by the pdfx renderer.
// Generated with Claude Code

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Deletes the `*.pdf` files at the root of the application temporary
/// directory and its `pdf_renderer_cache` folder -- DEC-OCR-012.
///
/// Android only: there the temporary directory is the private `cacheDir`
/// where pdfx writes; on Windows it is the shared `%TEMP%` of the user,
/// which must never be swept.
class PdfRendererCacheCleaner {
  PdfRendererCacheCleaner({
    Future<String> Function()? temporaryPath,
    bool? isAndroid,
  }) : _temporaryPath = temporaryPath ?? _platformTemporaryPath,
       _isAndroid = isAndroid ?? Platform.isAndroid;

  /// Folder of the page images rendered by pdfx (`Messages.kt`) -- DEC-OCR-012.
  static const String rendererCacheFolder = 'pdf_renderer_cache';

  /// Extension of the documents copied by pdfx `openData` -- DEC-OCR-012.
  static const String pdfExtension = '.pdf';

  final Future<String> Function() _temporaryPath;
  final bool _isAndroid;

  // DEC-OCR-012
  static Future<String> _platformTemporaryPath() async =>
      (await getTemporaryDirectory()).path;

  /// Deletes the leftovers; does nothing outside Android -- RQ-OCR-008.
  Future<void> clean() async {
    if (!_isAndroid) return;
    final root = Directory(await _temporaryPath());
    if (!root.existsSync()) return;
    for (final entity in root.listSync(followLinks: false)) {
      final name = p.basename(entity.path);
      if (entity is File && p.extension(name).toLowerCase() == pdfExtension) {
        await entity.delete();
      } else if (entity is Directory && name == rendererCacheFolder) {
        await entity.delete(recursive: true);
      }
    }
  }
}
