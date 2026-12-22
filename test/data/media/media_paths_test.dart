// RQ-SEC-002 / RQ-SEC-004 / DEC-DAT-011 / DEC-DAT-012 / DEC-MED-007
// Unit tests for MediaPaths storage-key validation and path resolution.
// Generated with Claude Code

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:flutins/data/media/media_paths.dart';

const String _itemId = 'item-1';
const String _fileName = 'photo.jpg';
const String _validKey = '$_itemId/$_fileName';

// RQ-SEC-002 / RQ-SEC-004
void main() {
  group('MediaPaths key validation -- RQ-SEC-002 / DEC-DAT-011', () {
    test('Given item id and file, When buildKey, Then item/file', () {
      expect(MediaPaths.buildKey(_itemId, _fileName), _validKey);
    });

    const invalid = <String, String>{
      'parent segment': '../$_fileName',
      'parent in file': '$_itemId/..',
      'dot segment': './$_fileName',
      'empty item': '/$_fileName',
      'empty file': '$_itemId/',
      'empty key': '',
      'backslash': '$_itemId\\$_fileName',
      'three segments': '$_itemId/sub/$_fileName',
      'absolute': '/etc/passwd',
      'single segment': _itemId,
      'drive colon': 'C:/$_fileName',
    };
    invalid.forEach((label, key) {
      test('Given $label, When validateKey, Then exception', () {
        expect(
          () => MediaPaths.validateKey(key),
          throwsA(isA<InvalidStorageKeyException>()),
        );
      });
    });

    test('Given an unsafe file name, When buildKey, Then exception', () {
      expect(
        () => MediaPaths.buildKey(_itemId, '..'),
        throwsA(isA<InvalidStorageKeyException>()),
      );
    });

    test('Given a valid key, When validateKey, Then no exception', () {
      expect(() => MediaPaths.validateKey(_validKey), returnsNormally);
    });

    test('Given an exception, When printed, Then it names the key', () {
      expect(const InvalidStorageKeyException('x').toString(), contains('"x"'));
    });
  });

  group('MediaPaths.itemIdOf -- RQ-SEC-002', () {
    test('Given a valid key, When itemIdOf, Then the first segment', () {
      expect(MediaPaths.itemIdOf(_validKey), _itemId);
    });

    test('Given an invalid key, When itemIdOf, Then exception', () {
      expect(
        () => MediaPaths.itemIdOf('../x'),
        throwsA(isA<InvalidStorageKeyException>()),
      );
    });
  });

  group('MediaPaths.isLegacyAbsolutePath -- DEC-DAT-012', () {
    test('Given a posix absolute path, Then true', () {
      expect(MediaPaths.isLegacyAbsolutePath('/data/app/a.jpg'), isTrue);
    });

    test('Given a windows absolute path, Then true', () {
      expect(MediaPaths.isLegacyAbsolutePath(r'C:\Users\me\a.jpg'), isTrue);
    });

    test('Given a relative storage key, Then false', () {
      expect(MediaPaths.isLegacyAbsolutePath(_validKey), isFalse);
    });
  });

  group('MediaPaths file resolution -- RQ-SEC-002 / DEC-MED-007', () {
    late Directory tmp;
    late MediaPaths paths;

    setUp(() {
      tmp = Directory.systemTemp.createTempSync('flutins_test_');
      paths = MediaPaths(
        rootPath: p.join(tmp.path, MediaPaths.mediaFolderName),
        tempPath: p.join(tmp.path, MediaPaths.tempFolderName),
      );
    });

    tearDown(() => tmp.deleteSync(recursive: true));

    test('Given a key, When fileOf, Then it is under the root', () {
      final file = paths.fileOf(_validKey);
      expect(file.path, p.join(paths.rootPath, _itemId, _fileName));
    });

    test('Given a key, When thumbnailOf, Then it has the suffix', () {
      expect(
        paths.thumbnailOf(_validKey).path,
        '${paths.fileOf(_validKey).path}${MediaPaths.thumbnailSuffix}',
      );
    });

    test('Given an invalid key, When fileOf, Then exception', () {
      expect(
        () => paths.fileOf('../x'),
        throwsA(isA<InvalidStorageKeyException>()),
      );
    });

    test('Given an item id, When itemFolder, Then it is under root', () {
      expect(paths.itemFolder(_itemId).path, p.join(paths.rootPath, _itemId));
    });

    test('Given a file, When keyOf of fileOf, Then round trip', () {
      expect(paths.keyOf(paths.fileOf(_validKey)), _validKey);
    });

    test('Given a deeper or shallower file, When keyOf, Then null', () {
      expect(paths.keyOf(File(p.join(paths.rootPath, 'a.jpg'))), isNull);
      expect(paths.keyOf(File(p.join(paths.rootPath, 'a', 'b', 'c'))), isNull);
    });
  });
}
