// RQ-NFR-002 / RQ-LNG-001 / RQ-NFR-003
// Screenshot harness: renders the real application (real router, real
// in-memory database, sample data, real fonts) and writes PNG captures.
// Not part of the unit test suite: run with
//   flutter test test_screens --update-goldens
// Generated with Claude Code

import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/providers/device_auth_providers.dart';
import 'package:flutins/domain/services/device_authenticator.dart';
import 'package:flutins/data/providers/media_providers.dart';
import 'package:flutins/data/repositories/item_repository_impl.dart';
import 'package:flutins/data/repositories/settings_repository_impl.dart';
import 'package:flutins/data/repositories/tag_repository_impl.dart';
import 'package:flutins/domain/entities/app_settings.dart';
import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/entities/item_condition.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/entities/tag.dart';
import 'package:flutins/domain/value_objects/money.dart';

import '../test/helpers/fake_media_store.dart';

/// Phone and desktop surfaces used for captures.
const Size phoneSize = Size(412, 915);
const Size desktopSize = Size(1280, 800);

/// Loads Roboto and Material Icons from the Flutter SDK so that captures
/// show real glyphs instead of the test font boxes.
Future<void> loadRealFonts() async {
  // flutter_test draws elevation as solid black outlines; show real shadows.
  debugDisableShadows = false;
  final root = Platform.environment['FLUTTER_ROOT'] ?? '/opt/sdk/flutter';
  final dir = '$root/bin/cache/artifacts/material_fonts';
  Future<ByteData> bytes(String name) async =>
      ByteData.sublistView(await File('$dir/$name').readAsBytes());

  final roboto = FontLoader('Roboto')
    ..addFont(bytes('Roboto-Regular.ttf'))
    ..addFont(bytes('Roboto-Medium.ttf'))
    ..addFont(bytes('Roboto-Bold.ttf'));
  await roboto.load();
  // RQ-NFR-006: the bundled UI typeface.
  final manrope = FontLoader('Manrope');
  for (final weight in ['400', '500', '600', '700', '800']) {
    manrope.addFont(
      File('assets/fonts/Manrope-$weight.ttf')
          .readAsBytes()
          .then(ByteData.sublistView),
    );
  }
  await manrope.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(bytes('MaterialIcons-Regular.otf'));
  await icons.load();
}

/// Solid-colour JPEG with a darker band, standing in for a product photo.
Uint8List samplePhoto(int r, int g, int b) {
  final image = img.Image(width: 400, height: 300);
  img.fill(image, color: img.ColorRgb8(r, g, b));
  img.fillRect(
    image,
    x1: 0,
    y1: 200,
    x2: 400,
    y2: 300,
    color: img.ColorRgb8(r ~/ 2, g ~/ 2, b ~/ 2),
  );
  return Uint8List.fromList(img.encodeJpg(image));
}

/// Seeded environment shared by the capture tests.
class ScreenEnv {
  ScreenEnv._(this.db, this.media);

  final AppDatabase db;
  final FakeMediaStore media;

  List<Override> get overrides => [
    appDatabaseProvider.overrideWithValue(db),
    mediaStoreProvider.overrideWithValue(media),
    deviceAuthenticatorProvider.overrideWithValue(_NoDeviceAuth()),
  ];

  static Future<ScreenEnv> create({
    String languageCode = 'fr',
    bool withItems = true,
  }) async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final db = AppDatabase(NativeDatabase.memory());
    final media = FakeMediaStore();
    await SettingsRepositoryImpl(db).save(
      AppSettings.defaults.copyWith(
        languageCode: languageCode,
        ownerName: 'Camille Martin',
        insurerName: 'Assurances Exemple',
        policyNumber: 'HAB-2026-0042',
      ),
    );
    if (withItems) await _seed(db, media);
    return ScreenEnv._(db, media);
  }

  static Future<void> _seed(AppDatabase db, FakeMediaStore media) async {
    final tags = TagRepositoryImpl(db);
    const salon = Tag(id: 't-salon', name: 'salon');
    const hifi = Tag(id: 't-hifi', name: 'hi-fi');
    await tags.saveTag(salon);
    await tags.saveTag(hifi);

    final items = ItemRepositoryImpl(db);
    final now = DateTime.utc(2026, 12, 12);
    var n = 0;
    Future<void> add({
      required String name,
      required String category,
      required String room,
      required int priceCents,
      int? valueCents,
      required List<int> rgb,
      List<String> tagIds = const [],
      String? brand,
      String? model,
      String? serial,
      DateTime? warranty,
      bool withInvoice = false,
    }) async {
      final id = 'item-${n++}';
      final photoKey = '$id/main.jpg';
      media.files[photoKey] = samplePhoto(rgb[0], rgb[1], rgb[2]);
      final extraKey = '$id/extra.jpg';
      media.files[extraKey] = samplePhoto(rgb[2], rgb[0], rgb[1]);
      final attachments = <MediaAttachment>[
        MediaAttachment(
          id: '$id-m',
          itemId: id,
          type: MediaType.photo,
          fileName: 'photo.jpg',
          storageKey: photoKey,
          isMainPhoto: true,
          createdAt: now,
        ),
        MediaAttachment(
          id: '$id-x',
          itemId: id,
          type: MediaType.photo,
          fileName: 'detail.jpg',
          storageKey: extraKey,
          isMainPhoto: false,
          createdAt: now,
          sortOrder: 1,
        ),
        if (withInvoice)
          MediaAttachment(
            id: '$id-d',
            itemId: id,
            type: MediaType.document,
            fileName: 'facture-$id.pdf',
            storageKey: '$id/facture.pdf',
            isMainPhoto: false,
            createdAt: now,
            documentType: DocumentType.invoice,
          ),
      ];
      await items.saveItem(
        Item(
          id: id,
          name: name,
          category: category,
          acquisitionDate: DateTime.utc(2024, 3 + n, 10),
          serialNumber: serial,
          tagIds: tagIds,
          customProperties: const {},
          mediaAttachments: attachments,
          createdAt: now,
          updatedAt: now,
          brand: brand,
          model: model,
          purchasePrice: Money(priceCents),
          replacementValue: valueCents == null ? null : Money(valueCents),
          room: room,
          condition: ItemCondition.veryGood,
          warrantyEndDate: warranty,
        ),
      );
    }

    await add(
      name: 'Téléviseur OLED 55"',
      category: 'Électronique',
      room: 'Salon',
      priceCents: 149900,
      valueCents: 129900,
      rgb: [40, 70, 140],
      tagIds: [salon.id, hifi.id],
      brand: 'LG',
      model: 'OLED55C3',
      serial: 'SN-55C3-88421',
      warranty: DateTime.utc(2026, 12, 30),
      withInvoice: true,
    );
    await add(
      name: 'Canapé d\'angle',
      category: 'Mobilier',
      room: 'Salon',
      priceCents: 89000,
      rgb: [150, 110, 70],
      tagIds: [salon.id],
    );
    await add(
      name: 'Vélo électrique',
      category: 'Véhicules et vélos',
      room: 'Garage',
      priceCents: 219000,
      valueCents: 180000,
      rgb: [60, 140, 90],
      brand: 'Decathlon',
      warranty: DateTime.utc(2026, 6),
    );
    await add(
      name: 'Montre automatique',
      category: 'Bijoux et montres',
      room: 'Chambre',
      priceCents: 65000,
      rgb: [180, 160, 60],
    );
    await add(
      name: 'Enceintes bibliothèque',
      category: 'Électronique',
      room: 'Salon',
      priceCents: 45000,
      rgb: [90, 90, 100],
      tagIds: [hifi.id],
    );
  }
}

/// Sets the logical surface size for the current test.
void setSurface(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Lets asynchronous work (DB streams, image decoding) complete, then
/// settles animations.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  // No pumpAndSettle: a focused text field blinks forever.
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// No device authentication in captures (lock disabled anyway).
class _NoDeviceAuth implements DeviceAuthenticator {
  @override
  Future<bool> isSupported() async => false;

  @override
  Future<bool> authenticate(String reason) async => true;
}
