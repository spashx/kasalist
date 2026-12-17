// RQ-EXP-002 / DEC-EXP-002 / DEC-EXP-009
// Domain-level interface for ZIP archive export.
// Pure Dart -- no dependency on Flutter, archive package, or any infrastructure.
// Generated with Claude Code (v2.0 changes)

import '../entities/item.dart';

/// Contract for generating a ZIP archive containing a PDF and all media
/// files for the given items -- RQ-EXP-002.
///
/// The concrete implementation lives in lib/data/services/.
abstract interface class ZipExportService {
  /// Creates a ZIP archive in the temporary export directory with the PDF at
  /// [pdfPath] at its root and the media of [items] under `media/<item>/`.
  /// Returns the absolute path of the archive -- RQ-EXP-002 / RQ-SEC-004.
  Future<String> exportToZip(String pdfPath, List<Item> items);
}
