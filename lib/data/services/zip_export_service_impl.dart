// RQ-EXP-002 / RQ-EXP-005 / RQ-SEC-004 / DEC-EXP-009 / DEC-MED-011
// Generated with Claude Code (v2.0 changes)
// Concrete ZIP export implementation using the `archive` package.
// Bundles the PDF report (archive root) with all media files; the archive is
// written to the temporary export directory.

import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;

import '../../domain/entities/item.dart';
import '../../domain/services/media_store.dart';
import '../../domain/services/zip_export_service.dart';

// ---------------------------------------------------------------------------
// Constants
// ---------------------------------------------------------------------------

// RQ-EXP-002 / RQ-EXP-005 / RQ-SEC-004
abstract final class _ZipStrings {
  _ZipStrings._();

  static const String mediaFolder = 'media';

  /// ZIP entry separator on every platform (RQ-EXP-005).
  static const String separator = '/';

  // RQ-NFR-008 / DEC-NFR-029: file name starts with the product name.
  static const String filePrefix = 'kasalist_export_';
  static const String fileExtension = '.zip';
}

// ---------------------------------------------------------------------------
// Implementation
// ---------------------------------------------------------------------------

/// Bundles a PDF report and all item media files into a ZIP archive
/// -- RQ-EXP-002 / DEC-EXP-009.
class ZipExportServiceImpl implements ZipExportService {
  /// v2.0 (ADR-MED-002 DEC-MED-011): media bytes come from the encrypted store.
  ZipExportServiceImpl(this._media);

  final MediaStore _media;

  /// Returns [name], or `name (2).ext`, `name (3).ext`... so that the result
  /// is not in [used]; the returned name is added to [used] -- RQ-EXP-005.
  static String uniqueEntryName(String name, Set<String> used) {
    var candidate = name;
    var counter = 2;
    while (used.contains(candidate)) {
      final dot = name.lastIndexOf('.');
      final slash = name.lastIndexOf(_ZipStrings.separator);
      final hasExt = dot > slash + 1;
      final stem = hasExt ? name.substring(0, dot) : name;
      final ext = hasExt ? name.substring(dot) : '';
      candidate = '$stem ($counter)$ext';
      counter++;
    }
    used.add(candidate);
    return candidate;
  }

  // RQ-EXP-002
  @override
  Future<String> exportToZip(String pdfPath, List<Item> items) async {
    final archive = Archive();

    // -- Add the PDF report
    final pdfFile = File(pdfPath);
    final pdfBytes = await pdfFile.readAsBytes();
    final usedEntryNames = <String>{};
    archive.addFile(
      ArchiveFile(
        uniqueEntryName(p.basename(pdfPath), usedEntryNames),
        pdfBytes.length,
        pdfBytes,
      ),
    );

    // -- Add all media files, organized per item
    // RQ-EXP-005: '/' separators and unique entry names per item folder.
    final addedKeys = <String>{};
    for (final item in items) {
      final folder = _sanitizeFileName(item.name);
      for (final attachment in item.mediaAttachments) {
        if (!addedKeys.add(attachment.storageKey)) continue;
        final Uint8List bytes;
        try {
          bytes = await _media.read(attachment.storageKey);
        } on Object {
          continue; // missing or unreadable file is skipped
        }
        final entryName = uniqueEntryName(
          [
            _ZipStrings.mediaFolder,
            folder,
            _sanitizeFileName(attachment.fileName),
          ].join(_ZipStrings.separator),
          usedEntryNames,
        );
        archive.addFile(ArchiveFile(entryName, bytes.length, bytes));
      }
    }

    final zipBytes = ZipEncoder().encode(archive);
    final dir = Directory(await _media.tempDirectoryPath());
    await dir.create(recursive: true);
    final targetPath = p.join(
      dir.path,
      '${_ZipStrings.filePrefix}${_timestamp(DateTime.now())}'
      '${_ZipStrings.fileExtension}',
    );
    await File(targetPath).writeAsBytes(zipBytes);
    return targetPath;
  }

  // -----------------------------------------------------------------------
  // Helpers
  // -----------------------------------------------------------------------

  // RQ-EXP-002
  static String _timestamp(DateTime now) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${now.year}-${two(now.month)}-${two(now.day)}'
        '_${two(now.hour)}${two(now.minute)}${two(now.second)}';
  }

  /// Replaces characters that are invalid in file/folder names with
  /// underscores; empty, `.` and `..` names become `_` (path traversal, D12).
  /// RQ-EXP-002
  String _sanitizeFileName(String name) {
    final cleaned = name.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
    final trimmed = cleaned.trim();
    return trimmed.isEmpty || trimmed == '.' || trimmed == '..' ? '_' : cleaned;
  }
}
