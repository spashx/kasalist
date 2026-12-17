// RQ-MED-005 / RQ-MED-006 / RQ-MED-007 / RQ-OBJ-017 / RQ-SEC-002 / RQ-SEC-003 / RQ-SEC-004 / DEC-MED-007 / DEC-MED-010
// Unit tests for EncryptedMediaStore against a temporary directory.
// Generated with Claude Code

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:flutins/data/media/encrypted_media_store.dart';
import 'package:flutins/data/media/media_cipher.dart';
import 'package:flutins/data/media/media_paths.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/services/media_store.dart';

import '../../helpers/image_factory.dart';

const String _itemId = 'item-1';
const String _otherItemId = 'item-2';
const String _missingKey = '$_itemId/missing.jpg';
const String _docName = 'invoice.PDF';
const String _docExtension = '.pdf';
const String _jpgExtension = '.jpg';
const String _brokenPhotoName = 'broken.png';
const String _brokenPhotoExtension = '.png';
const String _unsafeName = 'a<b>:c/d.pdf';
const String _sanitizedName = 'a_b__c_d.pdf';
const int _keyFill = 5;
const int _bigWidth = 1000;
const int _bigHeight = 800;
const int _thumbEdge = 320;
const int _docLength = 200;
final List<int> _docBytes = List<int>.generate(_docLength, (i) => i % 251);

// RQ-MED-005 / RQ-MED-006 / RQ-MED-007 / RQ-OBJ-017 / RQ-SEC-002 / RQ-SEC-003
// RQ-SEC-004
void main() {
  late Directory tmp;
  late MediaPaths paths;
  late MediaCipher cipher;
  late EncryptedMediaStore store;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('flutins_test_');
    paths = MediaPaths(
      rootPath: p.join(tmp.path, MediaPaths.mediaFolderName),
      tempPath: p.join(tmp.path, MediaPaths.tempFolderName),
    );
    cipher = MediaCipher(List<int>.filled(MediaCipher.keyLength, _keyFill));
    store = EncryptedMediaStore(paths: paths, cipher: cipher);
  });

  tearDown(() => tmp.deleteSync(recursive: true));

  File source(String name, List<int> bytes) {
    final file = File(p.join(tmp.path, name));
    file.writeAsBytesSync(bytes);
    return file;
  }

  group('EncryptedMediaStore photo import -- RQ-MED-007 / RQ-SEC-003', () {
    test(
      'Given a PNG photo, When imported, Then key is itemId/uuid.jpg',
      () async {
        final src = source('p.png', makePng(_bigWidth, _bigHeight));

        final key = await store.importFile(
          src.path,
          itemId: _itemId,
          type: MediaType.photo,
        );

        expect(key, matches(RegExp(r'^item-1/[0-9a-f-]{36}\.jpg$')));
        expect(p.extension(key), _jpgExtension);
      },
    );

    test(
      'Given a photo, When imported, Then the stored file is encrypted',
      () async {
        final src = source('p.jpg', makeJpeg(_bigWidth, _bigHeight));
        final key = await store.importFile(
          src.path,
          itemId: _itemId,
          type: MediaType.photo,
        );

        final raw = paths.fileOf(key).readAsBytesSync();

        expect(MediaCipher.isEncrypted(raw), isTrue);
        expect(raw.sublist(0, MediaCipher.magic.length), MediaCipher.magic);
        expect(isJpegBytes(raw), isFalse);
      },
    );

    test(
      'Given a photo, When read, Then a decodable JPEG is returned',
      () async {
        final src = source('p.png', makePng(_bigWidth, _bigHeight));
        final key = await store.importFile(
          src.path,
          itemId: _itemId,
          type: MediaType.photo,
        );

        final bytes = await store.read(key);

        expect(isJpegBytes(bytes), isTrue);
        expect(decodeOrThrow(bytes).width, _bigWidth);
      },
    );

    test('Given a photo, When readThumbnail, Then a smaller image', () async {
      final src = source('p.jpg', makeJpeg(_bigWidth, _bigHeight));
      final key = await store.importFile(
        src.path,
        itemId: _itemId,
        type: MediaType.photo,
      );

      final thumb = decodeOrThrow(await store.readThumbnail(key));

      expect(paths.thumbnailOf(key).existsSync(), isTrue);
      expect(thumb.width, _thumbEdge);
      expect(thumb.width, lessThan(_bigWidth));
    });
  });

  group('EncryptedMediaStore document import -- RQ-SEC-003', () {
    test(
      'Given a document, When imported, Then bytes and extension kept',
      () async {
        final src = source(_docName, _docBytes);

        final key = await store.importFile(
          src.path,
          itemId: _itemId,
          type: MediaType.document,
        );

        expect(p.extension(key), _docExtension);
        expect(await store.read(key), _docBytes);
        expect(paths.thumbnailOf(key).existsSync(), isFalse);
        expect(
          MediaCipher.isEncrypted(paths.fileOf(key).readAsBytesSync()),
          isTrue,
        );
      },
    );

    test(
      'Given thumbnail missing, When readThumbnail, Then full file',
      () async {
        final key = await store.importBytes(
          Uint8List.fromList(_docBytes),
          itemId: _itemId,
          fileName: _docName,
          type: MediaType.document,
        );
        expect(await store.readThumbnail(key), _docBytes);
      },
    );

    test('Given bytes, When importBytes, Then stored under the item', () async {
      final key = await store.importBytes(
        Uint8List.fromList(_docBytes),
        itemId: _itemId,
        fileName: _docName,
        type: MediaType.document,
      );

      expect(MediaPaths.itemIdOf(key), _itemId);
      expect(p.extension(key), _docExtension);
      expect(await store.read(key), _docBytes);
    });

    // RQ-MED-007 / DEC-MED-007: a user photo that cannot be decoded is
    // rejected instead of being stored as is.
    test(
      'Given undecodable photo bytes, When imported, Then rejected and nothing stored',
      () async {
        await expectLater(
          store.importBytes(
            Uint8List.fromList(_docBytes),
            itemId: _itemId,
            fileName: _brokenPhotoName,
            type: MediaType.photo,
          ),
          throwsA(isA<UnsupportedPhotoException>()),
        );

        expect(paths.itemFolder(_itemId).existsSync(), isFalse);
      },
    );

    // RQ-MED-007 / DEC-MED-007
    test(
      'Given an undecodable photo file, When importFile, Then rejected',
      () async {
        final src = source(_brokenPhotoName, _docBytes);

        await expectLater(
          store.importFile(src.path, itemId: _itemId, type: MediaType.photo),
          throwsA(isA<UnsupportedPhotoException>()),
        );
      },
    );

    // RQ-MED-007 / RQ-BCK-002: restored photos stay byte-identical.
    test(
      'Given undecodable photo bytes, When importVerbatim, Then kept as is',
      () async {
        final key = await store.importVerbatim(
          Uint8List.fromList(_docBytes),
          itemId: _itemId,
          fileName: _brokenPhotoName,
          type: MediaType.photo,
        );

        expect(p.extension(key), _brokenPhotoExtension);
        expect(await store.read(key), _docBytes);
        expect(paths.thumbnailOf(key).existsSync(), isFalse);
      },
    );

    // RQ-MED-007 / RQ-NFR-005: legacy photos keep their bytes.
    test(
      'Given an undecodable legacy photo, When importLegacyFile, Then kept as is',
      () async {
        final src = source(_brokenPhotoName, _docBytes);

        final key = await store.importLegacyFile(
          src.path,
          itemId: _itemId,
          type: MediaType.photo,
        );

        expect(await store.read(key), _docBytes);
      },
    );

    test(
      'Given a legacy file, When importLegacyFile, Then source kept (D3)',
      () async {
        final src = source('legacy.pdf', _docBytes);

        final key = await store.importLegacyFile(
          src.path,
          itemId: _itemId,
          type: MediaType.document,
        );

        expect(src.existsSync(), isTrue);
        expect(await store.read(key), _docBytes);
      },
    );
  });

  group(
    'EncryptedMediaStore duplicate / export -- RQ-OBJ-017 / RQ-SEC-004',
    () {
      test(
        'Given a photo, When duplicated, Then copy with thumbnail',
        () async {
          final src = source('p.jpg', makeJpeg(_bigWidth, _bigHeight));
          final key = await store.importFile(
            src.path,
            itemId: _itemId,
            type: MediaType.photo,
          );

          final copy = await store.duplicate(key, targetItemId: _otherItemId);

          expect(copy, isNot(key));
          expect(MediaPaths.itemIdOf(copy), _otherItemId);
          expect(await store.read(copy), await store.read(key));
          expect(paths.thumbnailOf(copy).existsSync(), isTrue);
        },
      );

      test('Given a document, When duplicated, Then no thumbnail', () async {
        final key = await store.importBytes(
          Uint8List.fromList(_docBytes),
          itemId: _itemId,
          fileName: _docName,
          type: MediaType.document,
        );

        final copy = await store.duplicate(key, targetItemId: _otherItemId);

        expect(paths.thumbnailOf(copy).existsSync(), isFalse);
        expect(await store.read(copy), _docBytes);
      });

      test('Given a file, When exportToTemp, Then plaintext in temp', () async {
        final key = await store.importBytes(
          Uint8List.fromList(_docBytes),
          itemId: _itemId,
          fileName: _docName,
          type: MediaType.document,
        );

        final path = await store.exportToTemp(key, fileName: _unsafeName);

        expect(p.isWithin(paths.tempPath, path), isTrue);
        expect(p.basename(path), _sanitizedName);
        expect(File(path).readAsBytesSync(), _docBytes);
      });

      test(
        'Given nothing, When tempDirectoryPath, Then the folder exists',
        () async {
          final path = await store.tempDirectoryPath();
          expect(path, paths.tempPath);
          expect(Directory(path).existsSync(), isTrue);
        },
      );

      test('Given forbidden characters, When sanitized, Then underscores', () {
        expect(
          EncryptedMediaStore.sanitizeFileName(_unsafeName),
          _sanitizedName,
        );
        expect(EncryptedMediaStore.sanitizeFileName('  '), '_');
        expect(EncryptedMediaStore.sanitizeFileName('ok.txt'), 'ok.txt');
      });
    },
  );

  group('EncryptedMediaStore deletion -- RQ-MED-005 / RQ-MED-006 / DEC-MED-010', () {
    Future<String> addPhoto(String itemId) async {
      final src = source('p-$itemId.jpg', makeJpeg(_bigWidth, _bigHeight));
      return store.importFile(src.path, itemId: itemId, type: MediaType.photo);
    }

    test(
      'Given a photo, When deleted, Then file and thumbnail removed',
      () async {
        final key = await addPhoto(_itemId);

        await store.delete([key]);

        expect(paths.fileOf(key).existsSync(), isFalse);
        expect(paths.thumbnailOf(key).existsSync(), isFalse);
      },
    );

    test('Given a missing key, When deleted, Then it is ignored', () async {
      await store.delete([_missingKey]);
    });

    test('Given an item folder, When deleteItemFolder, Then removed', () async {
      final key = await addPhoto(_itemId);
      final other = await addPhoto(_otherItemId);

      await store.deleteItemFolder(_itemId);

      expect(paths.itemFolder(_itemId).existsSync(), isFalse);
      expect(paths.fileOf(other).existsSync(), isTrue);
      expect(paths.fileOf(key).existsSync(), isFalse);
    });

    test(
      'Given a missing folder, When deleteItemFolder, Then no error',
      () async {
        await store.deleteItemFolder(_itemId);
      },
    );

    test('Given temp files, When purgeTemp, Then folder is gone', () async {
      await store.tempDirectoryPath();
      File(p.join(paths.tempPath, 'x.txt')).writeAsStringSync('x');

      await store.purgeTemp();

      expect(Directory(paths.tempPath).existsSync(), isFalse);
    });

    test('Given no temp folder, When purgeTemp, Then no error', () async {
      await store.purgeTemp();
    });
  });

  group('EncryptedMediaStore.collectGarbage -- DEC-MED-010', () {
    test('Given no root, When collected, Then zero', () async {
      expect(await store.collectGarbage({}), 0);
    });

    test('Given unreferenced files, When collected, Then removed', () async {
      final kept = await store.importFile(
        (source('k.jpg', makeJpeg(_bigWidth, _bigHeight))).path,
        itemId: _itemId,
        type: MediaType.photo,
      );
      final orphanKey = await store.importBytes(
        Uint8List.fromList(_docBytes),
        itemId: _itemId,
        fileName: _docName,
        type: MediaType.document,
      );
      final orphanFolderKey = await store.importBytes(
        Uint8List.fromList(_docBytes),
        itemId: _otherItemId,
        fileName: _docName,
        type: MediaType.document,
      );

      final removed = await store.collectGarbage({kept});

      expect(removed, 2);
      expect(paths.fileOf(kept).existsSync(), isTrue);
      expect(paths.thumbnailOf(kept).existsSync(), isTrue);
      expect(paths.fileOf(orphanKey).existsSync(), isFalse);
      expect(paths.fileOf(orphanFolderKey).existsSync(), isFalse);
      expect(paths.itemFolder(_otherItemId).existsSync(), isFalse);
      expect(paths.itemFolder(_itemId).existsSync(), isTrue);
    });

    test(
      'Given an orphan photo, When collected, Then thumbnail counted too',
      () async {
        final key = await store.importFile(
          (source('o.jpg', makeJpeg(_bigWidth, _bigHeight))).path,
          itemId: _itemId,
          type: MediaType.photo,
        );

        expect(await store.collectGarbage({}), 2);
        expect(paths.fileOf(key).existsSync(), isFalse);
        expect(paths.thumbnailOf(key).existsSync(), isFalse);
      },
    );
  });
}
