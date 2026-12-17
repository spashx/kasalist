// RQ-SEC-002 / RQ-SEC-003 / RQ-NFR-005 / DEC-DAT-012
// Unit tests for LegacyStorageMigrator (database relocation, media import).
// Generated with Claude Code

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/media/encrypted_media_store.dart';
import 'package:flutins/data/media/media_cipher.dart';
import 'package:flutins/data/media/media_paths.dart';
import 'package:flutins/data/migration/legacy_storage_migrator.dart';
import 'package:flutins/data/repositories/item_repository_impl.dart';

import '../../helpers/image_factory.dart';
import '../../helpers/item_factory.dart';
import '../../helpers/test_database.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/services/media_store.dart';

const String _dbName = AppDatabaseConstants.databaseFileName;
const String _legacyDirName = 'legacy';
const String _targetDirName = 'target';
const String _walSuffix = '-wal';
const String _legacyContent = 'legacy-db';
const String _walContent = 'legacy-wal';
const String _targetContent = 'target-db';
const String _itemId = 'item-1';
const String _legacyAttachmentId = 'att-legacy';
const String _missingAttachmentId = 'att-missing';
const String _relativeAttachmentId = 'att-relative';
const String _relativeKey = '$_itemId/already.jpg';
const String _missingPrefix = '$_itemId/missing_';
const int _photoEdge = 64;
const int _keyFill = 3;

// RQ-SEC-002 / RQ-SEC-003 / RQ-NFR-005
void main() {
  late Directory tmp;
  late String legacyDir;
  late String targetDir;
  const migrator = LegacyStorageMigrator();

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('flutins_test_');
    legacyDir = p.join(tmp.path, _legacyDirName);
    targetDir = p.join(tmp.path, _targetDirName);
    Directory(legacyDir).createSync();
  });

  tearDown(() => tmp.deleteSync(recursive: true));

  group('LegacyStorageMigrator.relocateDatabaseFile -- DEC-DAT-012', () {
    File legacyDb() => File(p.join(legacyDir, _dbName));
    File targetDb() => File(p.join(targetDir, _dbName));

    test(
      'Given a legacy db with wal, When relocated, Then both moved',
      () async {
        legacyDb().writeAsStringSync(_legacyContent);
        File('${legacyDb().path}$_walSuffix').writeAsStringSync(_walContent);

        final moved = await migrator.relocateDatabaseFile(
          legacyDir: legacyDir,
          targetDir: targetDir,
        );

        expect(moved, isTrue);
        expect(legacyDb().existsSync(), isFalse);
        expect(targetDb().readAsStringSync(), _legacyContent);
        expect(
          File('${targetDb().path}$_walSuffix').readAsStringSync(),
          _walContent,
        );
        expect(File('${legacyDb().path}$_walSuffix').existsSync(), isFalse);
      },
    );

    test('Given an existing target, When relocated, Then no-op', () async {
      legacyDb().writeAsStringSync(_legacyContent);
      Directory(targetDir).createSync();
      targetDb().writeAsStringSync(_targetContent);

      final moved = await migrator.relocateDatabaseFile(
        legacyDir: legacyDir,
        targetDir: targetDir,
      );

      expect(moved, isFalse);
      expect(legacyDb().existsSync(), isTrue);
      expect(targetDb().readAsStringSync(), _targetContent);
    });

    test('Given no legacy db, When relocated, Then no-op', () async {
      final moved = await migrator.relocateDatabaseFile(
        legacyDir: legacyDir,
        targetDir: targetDir,
      );

      expect(moved, isFalse);
      expect(targetDb().existsSync(), isFalse);
    });

    test('Given identical directories, When relocated, Then no-op', () async {
      legacyDb().writeAsStringSync(_legacyContent);

      final moved = await migrator.relocateDatabaseFile(
        legacyDir: legacyDir,
        targetDir: legacyDir,
      );

      expect(moved, isFalse);
      expect(legacyDb().readAsStringSync(), _legacyContent);
    });
  });

  group('LegacyStorageMigrator.migrateMedia -- DEC-DAT-012 / RQ-NFR-005', () {
    late AppDatabase db;
    late EncryptedMediaStore store;
    late MediaPaths paths;

    setUp(() {
      db = createTestDatabase();
      paths = MediaPaths(
        rootPath: p.join(tmp.path, MediaPaths.mediaFolderName),
        tempPath: p.join(tmp.path, MediaPaths.tempFolderName),
      );
      store = EncryptedMediaStore(
        paths: paths,
        cipher: MediaCipher(List<int>.filled(MediaCipher.keyLength, _keyFill)),
      );
    });

    tearDown(() => db.close());

    Future<Map<String, String>> storedKeys() async => {
      for (final row in await db.mediaDao.getAllAttachments())
        row.id: row.filePath,
    };

    test(
      'Given legacy, missing and relative rows, When migrated, Then rewritten',
      () async {
        final legacyFile = File(p.join(legacyDir, 'legacy.jpg'))
          ..writeAsBytesSync(makeJpeg(_photoEdge, _photoEdge));
        final missingPath = p.join(legacyDir, 'gone.jpg');
        await ItemRepositoryImpl(db).saveItem(
          makeItem(
            mediaAttachments: [
              makeAttachment(
                id: _legacyAttachmentId,
                storageKey: legacyFile.path,
                isMainPhoto: true,
              ),
              makeAttachment(id: _missingAttachmentId, storageKey: missingPath),
              makeAttachment(
                id: _relativeAttachmentId,
                storageKey: _relativeKey,
              ),
            ],
          ),
        );

        final report = await migrator.migrateMedia(db, store);

        expect(report.migrated, 1);
        expect(report.missing, 1);
        final keys = await storedKeys();
        expect(keys[_legacyAttachmentId], isNot(legacyFile.path));
        expect(
          MediaPaths.isLegacyAbsolutePath(keys[_legacyAttachmentId]!),
          isFalse,
        );
        expect(MediaPaths.itemIdOf(keys[_legacyAttachmentId]!), _itemId);
        expect(paths.fileOf(keys[_legacyAttachmentId]!).existsSync(), isTrue);
        expect(legacyFile.existsSync(), isFalse);
        expect(keys[_missingAttachmentId], startsWith(_missingPrefix));
        expect(keys[_missingAttachmentId], endsWith('.jpg'));
        expect(keys[_relativeAttachmentId], _relativeKey);
      },
    );

    test(
      'Given a migrated database, When migrated again, Then nothing',
      () async {
        final legacyFile = File(p.join(legacyDir, 'legacy.jpg'))
          ..writeAsBytesSync(makeJpeg(_photoEdge, _photoEdge));
        await ItemRepositoryImpl(db).saveItem(
          makeItem(
            mediaAttachments: [
              makeAttachment(
                id: _legacyAttachmentId,
                storageKey: legacyFile.path,
                isMainPhoto: true,
              ),
            ],
          ),
        );
        await migrator.migrateMedia(db, store);

        final second = await migrator.migrateMedia(db, store);

        expect(second.migrated, 0);
        expect(second.missing, 0);
      },
    );
  });

  group('LegacyStorageMigrator safety -- RQ-NFR-005 (D3 / D10 / D11)', () {
    late AppDatabase db;
    late EncryptedMediaStore store;

    setUp(() {
      db = createTestDatabase();
      store = EncryptedMediaStore(
        paths: MediaPaths(
          rootPath: p.join(tmp.path, MediaPaths.mediaFolderName),
          tempPath: p.join(tmp.path, MediaPaths.tempFolderName),
        ),
        cipher: MediaCipher(List<int>.filled(MediaCipher.keyLength, _keyFill)),
      );
    });

    tearDown(() => db.close());

    test('Given a legacy file, When importLegacyFile, Then the source is NOT '
        'deleted and the bytes are stored verbatim (D3 / D10)', () async {
      final bytes = makeJpeg(_photoEdge, _photoEdge);
      final source = File(p.join(legacyDir, 'keep.jpg'))
        ..writeAsBytesSync(bytes);

      final key = await store.importLegacyFile(
        source.path,
        itemId: _itemId,
        type: MediaType.photo,
      );

      expect(source.existsSync(), isTrue);
      expect(await store.read(key), bytes);
    });

    test('Given one failing legacy file, When migrated, Then its row is left '
        'unchanged and the other rows are migrated (D11)', () async {
      final good = File(p.join(legacyDir, 'good.jpg'))
        ..writeAsBytesSync(makeJpeg(_photoEdge, _photoEdge));
      final bad = File(p.join(legacyDir, 'bad.jpg'))
        ..writeAsBytesSync(makeJpeg(_photoEdge, _photoEdge));
      await ItemRepositoryImpl(db).saveItem(
        makeItem(
          mediaAttachments: [
            makeAttachment(id: 'bad', storageKey: bad.path, isMainPhoto: true),
            makeAttachment(id: 'good', storageKey: good.path),
          ],
        ),
      );

      final report = await migrator.migrateMedia(
        db,
        _FailingStore(store, failingPath: bad.path),
      );

      expect(report.migrated, 1);
      final rows = {
        for (final r in await db.mediaDao.getAllAttachments()) r.id: r.filePath,
      };
      expect(rows['bad'], bad.path);
      expect(bad.existsSync(), isTrue);
      expect(MediaPaths.isLegacyAbsolutePath(rows['good']!), isFalse);
      expect(good.existsSync(), isFalse);
    });
  });
}

/// Store whose legacy import fails for one path.
/// RQ-SEC-002 / RQ-SEC-003 / RQ-NFR-005
class _FailingStore implements MediaStore {
  _FailingStore(this._inner, {required this.failingPath});

  final MediaStore _inner;
  final String failingPath;

  // RQ-SEC-002 / RQ-SEC-003 / RQ-NFR-005
  @override
  Future<String> importLegacyFile(
    String absolutePath, {
    required String itemId,
    required MediaType type,
  }) {
    if (absolutePath == failingPath) throw const FileSystemException('boom');
    return _inner.importLegacyFile(absolutePath, itemId: itemId, type: type);
  }

  // RQ-SEC-002 / RQ-SEC-003 / RQ-NFR-005
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
