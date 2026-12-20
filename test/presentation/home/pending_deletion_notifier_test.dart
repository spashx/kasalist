// RQ-OBJ-022 / DEC-OBJ-012
// Unit tests of the deferred (undoable) item deletion.
// Generated with Claude Code

import 'package:flutins/data/providers/media_providers.dart';
import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/repositories/item_repository.dart';
import 'package:flutins/domain/usecases/delete_items_use_case.dart';
import 'package:flutins/presentation/home/pending_deletion_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_media_store.dart';

const String _camera = 'camera';
const String _lamp = 'lamp';
const String _sofa = 'sofa';

/// Shorter than the undo delay, to check that nothing happens too early.
const Duration _almost = Duration(seconds: 4);

// RQ-OBJ-022 / DEC-OBJ-012
class _FakeItemRepository implements ItemRepository {
  final List<List<String>> deleted = [];

  /// When set, [deleteItems] throws it (storage failure) -- RQ-OBJ-022 / DEC-OBJ-012.
  Object? failure;

  // RQ-OBJ-022 / DEC-OBJ-012
  @override
  Future<void> deleteItems(List<String> ids) async {
    final error = failure;
    if (error != null) throw error;
    deleted.add(ids);
  }

  // RQ-OBJ-022
  @override
  Stream<List<Item>> watchItems() => throw UnimplementedError();

  // RQ-OBJ-022
  @override
  Stream<Item?> watchItem(String id) => throw UnimplementedError();

  // RQ-OBJ-022
  @override
  Future<Item?> getItemById(String id) => throw UnimplementedError();

  // RQ-OBJ-022
  @override
  Future<void> saveItem(Item item) => throw UnimplementedError();
}

// RQ-OBJ-022 / DEC-OBJ-012
void main() {
  late _FakeItemRepository repo;
  late FakeMediaStore media;
  late ProviderContainer container;

  // Built inside each testWidgets body so that the timers run on the fake
  // clock driven by tester.pump.
  PendingDeletionNotifier start() {
    repo = _FakeItemRepository();
    media = FakeMediaStore();
    container = ProviderContainer(
      overrides: [
        deleteItemsUseCaseProvider.overrideWithValue(
          DeleteItemsUseCase(repo, media),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container.read(pendingDeletionNotifierProvider.notifier);
  }

  Set<String> pending() => container.read(pendingDeletionNotifierProvider);

  group('PendingDeletionNotifier -- RQ-OBJ-022 / DEC-OBJ-012', () {
    test('Given the undo delay, When read, Then it is 5 seconds', () {
      expect(deletionUndoDelay, const Duration(seconds: 5));
    });

    testWidgets('Given "Lamp" scheduled for deletion, When the delay '
        'elapses without Undo, Then it and its media are deleted and it is '
        'no longer pending', (tester) async {
      final notifier = start();

      final deletion = notifier.schedule(const [_lamp]);
      expect(deletion.itemIds, [_lamp]);
      expect(pending(), {_lamp});

      await tester.pump(_almost);
      expect(repo.deleted, isEmpty);

      await tester.pump(deletionUndoDelay - _almost);
      expect(repo.deleted, [
        [_lamp],
      ]);
      expect(media.deletedItemFolders, [_lamp]);
      expect(pending(), isEmpty);
    });

    testWidgets('Given "Camera" scheduled for deletion, When Undo is called '
        'within the delay, Then it is no longer pending and never deleted', (
      tester,
    ) async {
      final notifier = start();
      final deletion = notifier.schedule(const [_camera]);

      await tester.pump(_almost);
      expect(notifier.undo(deletion), isTrue);
      expect(pending(), isEmpty);

      await tester.pump(deletionUndoDelay);
      expect(repo.deleted, isEmpty);
      expect(media.deletedItemFolders, isEmpty);
    });

    testWidgets('Given a deletion already committed, When Undo is called, '
        'Then it reports false and changes nothing', (tester) async {
      final notifier = start();
      final deletion = notifier.schedule(const [_lamp]);
      await tester.pump(deletionUndoDelay);

      expect(notifier.undo(deletion), isFalse);
      expect(repo.deleted, hasLength(1));
    });

    testWidgets('Given two batches, When the first is undone, Then the second '
        'is still deleted on time', (tester) async {
      final notifier = start();
      final first = notifier.schedule(const [_camera]);
      notifier.schedule(const [_lamp, _sofa]);
      expect(pending(), {_camera, _lamp, _sofa});

      notifier.undo(first);
      expect(pending(), {_lamp, _sofa});

      await tester.pump(deletionUndoDelay);
      expect(repo.deleted, [
        [_lamp, _sofa],
      ]);
    });

    testWidgets('Given a pending deletion, When the container is disposed '
        '(application closed), Then nothing is deleted', (tester) async {
      final notifier = start();
      notifier.schedule(const [_lamp]);

      container.dispose();
      await tester.pump(deletionUndoDelay);

      expect(repo.deleted, isEmpty);
    });

    // RQ-OBJ-022 / DEC-OBJ-012: a failed deferred delete must not escape the
    // timer callback (testWidgets fails on an uncaught async error).
    testWidgets('Given "Lamp" scheduled for deletion and a failing storage, '
        'When the delay elapses, Then no error escapes, "Lamp" is no longer '
        'pending and the failure is reported with its item count', (
      tester,
    ) async {
      final notifier = start();
      repo.failure = StateError('disk full');
      final reported = <int>[];
      final subscription = notifier.failures.listen(reported.add);
      addTearDown(subscription.cancel);

      notifier.schedule(const [_lamp, _sofa]);
      await tester.pump(deletionUndoDelay);
      await tester.pump();

      expect(repo.deleted, isEmpty);
      expect(pending(), isEmpty);
      expect(reported, [2]);
    });

    // RQ-OBJ-022 / DEC-OBJ-012
    testWidgets('Given a successful deferred deletion, When the delay elapses, '
        'Then no failure is reported', (tester) async {
      final notifier = start();
      final reported = <int>[];
      final subscription = notifier.failures.listen(reported.add);
      addTearDown(subscription.cancel);

      notifier.schedule(const [_lamp]);
      await tester.pump(deletionUndoDelay);
      await tester.pump();

      expect(reported, isEmpty);
    });
  });
}
