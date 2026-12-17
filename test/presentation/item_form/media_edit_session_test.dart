// RQ-MED-006 / DEC-MED-010
// Unit tests for MediaEditSession (file bookkeeping while a form is open).
// Generated with Claude Code

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/presentation/item_form/media_edit_session.dart';

import '../../helpers/fake_media_store.dart';

const String _itemId = 'item-1';
const String _originalKept = '$_itemId/orig-kept.jpg';
const String _originalRemoved = '$_itemId/orig-removed.jpg';
const String _sourceOne = '/src/one.jpg';
const String _sourceTwo = '/src/two.jpg';

// RQ-MED-006
void main() {
  group('MediaEditSession -- RQ-MED-006 / DEC-MED-010', () {
    late FakeMediaStore store;
    late MediaEditSession session;

    setUp(() {
      store = FakeMediaStore();
      session = MediaEditSession(store);
      session.registerOriginal([_originalKept, _originalRemoved]);
      store.files[_originalKept] = Uint8List(1);
      store.files[_originalRemoved] = Uint8List(1);
    });

    Future<String> importOne(String source) =>
        session.importFile(source, itemId: _itemId, type: MediaType.photo);

    test(
      'Given originals and imports, When commit, Then unused deleted',
      () async {
        final keptImport = await importOne(_sourceOne);
        final droppedImport = await importOne(_sourceTwo);

        await session.commit([_originalKept, keptImport]);

        expect(store.deletedKeys.toSet(), {_originalRemoved, droppedImport});
        expect(store.files.keys.toSet(), {_originalKept, keptImport});
      },
    );

    test('Given a commit, When discard, Then nothing more deleted', () async {
      final imported = await importOne(_sourceOne);
      await session.commit([_originalKept, imported]);
      store.deletedKeys.clear();

      await session.discard();

      expect(store.deletedKeys, isEmpty);
      expect(store.files.containsKey(imported), isTrue);
    });

    test('Given imports, When discard, Then only imports deleted', () async {
      final first = await importOne(_sourceOne);
      final second = await importOne(_sourceTwo);

      await session.discard();

      expect(store.deletedKeys.toSet(), {first, second});
      expect(store.files.containsKey(_originalKept), isTrue);
      expect(store.files.containsKey(_originalRemoved), isTrue);
    });

    test('Given a discard, When discarded again, Then idempotent', () async {
      final imported = await importOne(_sourceOne);
      await session.discard();
      store.deletedKeys.clear();

      await session.discard();

      expect(store.deletedKeys, isEmpty);
      expect(store.files.containsKey(imported), isFalse);
    });
  });

  group('MediaEditSession late import -- RQ-MED-006 (D8)', () {
    test('Given a discarded session, When an import completes, Then the new '
        'key is deleted immediately (D8)', () async {
      final store = FakeMediaStore();
      final session = MediaEditSession(store);
      await session.discard();

      final key = await session.importFile(
        _sourceOne,
        itemId: _itemId,
        type: MediaType.photo,
      );

      expect(store.deletedKeys, contains(key));
      expect(store.files.containsKey(key), isFalse);
    });
  });
}
