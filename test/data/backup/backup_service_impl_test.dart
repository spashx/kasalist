// RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003 / DEC-BCK-001 / DEC-BCK-002 / DEC-BCK-004 / RQ-BCK-006
// Round-trip, wrong password, corruption and path traversal tests of BackupServiceImpl.
// Generated with Claude Code

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:flutins/data/backup/backup_service_impl.dart';
import 'package:flutins/data/backup/restore_recovery.dart';
import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/media/encrypted_media_store.dart';
import 'package:flutins/data/media/media_cipher.dart';
import 'package:flutins/data/media/media_paths.dart';
import 'package:flutins/data/repositories/settings_repository_impl.dart';
import 'package:flutins/domain/entities/app_settings.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/services/backup_service.dart';

import '../../helpers/image_factory.dart';
import '../../helpers/test_database.dart';

const String _password = 'correct horse';
const String _otherPassword = 'battery staple';
const int _testIterations = 1000;
const int _deviceKeyFill = 7;
const int _otherDeviceKeyFill = 9;
const String _itemA = 'item-a';
const String _itemB = 'item-b';
const String _ownerName = 'Jane Secret-Owner';
const String _itemNameA = 'Distinctive Violin';
const int _docLength = 300;
const int _timestamp = 1700000000000;
const int _photoSize = 40;

// RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
class _Device {
  _Device(this.root, int keyFill)
    : cipher = MediaCipher(List<int>.filled(MediaCipher.keyLength, keyFill)),
      db = createTestDatabase() {
    paths = MediaPaths(
      rootPath: p.join(root.path, MediaPaths.mediaFolderName),
      tempPath: p.join(root.path, MediaPaths.tempFolderName),
    );
    store = EncryptedMediaStore(paths: paths, cipher: cipher);
    service = BackupServiceImpl(
      database: db,
      paths: paths,
      deviceCipher: cipher,
      appVersion: '9.9.9',
      iterations: _testIterations,
    );
  }

  final Directory root;
  final MediaCipher cipher;
  final AppDatabase db;
  late final MediaPaths paths;
  late final EncryptedMediaStore store;
  late final BackupServiceImpl service;

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  Future<void> addItem(String id, String name) => db
      .into(db.items)
      .insert(
        ItemsCompanion.insert(
          id: id,
          name: name,
          category: 'Music',
          acquisitionDate: _timestamp,
          createdAt: _timestamp,
          updatedAt: _timestamp,
          brand: const Value('Stradivari'),
          purchasePriceCents: const Value(123456),
          notes: const Value('private notes'),
        ),
      );

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  Future<void> addMedia(
    String itemId,
    String mediaId,
    MediaType type,
    Uint8List bytes, {
    String? documentType,
    bool main = false,
  }) async {
    final key = await store.importBytes(
      bytes,
      itemId: itemId,
      fileName: type == MediaType.photo ? 'p.jpg' : 'invoice.pdf',
      type: type,
    );
    await db
        .into(db.mediaAttachments)
        .insert(
          MediaAttachmentsCompanion.insert(
            id: mediaId,
            itemId: itemId,
            type: type.name,
            fileName: p.basename(key),
            filePath: key,
            createdAt: _timestamp,
            isMainPhoto: Value(main),
            documentType: Value(documentType),
            sortOrder: const Value(2),
          ),
        );
  }

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  Future<void> seed() async {
    await addItem(_itemA, _itemNameA);
    await addItem(_itemB, 'Second');
    await db
        .into(db.tags)
        .insert(TagsCompanion.insert(id: 't1', name: 'Fragile'));
    await db
        .into(db.itemTags)
        .insert(ItemTagsCompanion.insert(itemId: _itemA, tagId: 't1'));
    await db
        .into(db.itemCustomProperties)
        .insert(
          ItemCustomPropertiesCompanion.insert(
            id: 'cp1',
            itemId: _itemA,
            key: 'Year',
            value: '1721',
          ),
        );
    await addMedia(
      _itemA,
      'm1',
      MediaType.photo,
      makeJpeg(_photoSize, 30),
      main: true,
    );
    await addMedia(
      _itemA,
      'm2',
      MediaType.document,
      Uint8List.fromList(List<int>.generate(_docLength, (i) => i % 251)),
      documentType: 'invoice',
    );
    await addMedia(
      _itemB,
      'm3',
      MediaType.photo,
      makePng(_photoSize, 20),
      main: true,
    );
    await SettingsRepositoryImpl(
      db,
    ).save(const AppSettings(ownerName: _ownerName, appLockEnabled: true));
  }

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  Future<Map<String, Object?>> snapshot() async => {
    'items': [for (final r in await db.select(db.items).get()) r.toJson()],
    'tags': [for (final r in await db.select(db.tags).get()) r.toJson()],
    'itemTags': [
      for (final r in await db.select(db.itemTags).get()) r.toJson(),
    ],
    'props': [
      for (final r in await db.select(db.itemCustomProperties).get())
        r.toJson(),
    ],
    'media': [
      for (final r in await db.select(db.mediaAttachments).get()) r.toJson(),
    ],
    'settings': {
      for (final r in await db.select(db.appSettingsEntries).get())
        r.key: r.value,
    },
  };

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  Future<Map<String, Uint8List>> mediaBytes() async => {
    for (final r in await db.select(db.mediaAttachments).get())
      r.id: await store.read(r.filePath),
  };

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  Set<String> filesOnDisk() {
    final dir = Directory(paths.rootPath);
    if (!dir.existsSync()) return {};
    return {
      for (final f in dir.listSync(recursive: true).whereType<File>())
        p.relative(f.path, from: paths.rootPath),
    };
  }

  // RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
  Future<void> close() => db.close();
}

/// Rewrites [path] replacing the entry [name] with [transform] of its bytes.
/// RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
void _rewriteEntry(
  String path,
  String name,
  List<int> Function(List<int>) transform,
) {
  final archive = ZipDecoder().decodeBytes(File(path).readAsBytesSync());
  final out = Archive();
  for (final f in archive.files) {
    final bytes = f.name == name ? transform(f.readBytes()!) : f.readBytes()!;
    out.addFile(ArchiveFile.noCompress(f.name, bytes.length, bytes));
  }
  File(path).writeAsBytesSync(ZipEncoder().encode(out));
}

// RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
void main() {
  late Directory tmp;
  late _Device source;
  late _Device target;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('flutins_backup_');
    source = _Device(
      Directory(p.join(tmp.path, 'src'))..createSync(),
      _deviceKeyFill,
    );
    target = _Device(
      Directory(p.join(tmp.path, 'dst'))..createSync(),
      _otherDeviceKeyFill,
    );
    await source.seed();
  });

  tearDown(() async {
    await source.close();
    await target.close();
    tmp.deleteSync(recursive: true);
  });

  group('BackupServiceImpl round trip -- RQ-BCK-001 / RQ-BCK-002', () {
    test(
      'Given 2 items with media, tags and settings, When backed up and restored '
      'on another device, Then data and media bytes are identical',
      () async {
        final path = await source.service.createBackup(_password);
        final manifest = await target.service.readManifest(path);
        expect(manifest.itemCount, 2);
        expect(manifest.mediaCount, 3);
        expect(manifest.appVersion, '9.9.9');

        await target.service.restore(path, _password);

        final expected = await source.snapshot();
        final actual = await target.snapshot();
        List<Map<String, Object?>> withoutPath(Map<String, Object?> s) => [
          for (final m in (s['media']! as List).cast<Map<String, Object?>>())
            {...m}..remove('filePath'),
        ];
        expect(actual['items'], expected['items']);
        expect(actual['tags'], expected['tags']);
        expect(actual['itemTags'], expected['itemTags']);
        expect(actual['props'], expected['props']);
        expect(withoutPath(actual), withoutPath(expected));
        expect(await target.mediaBytes(), await source.mediaBytes());
        expect(
          (actual['settings']! as Map)[SettingsKeys.ownerName],
          _ownerName,
        );
      },
    );

    test(
      'Given a target with its own data and app lock, When restored, Then old '
      'data and media are replaced and the app lock setting is kept',
      () async {
        await target.addItem('old', 'Old item');
        await target.addMedia(
          'old',
          'old-m',
          MediaType.document,
          Uint8List.fromList([1, 2, 3]),
        );
        await SettingsRepositoryImpl(target.db).save(const AppSettings());
        final path = await source.service.createBackup(_password);

        await target.service.restore(path, _password);

        final ids = (await target.db.select(target.db.items).get()).map(
          (r) => r.id,
        );
        expect(ids, unorderedEquals([_itemA, _itemB]));
        expect(target.filesOnDisk().length, 5); // 3 files + 2 thumbnails
        expect(
          Directory(p.join(target.root.path, 'media_restore')).existsSync(),
          isFalse,
        );
        expect(
          Directory(p.join(target.root.path, 'media_old')).existsSync(),
          isFalse,
        );
        final settings = await SettingsRepositoryImpl(target.db).load();
        expect(settings.appLockEnabled, isFalse);
        expect(settings.ownerName, _ownerName);
      },
    );

    test(
      'Given a backup, When inspected, Then the manifest and archive contain '
      'no plaintext item data',
      () async {
        final path = await source.service.createBackup(_password);
        final archive = ZipDecoder().decodeBytes(File(path).readAsBytesSync());
        final names = archive.files.map((f) => f.name).toSet();
        expect(names, contains('manifest.json'));
        expect(names, contains('data.enc'));
        expect(names.where((n) => n.startsWith('media/')), hasLength(3));
        expect(names.every((n) => !n.endsWith('.thumb.enc')), isTrue);

        final manifestText = utf8.decode(
          archive.findFile('manifest.json')!.readBytes()!,
        );
        for (final secret in [_itemNameA, _ownerName, 'Stradivari']) {
          expect(manifestText, isNot(contains(secret)));
        }
        final raw = latin1.decode(File(path).readAsBytesSync());
        for (final secret in [_itemNameA, _ownerName, 'Stradivari']) {
          expect(raw, isNot(contains(secret)));
        }
      },
    );

    test(
      'Given a backup, When created, Then settings exclude app_lock_enabled',
      () async {
        final path = await source.service.createBackup(_password);
        await target.service.restore(path, _password);
        final keys = (await target.snapshot())['settings']! as Map;
        expect(keys.containsKey(SettingsKeys.appLockEnabled), isFalse);
      },
    );
  });

  // RQ-NFR-008 / DEC-NFR-028 / DEC-NFR-029: a backup named by the version
  // called "Flutins" is restored by KasaList.
  group('Backup of the former product name -- RQ-NFR-008 / DEC-NFR-028', () {
    test(
      'Given a backup written in the "flutins-backup" format and saved as '
      '"flutins-backup-<n>.flutinsbackup", When KasaList restores it, Then '
      'the data are identical',
      () async {
        final created = await source.service.createBackup(_password);
        expect(p.basename(created), startsWith('kasalist-backup-'));
        final manifest =
            jsonDecode(
                  utf8.decode(
                    ZipDecoder()
                        .decodeBytes(File(created).readAsBytesSync())
                        .findFile('manifest.json')!
                        .readBytes()!,
                  ),
                )
                as Map<String, Object?>;
        expect(manifest['format'], 'flutins-backup');
        final legacy = File(created).renameSync(
          p.join(tmp.path, 'flutins-backup-$_timestamp.flutinsbackup'),
        );

        await target.service.restore(legacy.path, _password);

        final expected = await source.snapshot();
        final actual = await target.snapshot();
        expect(actual['items'], expected['items']);
        expect(await target.mediaBytes(), await source.mediaBytes());
      },
    );
  });

  group('BackupServiceImpl failures -- RQ-BCK-003 / DEC-BCK-004', () {
    test(
      'Given a wrong password, When restoring, Then BackupWrongPasswordException '
      'and nothing changes',
      () async {
        await target.addItem('old', 'Old item');
        final before = await target.snapshot();
        final path = await source.service.createBackup(_password);

        await expectLater(
          target.service.restore(path, _otherPassword),
          throwsA(isA<BackupWrongPasswordException>()),
        );
        expect(await target.snapshot(), before);
        expect(target.filesOnDisk(), isEmpty);
      },
    );

    test(
      'Given a corrupted data.enc, When restoring, Then BackupInvalidFileException '
      'and DB and media are untouched',
      () async {
        await target.addItem('old', 'Old item');
        await target.addMedia(
          'old',
          'old-m',
          MediaType.document,
          Uint8List.fromList([1, 2, 3]),
        );
        final before = await target.snapshot();
        final filesBefore = target.filesOnDisk();
        final path = await source.service.createBackup(_password);
        _rewriteEntry(path, 'data.enc', (b) {
          final copy = List<int>.from(b);
          copy[copy.length ~/ 2] ^= 0xFF;
          return copy;
        });

        await expectLater(
          target.service.restore(path, _password),
          throwsA(isA<BackupInvalidFileException>()),
        );
        expect(await target.snapshot(), before);
        expect(target.filesOnDisk(), filesBefore);
      },
    );

    test(
      'Given a corrupted media entry, When restoring, Then staging is removed '
      'and the current data is untouched',
      () async {
        await target.addItem('old', 'Old item');
        final before = await target.snapshot();
        final path = await source.service.createBackup(_password);
        final mediaEntry = ZipDecoder()
            .decodeBytes(File(path).readAsBytesSync())
            .files
            .firstWhere((f) => f.name.startsWith('media/'))
            .name;
        _rewriteEntry(path, mediaEntry, (b) {
          final copy = List<int>.from(b);
          copy[copy.length - 1] ^= 0xFF;
          return copy;
        });

        await expectLater(
          target.service.restore(path, _password),
          throwsA(isA<BackupInvalidFileException>()),
        );
        expect(await target.snapshot(), before);
        expect(
          Directory(p.join(target.root.path, 'media_restore')).existsSync(),
          isFalse,
        );
      },
    );

    test(
      'Given an unknown format version, When restoring, Then it is rejected',
      () async {
        final path = await source.service.createBackup(_password);
        _rewriteEntry(path, 'manifest.json', (b) {
          final json = jsonDecode(utf8.decode(b)) as Map<String, dynamic>;
          json['formatVersion'] = 99;
          return utf8.encode(jsonEncode(json));
        });

        await expectLater(
          target.service.restore(path, _password),
          throwsA(isA<BackupInvalidFileException>()),
        );
        await expectLater(
          target.service.readManifest(path),
          throwsA(isA<BackupInvalidFileException>()),
        );
      },
    );

    test(
      'Given a file that is not a backup, When reading it, Then it is invalid',
      () async {
        final junk = File(p.join(tmp.path, 'junk.flutinsbackup'))
          ..writeAsBytesSync(List<int>.filled(64, 1));
        await expectLater(
          target.service.readManifest(junk.path),
          throwsA(isA<BackupInvalidFileException>()),
        );
      },
    );

    test('Given a backup whose media row has a traversal storage key, When '
        'restoring, Then it is rejected before any change', () async {
      final good = await source.service.createBackup(_password);
      final tampered = await _tamperKey(source, good, '../../outside.txt');

      final before = await target.snapshot();
      await expectLater(
        target.service.restore(tampered, _password),
        throwsA(isA<BackupInvalidFileException>()),
      );
      expect(await target.snapshot(), before);
      expect(File(p.join(tmp.path, 'outside.txt')).existsSync(), isFalse);
    });

    test(
      'Given createBackup fails midway, When it throws, Then no partial file '
      'stays in the temp directory',
      () async {
        // A media file that is not valid ciphertext makes decrypt throw.
        final key = (await source.db.select(source.db.mediaAttachments).get())
            .first
            .filePath;
        source.paths.fileOf(key).writeAsBytesSync([1, 2, 3]);

        await expectLater(
          source.service.createBackup(_password),
          throwsA(isA<MediaCipherException>()),
        );
        final temp = Directory(source.paths.tempPath);
        expect(
          temp.existsSync() ? temp.listSync() : <FileSystemEntity>[],
          isEmpty,
        );
      },
    );
  });
  group('Crash-safe restore -- RQ-BCK-002 / RQ-BCK-003 (D1)', () {
    Directory support() => Directory(p.dirname(target.paths.rootPath));
    Directory sub(String name) => Directory(p.join(support().path, name));
    File marker() => File(p.join(support().path, RestoreFiles.markerFileName));

    Future<void> seedTargetMedia() async {
      await target.addItem('old-item', 'Old');
      await target.addMedia(
        'old-item',
        'old-m',
        MediaType.document,
        Uint8List.fromList([1, 2, 3]),
      );
    }

    RestoreRecovery recovery() =>
        RestoreRecovery(database: target.db, paths: target.paths);

    test('Given a restore, When completed, Then restore_id is stored and no '
        'marker or old folder remains (D1)', () async {
      final path = await source.service.createBackup(_password);
      await target.service.restore(path, _password);

      final ids = await (target.db.select(
        target.db.appSettingsEntries,
      )..where((t) => t.key.equals(SettingsKeys.restoreId))).get();
      expect(ids, hasLength(1));
      expect(marker().existsSync(), isFalse);
      expect(sub(RestoreFiles.oldFolderName).existsSync(), isFalse);
      expect(sub(RestoreFiles.stagingFolderName).existsSync(), isFalse);
    });

    test('Given a crash after the folder swap and before the DB commit, '
        'When recovering, Then the previous media are back (D1)', () async {
      await seedTargetMedia();
      final before = target.filesOnDisk();
      // Simulated crash state: media <- restored, media_old <- previous.
      Directory(
        target.paths.rootPath,
      ).renameSync(sub(RestoreFiles.oldFolderName).path);
      Directory(p.join(target.paths.rootPath, 'x')).createSync(recursive: true);
      File(p.join(target.paths.rootPath, 'x', 'new.enc')).writeAsBytesSync([9]);
      marker().writeAsStringSync(jsonEncode({'restoreId': 'abc'}));

      await recovery().recoverInterruptedRestore();

      expect(target.filesOnDisk(), before);
      expect(marker().existsSync(), isFalse);
      expect(sub(RestoreFiles.oldFolderName).existsSync(), isFalse);
    });

    test('Given a crash after the DB commit, When recovering, Then the new '
        'media are kept and media_old is deleted (D1)', () async {
      await seedTargetMedia();
      Directory(
        target.paths.rootPath,
      ).renameSync(sub(RestoreFiles.oldFolderName).path);
      Directory(p.join(target.paths.rootPath, 'x')).createSync(recursive: true);
      File(p.join(target.paths.rootPath, 'x', 'new.enc')).writeAsBytesSync([9]);
      marker().writeAsStringSync(jsonEncode({'restoreId': 'abc'}));
      await target.db
          .into(target.db.appSettingsEntries)
          .insert(
            const AppSettingRow(key: SettingsKeys.restoreId, value: 'abc'),
          );
      sub(RestoreFiles.stagingFolderName).createSync();

      await recovery().recoverInterruptedRestore();

      expect(target.filesOnDisk(), {p.join('x', 'new.enc')});
      expect(sub(RestoreFiles.oldFolderName).existsSync(), isFalse);
      expect(sub(RestoreFiles.stagingFolderName).existsSync(), isFalse);
      expect(marker().existsSync(), isFalse);
    });

    test('Given a leftover staging folder without marker, When recovering, '
        'Then it is removed and media are untouched (D1)', () async {
      await seedTargetMedia();
      final before = target.filesOnDisk();
      sub(RestoreFiles.stagingFolderName).createSync();

      await recovery().recoverInterruptedRestore();

      expect(sub(RestoreFiles.stagingFolderName).existsSync(), isFalse);
      expect(target.filesOnDisk(), before);
    });

    test('Given a failing DB transaction, When restoring, Then media folders '
        'are rolled back and the marker deleted (D1)', () async {
      await seedTargetMedia();
      final before = target.filesOnDisk();
      final path = await source.service.createBackup(_password);
      // Make the transaction fail: a trigger rejects settings inserts.
      await target.db.customStatement(
        'CREATE TRIGGER fail_restore BEFORE INSERT ON app_settings '
        "WHEN NEW.key = 'restore_id' "
        'BEGIN SELECT RAISE(ABORT, \'boom\'); END',
      );

      await expectLater(
        target.service.restore(path, _password),
        throwsA(anything),
      );

      expect(target.filesOnDisk(), before);
      expect(marker().existsSync(), isFalse);
      expect(sub(RestoreFiles.oldFolderName).existsSync(), isFalse);
      expect(await target.db.select(target.db.items).get(), hasLength(1));
    });
  });

  group('Missing media files -- RQ-BCK-001 (D5)', () {
    test('Given a row whose file is missing, When backed up and restored, '
        'Then the row is kept without a file (D5)', () async {
      await source.paths
          .fileOf(
            (await source.db.select(source.db.mediaAttachments).get())
                .firstWhere((r) => r.id == 'm3')
                .filePath,
          )
          .delete();

      final path = await source.service.createBackup(_password);
      final manifest = await target.service.readManifest(path);
      expect(manifest.mediaCount, 2);

      await target.service.restore(path, _password);

      final rows = await target.db.select(target.db.mediaAttachments).get();
      expect(rows, hasLength(3));
      final missing = rows.firstWhere((r) => r.id == 'm3');
      expect(target.paths.fileOf(missing.filePath).existsSync(), isFalse);
      expect(target.filesOnDisk().length, greaterThanOrEqualTo(2));
    });
  });
}

/// Builds a backup whose media rows point at [badKey], encrypted with the
/// real backup key (derived from the password and the file's own salt).
/// RQ-BCK-001 / RQ-BCK-002 / RQ-BCK-003
Future<String> _tamperKey(_Device device, String path, String badKey) async {
  final archive = ZipDecoder().decodeBytes(File(path).readAsBytesSync());
  final manifest =
      jsonDecode(utf8.decode(archive.findFile('manifest.json')!.readBytes()!))
          as Map<String, dynamic>;
  final cipher = await BackupServiceImpl.deriveCipher(
    _password,
    base64Decode((manifest['kdf'] as Map)['salt'] as String),
    _testIterations,
  );
  final data =
      jsonDecode(
            utf8.decode(
              await cipher.decrypt(archive.findFile('data.enc')!.readBytes()!),
            ),
          )
          as Map<String, dynamic>;
  final media = (data['media'] as List).cast<Map<String, dynamic>>();
  media.first['filePath'] = badKey;
  final encrypted = await cipher.encrypt(utf8.encode(jsonEncode(data)));
  _rewriteEntry(path, 'data.enc', (_) => encrypted);
  return path;
}
