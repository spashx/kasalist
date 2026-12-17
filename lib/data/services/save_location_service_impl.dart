// RQ-EXP-003 / RQ-EXP-004 / DEC-SCR-008 / ISS-004
// Concrete save-as implementation using file_picker (desktop and mobile).
// Generated with Claude Code (v2.0 changes)

import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../../domain/services/save_location_service.dart';

/// Saves a copy of an export through the platform save dialog
/// -- RQ-EXP-004 / DEC-SCR-008.
///
/// ISS-004: on Android and iOS `FilePicker.saveFile` writes the bytes itself
/// and requires them; on desktop it only returns the chosen path and the
/// file is copied here.
class SaveLocationServiceImpl implements SaveLocationService {
  /// [isMobile] and [saveFile] are injectable for tests.
  SaveLocationServiceImpl({
    bool? isMobile,
    Future<String?> Function({required String fileName, Uint8List? bytes})?
    saveFile,
  }) : _isMobile = isMobile ?? (Platform.isAndroid || Platform.isIOS),
       _saveFile = saveFile ?? _filePickerSave;

  final bool _isMobile;
  final Future<String?> Function({required String fileName, Uint8List? bytes})
  _saveFile;

  // RQ-EXP-004
  static Future<String?> _filePickerSave({
    required String fileName,
    Uint8List? bytes,
  }) => FilePicker.platform.saveFile(fileName: fileName, bytes: bytes);

  // RQ-EXP-004
  @override
  Future<String?> saveCopy(
    String sourcePath, {
    required String suggestedName,
  }) async {
    final source = File(sourcePath);
    if (_isMobile) {
      return _saveFile(
        fileName: suggestedName,
        bytes: await source.readAsBytes(),
      );
    }
    final target = await _saveFile(fileName: suggestedName);
    if (target == null) return null;
    await source.copy(target);
    return target;
  }
}
