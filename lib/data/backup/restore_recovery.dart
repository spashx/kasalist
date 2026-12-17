// RQ-BCK-002 / RQ-BCK-003 / DEC-BCK-004 / RQ-BCK-006
// Crash-safe restore protocol: marker file, folder layout and startup recovery.
// Generated with Claude Code (v2.0 changes)

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;

import '../database/app_database.dart';
import '../media/media_paths.dart';
import '../repositories/settings_repository_impl.dart';

/// Names of the restore protocol files -- RQ-BCK-002 / DEC-BCK-004.
abstract final class RestoreFiles {
  RestoreFiles._();

  static const String stagingFolderName = 'media_restore';
  static const String oldFolderName = 'media_old';
  static const String markerFileName = 'restore_pending.json';
  static const String markerIdField = 'restoreId';
  static const int idBytes = 16;
  static const int byteRange = 256;
}

/// Folder layout and recovery of an interrupted restore -- RQ-BCK-002 /
/// RQ-BCK-003 / DEC-BCK-004.
///
/// Restore protocol: stage media, write the marker (random `restoreId`),
/// swap folders, commit the database (which stores the id under
/// `restore_id`), then delete `media_old` and the marker.
/// [recoverInterruptedRestore] decides, from the database `restore_id`, whether an
/// interrupted restore was committed.
class RestoreRecovery {
  RestoreRecovery({required AppDatabase database, required MediaPaths paths})
    : _db = database,
      _paths = paths;

  final AppDatabase _db;
  final MediaPaths _paths;

  // RQ-BCK-003 / RQ-BCK-002
  String get _supportPath => p.dirname(_paths.rootPath);

  // RQ-BCK-003 / RQ-BCK-002
  Directory get stagingDir =>
      Directory(p.join(_supportPath, RestoreFiles.stagingFolderName));
  // RQ-BCK-003 / RQ-BCK-002
  Directory get oldDir =>
      Directory(p.join(_supportPath, RestoreFiles.oldFolderName));
  // RQ-BCK-003 / RQ-BCK-002
  Directory get mediaDir => Directory(_paths.rootPath);
  // RQ-BCK-003 / RQ-BCK-002
  File get markerFile =>
      File(p.join(_supportPath, RestoreFiles.markerFileName));

  /// Generates a random restore id.
  /// RQ-BCK-003 / RQ-BCK-002
  static String newRestoreId(Random random) => base64UrlEncode(
    List<int>.generate(
      RestoreFiles.idBytes,
      (_) => random.nextInt(RestoreFiles.byteRange),
    ),
  );

  /// Writes the marker file holding [restoreId] (RQ-BCK-002).
  Future<void> writeMarker(String restoreId) async {
    await markerFile.parent.create(recursive: true);
    await markerFile.writeAsString(
      jsonEncode({RestoreFiles.markerIdField: restoreId}),
      flush: true,
    );
  }

  /// Deletes the marker file when present.
  /// RQ-BCK-003 / RQ-BCK-002
  Future<void> deleteMarker() async {
    if (await markerFile.exists()) await markerFile.delete();
  }

  /// True while a marker or a staging folder exists: garbage collection must
  /// not run then (RQ-BCK-003).
  Future<bool> hasPendingState() async =>
      await markerFile.exists() || await stagingDir.exists();

  /// Moves `media` aside and promotes the staging folder.
  /// RQ-BCK-003 / RQ-BCK-002
  Future<void> swapIn() async {
    final old = oldDir;
    if (await old.exists()) await old.delete(recursive: true);
    final hadRoot = await mediaDir.exists();
    if (hadRoot) await mediaDir.rename(old.path);
    try {
      await stagingDir.rename(mediaDir.path);
    } on Object {
      if (hadRoot) await old.rename(mediaDir.path);
      rethrow;
    }
  }

  /// Undoes [swapIn] after a failed database transaction.
  /// RQ-BCK-003 / RQ-BCK-002
  Future<void> rollbackSwap() async {
    if (await mediaDir.exists()) await mediaDir.delete(recursive: true);
    if (await oldDir.exists()) await oldDir.rename(mediaDir.path);
  }

  /// Deletes the previous media folder once the restore is committed.
  /// RQ-BCK-003 / RQ-BCK-002
  Future<void> deleteOld() async {
    if (await oldDir.exists()) await oldDir.delete(recursive: true);
  }

  /// Resolves an interrupted restore -- RQ-BCK-002 / RQ-BCK-003.
  ///
  /// Without marker, only a stale staging folder is removed (media are
  /// untouched at that stage). With a marker: committed (database
  /// `restore_id` equals the marker id) -> delete `media_old`; otherwise
  /// restore the previous `media` folder. The marker is deleted last.
  Future<void> recoverInterruptedRestore() async {
    if (!await markerFile.exists()) {
      if (await stagingDir.exists()) await stagingDir.delete(recursive: true);
      return;
    }
    final markerId = await _readMarkerId();
    final committed = markerId != null && markerId == await _storedRestoreId();
    if (committed) {
      await deleteOld();
    } else if (await oldDir.exists()) {
      await rollbackSwap();
    }
    if (await stagingDir.exists()) await stagingDir.delete(recursive: true);
    await deleteMarker();
  }

  // RQ-BCK-003 / RQ-BCK-002
  Future<String?> _readMarkerId() async {
    try {
      final json = jsonDecode(await markerFile.readAsString());
      final id = (json as Map<String, dynamic>)[RestoreFiles.markerIdField];
      return id is String ? id : null;
    } on Object {
      return null;
    }
  }

  // RQ-BCK-003 / RQ-BCK-002
  Future<String?> _storedRestoreId() async {
    final row = await (_db.select(
      _db.appSettingsEntries,
    )..where((t) => t.key.equals(SettingsKeys.restoreId))).getSingleOrNull();
    return row?.value;
  }
}
