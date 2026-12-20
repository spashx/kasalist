// RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003 / DEC-BCK-001 / DEC-BCK-002 / DEC-BCK-003 / DEC-BCK-004
// Encrypted backup container (ZIP + PBKDF2 + AES-256-GCM) and all-or-nothing restore.
// Generated with Claude Code

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:cryptography/cryptography.dart';
import 'package:path/path.dart' as p;

import '../../domain/entities/media_attachment.dart';
import '../../domain/services/backup_service.dart';
import '../database/app_database.dart';
import '../media/encrypted_media_store.dart';
import '../media/media_cipher.dart';
import '../media/media_paths.dart';
import '../repositories/settings_repository_impl.dart';
import 'restore_recovery.dart';

/// Format constants of the `.flutinsbackup` container -- DEC-BCK-001 / DEC-BCK-002.
/// RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
abstract final class BackupFormat {
  BackupFormat._();

  static const String formatName = 'flutins-backup';
  static const int formatVersion = 1;
  static const String kdfName = 'PBKDF2-HMAC-SHA256';
  static const String cipherName = 'AES-256-GCM';

  /// OWASP recommendation for PBKDF2-HMAC-SHA256 (DEC-BCK-002).
  static const int productionIterations = 600000;

  /// Upper bound accepted from a file, so a crafted manifest cannot freeze
  /// the application.
  static const int maxIterations = 10000000;
  static const int saltLength = 16;
  static const int keyBits = 256;

  static const String manifestEntry = 'manifest.json';
  static const String dataEntry = 'data.enc';
  static const String mediaFolder = 'media/';
  static const String encryptedSuffix = '.enc';

  /// Constant encrypted into the manifest to check the password (DEC-BCK-001).
  static const String verifierText = 'flutins-backup-v1';

  /// File name prefix of a new backup; restore never reads it, so backups
  /// named by the former product are restored too (RQ-NFR-008 / DEC-NFR-029).
  static const String filePrefix = 'kasalist-backup-';
}

/// JSON field names -- never rename (backups reference them).
/// RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
abstract final class _Json {
  _Json._();

  static const String format = 'format';
  static const String formatVersion = 'formatVersion';
  static const String createdAt = 'createdAt';
  static const String appVersion = 'appVersion';
  static const String itemCount = 'itemCount';
  static const String mediaCount = 'mediaCount';
  static const String kdf = 'kdf';
  static const String algorithm = 'algorithm';
  static const String iterations = 'iterations';
  static const String salt = 'salt';
  static const String cipher = 'cipher';
  static const String verifier = 'verifier';

  static const String schemaVersion = 'schemaVersion';
  static const String items = 'items';
  static const String tags = 'tags';
  static const String itemTags = 'itemTags';
  static const String customProperties = 'customProperties';
  static const String media = 'media';
  static const String settings = 'settings';
}

/// Parsed and validated `data.enc` content.
/// RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
class _BackupData {
  _BackupData({
    required this.items,
    required this.tags,
    required this.itemTags,
    required this.properties,
    required this.media,
    required this.settings,
  });

  final List<ItemRow> items;
  final List<TagRow> tags;
  final List<ItemTag> itemTags;
  final List<ItemCustomProperty> properties;
  final List<MediaAttachmentRow> media;
  final Map<String, String> settings;
}

/// Opened ZIP backup; closes its file handle in [close].
/// RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
class _Container {
  _Container._(this._input, this._archive);

  final InputFileStream _input;
  final Archive _archive;

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  static Future<_Container> open(String path) async {
    final input = InputFileStream(path);
    try {
      return _Container._(input, ZipDecoder().decodeStream(input));
    } on Object {
      await input.close();
      throw const BackupInvalidFileException('not a ZIP archive');
    }
  }

  /// Bytes of entry [name], or null when it does not exist.
  /// RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  Uint8List? read(String name) {
    final file = _archive.findFile(name);
    if (file == null || !file.isFile) return null;
    try {
      return file.readBytes();
    } on Object {
      throw BackupInvalidFileException('unreadable entry $name');
    }
  }

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  Future<void> close() => _input.close();
}

/// [BackupService] implementation -- ADR-BCK-001.
/// RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
class BackupServiceImpl implements BackupService {
  BackupServiceImpl({
    required AppDatabase database,
    required this._paths,
    required this._deviceCipher,
    this.appVersion = '',
    this.iterations = BackupFormat.productionIterations,
    DateTime Function()? clock,
    Random? random,
  }) : _db = database,
       _clock = clock ?? DateTime.now,
       _random = random ?? Random.secure();

  final AppDatabase _db;
  final MediaPaths _paths;
  final MediaCipher _deviceCipher;
  final DateTime Function() _clock;
  final Random _random;

  /// Application version written into new manifests.
  final String appVersion;

  /// PBKDF2 iterations of new backups (stored in each manifest, DEC-BCK-002).
  final int iterations;

  // -------------------------------------------------------------------------
  // Create
  // -------------------------------------------------------------------------

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  @override
  Future<String> createBackup(String password) async {
    final data = await _dumpDatabase();
    final media = [
      for (final row in data.media)
        if (await _paths.fileOf(row.filePath).exists()) row,
    ];
    final salt = Uint8List.fromList(
      List<int>.generate(BackupFormat.saltLength, (_) => _random.nextInt(256)),
    );
    final cipher = await deriveCipher(password, salt, iterations);

    final now = _clock();
    final manifest = <String, Object?>{
      _Json.format: BackupFormat.formatName,
      _Json.formatVersion: BackupFormat.formatVersion,
      _Json.createdAt: now.toUtc().toIso8601String(),
      _Json.appVersion: appVersion,
      _Json.itemCount: data.items.length,
      _Json.mediaCount: media.length,
      _Json.kdf: {
        _Json.algorithm: BackupFormat.kdfName,
        _Json.iterations: iterations,
        _Json.salt: base64Encode(salt),
      },
      _Json.cipher: BackupFormat.cipherName,
      _Json.verifier: base64Encode(
        await cipher.encrypt(utf8.encode(BackupFormat.verifierText)),
      ),
    };

    await Directory(_paths.tempPath).create(recursive: true);
    final target = p.join(
      _paths.tempPath,
      '${BackupFormat.filePrefix}${now.microsecondsSinceEpoch}'
      '.${BackupConstants.fileExtension}',
    );
    final output = OutputFileStream(target);
    try {
      final encoder = ZipEncoder()..startEncode(output);
      _add(
        encoder,
        BackupFormat.manifestEntry,
        utf8.encode(jsonEncode(manifest)),
      );
      _add(
        encoder,
        BackupFormat.dataEntry,
        await cipher.encrypt(utf8.encode(jsonEncode(_encodeData(data)))),
      );
      for (final row in media) {
        final clear = await _deviceCipher.decrypt(
          await _paths.fileOf(row.filePath).readAsBytes(),
        );
        _add(
          encoder,
          _mediaEntryName(row.filePath),
          await cipher.encrypt(clear),
        );
      }
      encoder.endEncode();
      await output.close();
    } on Object {
      await output.close();
      final partial = File(target);
      if (await partial.exists()) await partial.delete();
      rethrow;
    }
    return target;
  }

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  static void _add(ZipEncoder encoder, String name, List<int> bytes) {
    encoder.add(ArchiveFile.noCompress(name, bytes.length, bytes));
  }

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  static String _mediaEntryName(String storageKey) =>
      '${BackupFormat.mediaFolder}$storageKey${BackupFormat.encryptedSuffix}';

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  Future<_BackupData> _dumpDatabase() async {
    final settings = await _db.select(_db.appSettingsEntries).get();
    return _BackupData(
      items: await _db.select(_db.items).get(),
      tags: await _db.select(_db.tags).get(),
      itemTags: await _db.select(_db.itemTags).get(),
      properties: await _db.select(_db.itemCustomProperties).get(),
      media: await _db.select(_db.mediaAttachments).get(),
      settings: {
        for (final row in settings)
          if (row.key != SettingsKeys.appLockEnabled &&
              row.key != SettingsKeys.restoreId)
            row.key: row.value,
      },
    );
  }

  /// All media rows are kept, even those whose file is missing (RQ-BCK-001).
  Map<String, Object?> _encodeData(_BackupData data) => {
    _Json.schemaVersion: AppDatabaseConstants.schemaVersion,
    _Json.items: [for (final r in data.items) r.toJson()],
    _Json.tags: [for (final r in data.tags) r.toJson()],
    _Json.itemTags: [for (final r in data.itemTags) r.toJson()],
    _Json.customProperties: [for (final r in data.properties) r.toJson()],
    _Json.media: [for (final r in data.media) r.toJson()],
    _Json.settings: data.settings,
  };

  // -------------------------------------------------------------------------
  // Manifest
  // -------------------------------------------------------------------------

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  @override
  Future<BackupManifest> readManifest(String path) async {
    final container = await _Container.open(path);
    try {
      return _parseManifest(container).$1;
    } finally {
      await container.close();
    }
  }

  /// Returns the public manifest and the raw JSON map.
  /// RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  (BackupManifest, Map<String, dynamic>) _parseManifest(_Container container) {
    final raw = container.read(BackupFormat.manifestEntry);
    if (raw == null) {
      throw const BackupInvalidFileException('manifest missing');
    }
    try {
      final json = jsonDecode(utf8.decode(raw)) as Map<String, dynamic>;
      if (json[_Json.format] != BackupFormat.formatName) {
        throw const BackupInvalidFileException('unknown format');
      }
      if (json[_Json.formatVersion] != BackupFormat.formatVersion) {
        throw const BackupInvalidFileException('unsupported format version');
      }
      final kdf = json[_Json.kdf] as Map<String, dynamic>;
      if (kdf[_Json.algorithm] != BackupFormat.kdfName ||
          json[_Json.cipher] != BackupFormat.cipherName) {
        throw const BackupInvalidFileException('unsupported algorithms');
      }
      final manifest = BackupManifest(
        formatVersion: json[_Json.formatVersion] as int,
        createdAt: DateTime.parse(json[_Json.createdAt] as String),
        appVersion: json[_Json.appVersion] as String,
        itemCount: json[_Json.itemCount] as int,
        mediaCount: json[_Json.mediaCount] as int,
      );
      return (manifest, json);
    } on BackupInvalidFileException {
      rethrow;
    } on Object {
      throw const BackupInvalidFileException('malformed manifest');
    }
  }

  // -------------------------------------------------------------------------
  // Restore
  // -------------------------------------------------------------------------

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  @override
  Future<void> restore(String path, String password) async {
    final container = await _Container.open(path);
    final recovery = RestoreRecovery(database: _db, paths: _paths);
    final staging = recovery.stagingDir;
    var stagingCreated = false;
    var stagedMedia = const <MediaAttachmentRow>[];
    _BackupData data;
    try {
      // Steps 1-3: nothing is touched until the password and data are valid.
      final (_, manifest) = _parseManifest(container);
      final cipher = await _openCipher(manifest, password);
      data = await _readData(container, cipher);

      // Step 1: stage media with the device key.
      if (await staging.exists()) await staging.delete(recursive: true);
      await staging.create(recursive: true);
      stagingCreated = true;
      stagedMedia = await _stageMedia(container, cipher, data, staging);
    } on Object {
      if (stagingCreated && await staging.exists()) {
        await staging.delete(recursive: true);
      }
      rethrow;
    } finally {
      await container.close();
    }

    // Step 2: marker (random id), RQ-BCK-003.
    final restoreId = RestoreRecovery.newRestoreId(_random);
    await recovery.writeMarker(restoreId);
    // Step 3: folder swap.
    try {
      await recovery.swapIn();
    } on Object {
      await recovery.deleteMarker();
      if (await staging.exists()) await staging.delete(recursive: true);
      rethrow;
    }
    // Step 4: single transaction; folders are rolled back when it fails.
    try {
      await _replaceDatabase(data, stagedMedia, restoreId);
    } on Object {
      await recovery.rollbackSwap();
      await recovery.deleteMarker();
      rethrow;
    }
    // Step 5: cleanup.
    await recovery.deleteOld();
    await recovery.deleteMarker();
  }

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  Future<MediaCipher> _openCipher(
    Map<String, dynamic> manifest,
    String password,
  ) async {
    final Uint8List salt;
    final int rounds;
    final Uint8List verifier;
    try {
      final kdf = manifest[_Json.kdf] as Map<String, dynamic>;
      salt = base64Decode(kdf[_Json.salt] as String);
      rounds = kdf[_Json.iterations] as int;
      verifier = base64Decode(manifest[_Json.verifier] as String);
    } on Object {
      throw const BackupInvalidFileException('malformed key parameters');
    }
    if (rounds < 1 || rounds > BackupFormat.maxIterations || salt.isEmpty) {
      throw const BackupInvalidFileException('invalid key parameters');
    }
    if (!MediaCipher.isEncrypted(verifier)) {
      throw const BackupInvalidFileException('malformed verifier');
    }
    final cipher = await deriveCipher(password, salt, rounds);
    try {
      final clear = await cipher.decrypt(verifier);
      if (utf8.decode(clear, allowMalformed: true) !=
          BackupFormat.verifierText) {
        throw const BackupWrongPasswordException();
      }
    } on MediaCipherException {
      throw const BackupWrongPasswordException();
    }
    return cipher;
  }

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  Future<_BackupData> _readData(
    _Container container,
    MediaCipher cipher,
  ) async {
    final encrypted = container.read(BackupFormat.dataEntry);
    if (encrypted == null) {
      throw const BackupInvalidFileException('data missing');
    }
    try {
      final json =
          jsonDecode(utf8.decode(await cipher.decrypt(encrypted)))
              as Map<String, dynamic>;
      return _decodeData(json);
    } on BackupInvalidFileException {
      rethrow;
    } on Object {
      throw const BackupInvalidFileException('data damaged');
    }
  }

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  _BackupData _decodeData(Map<String, dynamic> json) {
    final version = json[_Json.schemaVersion];
    if (version is! int || version > AppDatabaseConstants.schemaVersion) {
      throw const BackupInvalidFileException('unsupported schema version');
    }
    List<T> rows<T>(String key, T Function(Map<String, dynamic>) from) => [
      for (final raw in json[key] as List<dynamic>)
        from(raw as Map<String, dynamic>),
    ];

    final data = _BackupData(
      items: rows(_Json.items, ItemRow.fromJson),
      tags: rows(_Json.tags, TagRow.fromJson),
      itemTags: rows(_Json.itemTags, ItemTag.fromJson),
      properties: rows(_Json.customProperties, ItemCustomProperty.fromJson),
      media: rows(_Json.media, MediaAttachmentRow.fromJson),
      settings: (json[_Json.settings] as Map<String, dynamic>)
          .cast<String, String>(),
    );
    _checkIntegrity(data);
    return data;
  }

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  void _checkIntegrity(_BackupData data) {
    final itemIds = data.items.map((r) => r.id).toSet();
    final tagIds = data.tags.map((r) => r.id).toSet();
    final valid =
        data.itemTags.every(
          (r) => itemIds.contains(r.itemId) && tagIds.contains(r.tagId),
        ) &&
        data.properties.every((r) => itemIds.contains(r.itemId)) &&
        data.media.every((r) => itemIds.contains(r.itemId));
    if (!valid) throw const BackupInvalidFileException('broken references');
    for (final row in data.media) {
      try {
        MediaPaths.validateKey(row.filePath);
        MediaPaths.validateKey(MediaPaths.buildKey(row.itemId, 'x'));
      } on InvalidStorageKeyException {
        throw const BackupInvalidFileException('invalid storage key');
      }
    }
    if (data.settings.containsKey(SettingsKeys.appLockEnabled)) {
      data.settings.remove(SettingsKeys.appLockEnabled);
    }
  }

  /// Decrypts every media entry and stores it under a new key in [staging].
  /// Returns the media rows with their storage key rewritten (DEC-BCK-004).
  /// RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  Future<List<MediaAttachmentRow>> _stageMedia(
    _Container container,
    MediaCipher backupCipher,
    _BackupData data,
    Directory staging,
  ) async {
    final stagingStore = EncryptedMediaStore(
      paths: MediaPaths(rootPath: staging.path, tempPath: _paths.tempPath),
      cipher: _deviceCipher,
    );
    final rewritten = <MediaAttachmentRow>[];
    for (final row in data.media) {
      final encrypted = container.read(_mediaEntryName(row.filePath));
      if (encrypted == null) {
        // File was missing at backup time (RQ-BCK-001): keep the row, its
        // key resolves to no file (broken-image placeholder).
        rewritten.add(row);
        continue;
      }
      final Uint8List clear;
      try {
        clear = await backupCipher.decrypt(encrypted);
      } on MediaCipherException {
        throw BackupInvalidFileException('media damaged: ${row.filePath}');
      }
      final type = row.type == MediaType.photo.name
          ? MediaType.photo
          : MediaType.document;
      final newKey = await stagingStore.importVerbatim(
        clear,
        itemId: row.itemId,
        fileName: p.posix.basename(row.filePath),
        type: type,
      );
      rewritten.add(row.copyWith(filePath: newKey));
    }
    return rewritten;
  }

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  Future<void> _replaceDatabase(
    _BackupData data,
    List<MediaAttachmentRow> media,
    String restoreId,
  ) {
    return _db.transaction(() async {
      await _db.delete(_db.itemTags).go();
      await _db.delete(_db.itemCustomProperties).go();
      await _db.delete(_db.mediaAttachments).go();
      await _db.delete(_db.items).go();
      await _db.delete(_db.tags).go();
      // app_lock_enabled is device-specific: keep the current value.
      await (_db.delete(
        _db.appSettingsEntries,
      )..where((t) => t.key.isNotValue(SettingsKeys.appLockEnabled))).go();
      await _db.batch((b) {
        b.insertAll(_db.items, data.items);
        b.insertAll(_db.tags, data.tags);
        b.insertAll(_db.itemTags, data.itemTags);
        b.insertAll(_db.itemCustomProperties, data.properties);
        b.insertAll(_db.mediaAttachments, media);
        b.insertAll(_db.appSettingsEntries, [
          for (final e in data.settings.entries)
            if (e.key != SettingsKeys.restoreId)
              AppSettingRow(key: e.key, value: e.value),
        ]);
      });
      await _db
          .into(_db.appSettingsEntries)
          .insertOnConflictUpdate(
            AppSettingRow(key: SettingsKeys.restoreId, value: restoreId),
          );
    });
  }

  // -------------------------------------------------------------------------
  // Key derivation
  // -------------------------------------------------------------------------

  /// Derives the backup cipher: PBKDF2-HMAC-SHA256 in a background isolate
  /// -- DEC-BCK-002 (public so tests can forge backups).
  /// RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  static Future<MediaCipher> deriveCipher(
    String password,
    List<int> salt,
    int rounds,
  ) async {
    final passwordBytes = utf8.encode(password);
    final key = await Isolate.run(() async {
      final derived = await Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: rounds,
        bits: BackupFormat.keyBits,
      ).deriveKey(secretKey: SecretKey(passwordBytes), nonce: salt);
      return derived.extractBytes();
    });
    return MediaCipher(key);
  }
}
