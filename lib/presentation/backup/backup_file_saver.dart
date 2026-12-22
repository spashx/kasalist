// RQ-BCK-001 / DEC-BCK-003
// Copies a finished backup to a user-chosen location ("Save as").
// Private to the backup feature: Android needs the bytes in memory, Windows a path.
// Generated with Claude Code

import 'dart:io';

import 'package:file_picker/file_picker.dart';

import '../../domain/services/backup_service.dart';

/// Saves a backup file through the native save dialog -- RQ-BCK-001 / DEC-BCK-003.
class BackupFileSaver {
  const BackupFileSaver();

  /// Returns the saved location, or null when the user cancelled.
  /// RQ-BCK-001
  Future<String?> save({
    required String sourcePath,
    required String dialogTitle,
  }) async {
    final fileName = sourcePath.split(RegExp(r'[\\/]')).last;
    // Android and iOS write the bytes themselves; desktop returns a path.
    final needsBytes = Platform.isAndroid || Platform.isIOS;
    final bytes = needsBytes ? await File(sourcePath).readAsBytes() : null;
    final chosen = await FilePicker.platform.saveFile(
      dialogTitle: dialogTitle,
      fileName: fileName,
      bytes: bytes,
    );
    if (chosen == null) return null;
    if (!needsBytes) {
      final target = chosen.endsWith('.${BackupConstants.fileExtension}')
          ? chosen
          : '$chosen.${BackupConstants.fileExtension}';
      await File(sourcePath).copy(target);
      return target;
    }
    return chosen;
  }
}
