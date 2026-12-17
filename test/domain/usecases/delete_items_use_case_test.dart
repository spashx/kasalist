// RQ-OBJ-010 / RQ-MED-005 / DEC-MED-010
// Unit tests for DeleteItemsUseCase (rows first, then media folders).
// Generated with Claude Code

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/repositories/item_repository.dart';
import 'package:flutins/domain/usecases/delete_items_use_case.dart';

import '../../helpers/fake_media_store.dart';

const String _idOne = 'item-1';
const String _idTwo = 'item-2';
const String _fileOne = '$_idOne/a.jpg';
const String _fileTwo = '$_idTwo/b.jpg';

// RQ-OBJ-010 / RQ-MED-005
class _FakeItemRepository implements ItemRepository {
  final List<List<String>> deleteCalls = [];
  final List<String> log = [];

  // RQ-OBJ-010 / RQ-MED-005
  @override
  Future<void> deleteItems(List<String> ids) async {
    deleteCalls.add(ids);
    log.add('rows');
  }

  // RQ-OBJ-010 / RQ-MED-005
  @override
  Stream<List<Item>> watchItems() => throw UnimplementedError();

  // RQ-OBJ-010 / RQ-MED-005
  @override
  Stream<Item?> watchItem(String id) => throw UnimplementedError();

  // RQ-OBJ-010 / RQ-MED-005
  @override
  Future<Item?> getItemById(String id) => throw UnimplementedError();

  // RQ-OBJ-010 / RQ-MED-005
  @override
  Future<void> saveItem(Item item) => throw UnimplementedError();
}

// RQ-OBJ-010 / RQ-MED-005
void main() {
  group('DeleteItemsUseCase -- RQ-OBJ-010 / RQ-MED-005 / DEC-MED-010', () {
    late _FakeItemRepository repo;
    late FakeMediaStore media;
    late DeleteItemsUseCase useCase;

    setUp(() {
      repo = _FakeItemRepository();
      media = FakeMediaStore();
      useCase = DeleteItemsUseCase(repo, media);
    });

    test(
      'Given two items with files, When deleted, Then rows then folders go',
      () async {
        media.files[_fileOne] = Uint8List(1);
        media.files[_fileTwo] = Uint8List(1);

        await useCase([_idOne, _idTwo]);

        expect(repo.deleteCalls, [
          [_idOne, _idTwo],
        ]);
        expect(media.deletedItemFolders, [_idOne, _idTwo]);
        expect(media.files, isEmpty);
      },
    );

    test('Given an empty list, When called, Then nothing happens', () async {
      await useCase(const []);

      expect(repo.deleteCalls, isEmpty);
      expect(media.deletedItemFolders, isEmpty);
    });
  });
}
