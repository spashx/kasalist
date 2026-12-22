// RQ-MED-013 / RQ-MED-014 / RQ-MED-007 / DEC-MED-016
// Unit tests of the import of external (shared or dropped) files by the item
// form controller.
// Generated with Claude Code

import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/providers/media_providers.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/services/media_store.dart';
import 'package:flutins/domain/value_objects/external_file_batch.dart';
import 'package:flutins/presentation/item_form/item_form_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_media_store.dart';
import '../../helpers/test_database.dart';

/// Store rejecting every photo whose path contains "broken" -- RQ-MED-007.
class _RejectingStore extends FakeMediaStore {
  static const String brokenMarker = 'broken';

  // RQ-MED-007
  @override
  Future<String> importFile(
    String sourcePath, {
    required String itemId,
    required MediaType type,
  }) async {
    if (sourcePath.contains(brokenMarker)) {
      throw const UnsupportedPhotoException();
    }
    return super.importFile(sourcePath, itemId: itemId, type: type);
  }
}

// RQ-MED-013 / RQ-MED-014 / RQ-MED-007 / DEC-MED-016
void main() {
  late AppDatabase db;
  late _RejectingStore store;
  late ProviderContainer container;

  Future<ItemFormController> open() async {
    final provider = itemFormControllerProvider();
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    return container.read(provider.notifier);
  }

  List<MediaAttachment> media() => container
      .read(itemFormControllerProvider())
      .requireValue
      .mediaAttachments;

  setUp(() {
    db = createTestDatabase();
    store = _RejectingStore();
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

  test('Given a new draft without main photo, When two images and a PDF are '
      'attached, Then the first image is the main photo, the second an '
      'additional photo and the PDF a document of type other', () async {
    final n = await open();

    await n.attachExternalFiles(
      const ExternalFileBatch(
        photoPaths: ['/in/front.jpg', '/in/back.png'],
        documentPaths: ['/in/invoice.pdf'],
      ),
    );

    final photos = media().where((m) => m.type == MediaType.photo).toList();
    final docs = media().where((m) => m.type == MediaType.document).toList();
    expect(photos.map((p) => (p.fileName, p.isMainPhoto)), [
      ('front.jpg', true),
      ('back.png', false),
    ]);
    expect(docs.single.fileName, 'invoice.pdf');
    expect(docs.single.documentType, DocumentType.defaultType);
    expect(store.files, hasLength(3));
  });

  test('Given a draft with a main photo, When an image is attached, Then it '
      'is added as an additional photo', () async {
    final n = await open();
    await n.attachExternalFiles(
      const ExternalFileBatch(photoPaths: ['/in/main.jpg'], documentPaths: []),
    );

    await n.attachExternalFiles(
      const ExternalFileBatch(photoPaths: ['/in/extra.jpg'], documentPaths: []),
    );

    final mains = media().where((m) => m.isMainPhoto).map((m) => m.fileName);
    expect(mains, ['main.jpg']);
    expect(media(), hasLength(2));
  });

  test(
    'Given an undecodable image among the files, When attached, Then the '
    'other files are attached and the rejection is rethrown (RQ-MED-007)',
    () async {
      final n = await open();

      await expectLater(
        n.attachExternalFiles(
          const ExternalFileBatch(
            photoPaths: ['/in/broken.jpg', '/in/ok.jpg'],
            documentPaths: ['/in/invoice.pdf'],
          ),
        ),
        throwsA(isA<UnsupportedPhotoException>()),
      );

      expect(media().map((m) => m.fileName), ['ok.jpg', 'invoice.pdf']);
      expect(media().first.isMainPhoto, isTrue);
    },
  );
}
