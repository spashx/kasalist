// RQ-SEC-002 / RQ-SEC-004 / RQ-MED-005 / RQ-MED-006 / DEC-DAT-012 / DEC-MED-010 / RQ-MED-011
// Unit tests for StartupMaintenance (temp purge and garbage collection).
// Generated with Claude Code

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/migration/startup_maintenance.dart';
import 'package:flutins/data/repositories/item_repository_impl.dart';

import '../../helpers/fake_media_store.dart';
import '../../helpers/item_factory.dart';
import '../../helpers/test_database.dart';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:flutins/data/backup/restore_recovery.dart';
import 'package:flutins/data/media/media_paths.dart';

const String _itemId = 'item-1';
const String _keptKey = '$_itemId/kept.jpg';
const String _orphanKey = '$_itemId/orphan.jpg';

// RQ-SEC-002 / RQ-SEC-004 / RQ-MED-005 / RQ-MED-006
void main() {
  group('StartupMaintenance.run -- DEC-MED-010', () {
    late AppDatabase db;
    late FakeMediaStore store;

    setUp(() {
      db = createTestDatabase();
      store = FakeMediaStore();
    });

    tearDown(() => db.close());

    test(
      'Given referenced and orphan files, When run, Then orphan removed',
      () async {
        await ItemRepositoryImpl(db).saveItem(
          makeItem(
            mediaAttachments: [
              makeAttachment(storageKey: _keptKey, isMainPhoto: true),
            ],
          ),
        );
        store.files[_keptKey] = Uint8List(1);
        store.files[_orphanKey] = Uint8List(1);

        final report = await StartupMaintenance(db, store).run();

        expect(store.tempPurged, isTrue);
        expect(report.garbageFilesRemoved, 1);
        expect(report.legacy.migrated, 0);
        expect(store.files.keys, [_keptKey]);
      },
    );

    test(
      'Given an empty database, When run, Then all files collected',
      () async {
        store.files[_orphanKey] = Uint8List(1);

        final report = await StartupMaintenance(db, store).run();

        expect(report.garbageFilesRemoved, 1);
        expect(store.files, isEmpty);
      },
    );
  });

  group('StartupMaintenance restore recovery -- RQ-BCK-003 (D1)', () {
    late AppDatabase db;
    late FakeMediaStore store;
    late Directory tmp;
    late RestoreRecovery recovery;

    setUp(() {
      db = createTestDatabase();
      store = FakeMediaStore();
      tmp = Directory.systemTemp.createTempSync('flutins_startup_');
      recovery = RestoreRecovery(
        database: db,
        paths: MediaPaths(
          rootPath: p.join(tmp.path, MediaPaths.mediaFolderName),
          tempPath: p.join(tmp.path, MediaPaths.tempFolderName),
        ),
      );
    });

    tearDown(() async {
      await db.close();
      tmp.deleteSync(recursive: true);
    });

    test('Given an uncommitted interrupted restore, When run, Then recovery '
        'runs first and garbage collection proceeds (D1)', () async {
      recovery.oldDir.createSync(recursive: true);
      recovery.mediaDir.createSync(recursive: true);
      recovery.markerFile.writeAsStringSync('{"restoreId":"x"}');
      store.files[_orphanKey] = Uint8List(1);

      final report = await StartupMaintenance(
        db,
        store,
        recovery: recovery,
      ).run();

      expect(recovery.markerFile.existsSync(), isFalse);
      expect(recovery.oldDir.existsSync(), isFalse);
      expect(report.garbageFilesRemoved, 1);
    });

    test('Given recovery fails, When run, Then garbage collection is skipped '
        'so media survive (D1)', () async {
      store.files[_orphanKey] = Uint8List(1);

      final report = await StartupMaintenance(
        db,
        store,
        recovery: _FailingRecovery(db, recovery),
      ).run();

      expect(report.garbageFilesRemoved, 0);
      expect(store.files.keys, [_orphanKey]);
    });
  });
}

// RQ-SEC-002 / RQ-SEC-004 / RQ-MED-005 / RQ-MED-006
class _FailingRecovery extends RestoreRecovery {
  _FailingRecovery(AppDatabase db, RestoreRecovery real)
    : super(
        database: db,
        paths: MediaPaths(
          rootPath: real.mediaDir.path,
          tempPath: real.mediaDir.path,
        ),
      );

  // RQ-SEC-002 / RQ-SEC-004 / RQ-MED-005 / RQ-MED-006
  @override
  Future<void> recoverInterruptedRestore() async =>
      throw const FileSystemException('boom');
}
