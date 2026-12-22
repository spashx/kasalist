// RQ-INV-001 / RQ-INV-002 / DEC-INV-003 / RQ-MED-006 / DEC-MED-010
// Unit tests of the inventory-mode behaviour of the item form controller:
// room pre-fill and in-place reset of the next draft.
// Generated with Claude Code

import 'dart:async';

import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/providers/media_providers.dart';
import 'package:flutins/data/repositories/item_repository_impl.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/value_objects/external_file_batch.dart';
import 'package:flutins/presentation/item_form/item_form_controller.dart';
import 'package:flutins/presentation/item_form/media_edit_session.dart';
import 'package:flutins/presentation/item_form/services/media_picker_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_media_store.dart';
import '../../helpers/test_database.dart';

const String _kitchen = 'Kitchen';

/// Media store whose imports wait for [release] -- RQ-INV-002 / RQ-MED-006.
class _GatedMediaStore extends FakeMediaStore {
  final Completer<void> _gate = Completer<void>();

  /// Lets the waiting imports finish -- RQ-INV-002 / RQ-MED-006.
  void release() => _gate.complete();

  // RQ-INV-002 / RQ-MED-006
  @override
  Future<String> importFile(
    String sourcePath, {
    required String itemId,
    required MediaType type,
  }) async {
    await _gate.future;
    return super.importFile(sourcePath, itemId: itemId, type: type);
  }
}

// RQ-INV-001 / RQ-INV-002 / DEC-INV-003
void main() {
  late AppDatabase db;
  late FakeMediaStore store;
  late ProviderContainer container;
  final provider = itemFormControllerProvider(initialRoom: _kitchen);

  Future<ItemFormController> open() async {
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    return container.read(provider.notifier);
  }

  ItemFormState current() => container.read(provider).requireValue;

  setUp(() {
    db = createTestDatabase();
    store = FakeMediaStore();
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        mediaStoreProvider.overrideWithValue(store),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  group('RQ-INV-001 -- room pre-fill', () {
    test('Given an initial room "Kitchen", When the create form opens, Then '
        'the draft room is "Kitchen" and the form is not dirty', () async {
      final n = await open();
      expect(current().room, _kitchen);
      expect(n.isDirty, isFalse);
    });

    test('Given no initial room, When the create form opens, Then the room is '
        'empty (normal creation unchanged)', () async {
      final normal = itemFormControllerProvider();
      container.listen(normal, (_, _) {});
      final state = await container.read(normal.future);
      expect(state.room, isNull);
    });
  });

  group('RQ-INV-002 -- startNextDraft', () {
    test('Given a saved draft "Kettle" of "Kitchen", When the next draft '
        'starts, Then it has a new id, the room "Kitchen", no name and is not '
        'dirty', () async {
      final n = await open();
      n.setName('Kettle');
      final saved = await n.save();
      expect(saved, isA<ItemSaveSuccess>());
      final savedId = current().id;

      n.startNextDraft();

      expect(current().id, isNot(savedId));
      expect(current().room, _kitchen);
      expect(current().name, isEmpty);
      expect(n.isDirty, isFalse);
      final stored = await ItemRepositoryImpl(db).getItemById(savedId);
      expect(stored!.room, _kitchen);
    });

    test('Given the next draft with an imported photo, When the form is '
        'disposed without saving, Then the photo file is deleted '
        '(RQ-MED-006 on the new media session)', () async {
      final n = await open();
      n.setName('Kettle');
      await n.save();
      n.startNextDraft();
      final photo = await n.importPickedMedia(
        const PickedFile(filePath: '/tmp/toaster.jpg', fileName: 'toaster.jpg'),
        MediaType.photo,
        isMainPhoto: true,
      );

      container.dispose();
      await Future<void>.delayed(Duration.zero);

      expect(store.deletedKeys, contains(photo.storageKey));
      container = ProviderContainer();
    });

    // RQ-INV-002 / RQ-MED-006 / DEC-INV-003 / DEC-MED-010 (TASK-NFR-015)
    test('Given a photo import still running, When "Save and next" starts the '
        'next draft, Then the imported file is deleted, the import reports '
        'its discard and the next draft has no photo', () async {
      final gated = _GatedMediaStore();
      container.dispose();
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          mediaStoreProvider.overrideWithValue(gated),
        ],
      );
      final n = await open();
      n.setName('Kettle');
      final running = n.importPickedMedia(
        const PickedFile(filePath: '/tmp/kettle.jpg', fileName: 'kettle.jpg'),
        MediaType.photo,
        isMainPhoto: true,
      );
      await n.save();
      n.startNextDraft();

      gated.release();
      await expectLater(
        running,
        throwsA(isA<MediaImportDiscardedException>()),
      );
      expect(gated.files, isEmpty);
      expect(gated.deletedKeys, hasLength(1));
      expect(current().mediaAttachments, isEmpty);
    });

    // RQ-INV-002 / RQ-MED-013 / RQ-MED-006 / DEC-INV-003 (TASK-NFR-015)
    test('Given shared files still being attached, When the next draft '
        'starts, Then no file is attached to the next draft and none is left '
        'stored', () async {
      final gated = _GatedMediaStore();
      container.dispose();
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          mediaStoreProvider.overrideWithValue(gated),
        ],
      );
      final n = await open();
      n.setName('Kettle');
      final running = n.attachExternalFiles(
        const ExternalFileBatch(
          photoPaths: ['/in/a.jpg', '/in/b.jpg'],
          documentPaths: ['/in/c.pdf'],
        ),
      );
      await n.save();
      n.startNextDraft();

      gated.release();
      await expectLater(
        running,
        throwsA(isA<MediaImportDiscardedException>()),
      );
      expect(gated.files, isEmpty);
      expect(current().mediaAttachments, isEmpty);
    });
  });
}
