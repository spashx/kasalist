// RQ-SEC-002 / RQ-SEC-004 / RQ-MED-005 / RQ-MED-006 / D-78 / D-88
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

const String _itemId = 'item-1';
const String _keptKey = '$_itemId/kept.jpg';
const String _orphanKey = '$_itemId/orphan.jpg';

void main() {
  group('StartupMaintenance.run -- D-88', () {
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
}
