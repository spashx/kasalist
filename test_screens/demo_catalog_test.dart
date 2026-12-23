// RQ-NFR-002 / RQ-NFR-003 / RQ-LNG-001
// Demo captures: the real app filled with 20 realistic items. Photos are CC0
// images of the Smithsonian Open Access collections (see
// test_screens/demo/CREDITS.md); names, prices and the other fields are
// written for this demo.
// Run: flutter test test_screens/demo_catalog_test.dart --update-goldens
// Generated with Claude Code

import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/core/router/app_routes.dart';
import 'package:flutins/core/router/router.dart';
import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/providers/device_auth_providers.dart';
import 'package:flutins/data/providers/media_providers.dart';
import 'package:flutins/data/repositories/item_repository_impl.dart';
import 'package:flutins/data/repositories/settings_repository_impl.dart';
import 'package:flutins/data/repositories/tag_repository_impl.dart';
import 'package:flutins/domain/entities/app_settings.dart';
import 'package:flutins/domain/entities/item.dart';
import 'package:flutins/domain/entities/item_condition.dart';
import 'package:flutins/domain/entities/media_attachment.dart';
import 'package:flutins/domain/entities/tag.dart';
import 'package:flutins/domain/services/device_authenticator.dart';
import 'package:flutins/domain/value_objects/money.dart';
import 'package:flutins/main.dart';

import '../test/helpers/fake_media_store.dart';
import 'screenshot_harness.dart';

class _NoAuth implements DeviceAuthenticator {
  @override
  Future<bool> isSupported() async => false;
  @override
  Future<bool> authenticate(String reason) async => true;
}

/// One demo item: photo index (1..21, see test_screens/demo/NN.jpg).
class _D {
  const _D(
    this.photo,
    this.name,
    this.category,
    this.room,
    this.priceEur, {
    this.valueEur,
    this.brand,
    this.model,
    this.serial,
    this.tags = const [],
    this.warranty,
    this.condition = ItemCondition.veryGood,
    this.extraPhoto,
  });
  final int photo;
  final String name;
  final String category;
  final String room;
  final double priceEur;
  final double? valueEur;
  final String? brand;
  final String? model;
  final String? serial;
  final List<String> tags;
  final DateTime? warranty;
  final ItemCondition condition;
  final int? extraPhoto;
}

final DateTime _today = DateTime.now();
DateTime _in(int days) => _today.add(Duration(days: days));

final List<_D> _catalog = [
  _D(
    8,
    'Fauteuil club en cuir camel',
    'Mobilier',
    'Salon',
    890,
    valueEur: 990,
    brand: 'Atelier Exemple',
    model: 'Club 1930',
    serial: 'FC-2024-0187',
    tags: ['mobilier', 'assurance'],
    warranty: _in(20),
    extraPhoto: 21,
  ),
  const _D(
    9,
    'Rocking-chair en bois courbé',
    'Mobilier',
    'Salon',
    420,
    tags: ['mobilier'],
  ),
  const _D(
    10,
    "Table d'appoint, plateau marbre",
    'Mobilier',
    'Salon',
    350,
    tags: ['mobilier'],
  ),
  const _D(
    11,
    'Commode en bois, 3 tiroirs',
    'Mobilier',
    'Chambre',
    680,
    tags: ['mobilier'],
  ),
  const _D(
    5,
    'Lampe à poser libellules',
    'Luminaires',
    'Bureau',
    1450,
    valueEur: 1800,
    tags: ['collection', 'assurance'],
  ),
  const _D(
    6,
    'Suspension en verre ambré',
    'Luminaires',
    'Entrée',
    540,
    tags: ['collection'],
  ),
  const _D(
    1,
    'Bague Art nouveau, perles',
    'Bijoux',
    'Coffre',
    1290,
    valueEur: 1500,
    serial: 'BJ-2019-0042',
    tags: ['bijoux', 'assurance'],
  ),
  const _D(
    13,
    'Appareil photo à soufflet',
    'Photo',
    'Bureau',
    480,
    valueEur: 650,
    serial: 'AP-1952-311',
    tags: ['collection', 'assurance'],
  ),
  const _D(
    2,
    'Broche pensée, diamants',
    'Bijoux',
    'Coffre',
    2100,
    valueEur: 2400,
    tags: ['bijoux', 'assurance'],
  ),
  const _D(
    4,
    'Bracelet nœud en or émaillé',
    'Bijoux',
    'Coffre',
    1650,
    tags: ['bijoux'],
  ),
  const _D(
    3,
    'Montre de gousset en or',
    'Bijoux',
    'Coffre',
    980,
    tags: ['bijoux'],
  ),
  const _D(15, 'Violon ancien', 'Musique', 'Bureau', 2300, tags: ['musique']),
  _D(
    16,
    'Cornet à pistons en laiton',
    'Musique',
    'Bureau',
    620,
    tags: ['musique'],
    warranty: _in(300),
  ),
  const _D(
    12,
    'Radio vintage en bois',
    'Audio',
    'Salon',
    180,
    tags: ['collection'],
  ),
  const _D(
    14,
    'Machine à écrire ancienne',
    'Collection',
    'Bureau',
    260,
    tags: ['collection'],
  ),
  const _D(
    19,
    'Pendule de cheminée dorée',
    'Décoration',
    'Salon',
    1900,
    tags: ['collection'],
  ),
  const _D(
    17,
    'Vase en verre bleu',
    'Décoration',
    'Entrée',
    95,
    tags: ['collection'],
  ),
  const _D(
    18,
    'Théière en porcelaine jaune',
    'Arts de la table',
    'Entrée',
    140,
    tags: ['collection'],
  ),
  const _D(
    7,
    'Lampe tempête en métal',
    'Luminaires',
    'Entrée',
    45,
    tags: ['collection'],
    condition: ItemCondition.good,
  ),
  _D(
    20,
    'Sac à main façon croco',
    'Maroquinerie',
    'Chambre',
    230,
    warranty: _in(-120),
  ),
];

Money _eur(double v) => Money((v * 100).round());

Future<(AppDatabase, FakeMediaStore)> _seed({
  required ListLayout layout,
  String language = 'fr',
}) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final db = AppDatabase(NativeDatabase.memory());
  final media = FakeMediaStore();
  await SettingsRepositoryImpl(db).save(
    AppSettings.defaults.copyWith(
      languageCode: language,
      listLayout: layout,
      ownerName: 'Camille Martin',
      lastBackupAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
  );
  final tagRepo = TagRepositoryImpl(db);
  const tagNames = ['mobilier', 'bijoux', 'musique', 'collection', 'assurance'];
  final tagIds = {for (final n in tagNames) n: 't-$n'};
  for (final n in tagNames) {
    await tagRepo.saveTag(Tag(id: tagIds[n]!, name: n));
  }
  Future<void> photo(String key, int n) async {
    media.files[key] = await File(
      'test_screens/demo/${n.toString().padLeft(2, '0')}.jpg',
    ).readAsBytes();
  }

  final repo = ItemRepositoryImpl(db);
  final now = DateTime.now().toUtc();
  var i = 0;
  for (final d in _catalog) {
    final id = 'demo-${i++}';
    await photo('$id/main.jpg', d.photo);
    final attachments = <MediaAttachment>[
      MediaAttachment(
        id: '$id-m',
        itemId: id,
        type: MediaType.photo,
        fileName: 'photo.jpg',
        storageKey: '$id/main.jpg',
        isMainPhoto: true,
        createdAt: now,
      ),
    ];
    if (d.extraPhoto != null) {
      await photo('$id/extra.jpg', d.extraPhoto!);
      attachments.add(
        MediaAttachment(
          id: '$id-x',
          itemId: id,
          type: MediaType.photo,
          fileName: 'detail.jpg',
          storageKey: '$id/extra.jpg',
          isMainPhoto: false,
          createdAt: now,
          sortOrder: 1,
        ),
      );
    }
    if (d.valueEur != null || d.serial != null) {
      attachments.add(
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
      );
    }
    await repo.saveItem(
      Item(
        id: id,
        name: d.name,
        category: d.category,
        acquisitionDate: DateTime.utc(2023 + i % 3, 1 + i % 12, 5 + i % 20),
        serialNumber: d.serial,
        tagIds: [for (final t in d.tags) tagIds[t]!],
        customProperties: const {},
        mediaAttachments: attachments,
        createdAt: now,
        updatedAt: now,
        brand: d.brand,
        model: d.model,
        purchasePrice: _eur(d.priceEur),
        replacementValue: d.valueEur == null ? null : _eur(d.valueEur!),
        room: d.room,
        condition: d.condition,
        warrantyEndDate: d.warranty?.toUtc(),
      ),
    );
  }
  return (db, media);
}

Future<void> _show(
  WidgetTester tester, {
  required String name,
  required Size size,
  ListLayout layout = ListLayout.list,
  String location = AppRoutes.home,
  String? tapItem,
}) async {
  setSurface(tester, size);
  FocusManager.instance.highlightStrategy = size == phoneSize
      ? FocusHighlightStrategy.alwaysTouch
      : FocusHighlightStrategy.alwaysTraditional;
  final env = await tester.runAsync(() => _seed(layout: layout));
  final (db, media) = env!;
  appRouter.go(AppRoutes.home);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        mediaStoreProvider.overrideWithValue(media),
        deviceAuthenticatorProvider.overrideWithValue(_NoAuth()),
      ],
      child: const FlutinsApp(),
    ),
  );
  await settle(tester);
  if (location != AppRoutes.home) {
    unawaited(appRouter.push(location));
    await settle(tester);
  }
  if (tapItem != null) {
    await tester.tap(find.byKey(ValueKey('item-tile-$tapItem')));
    await settle(tester);
  }
  await expectLater(
    find.byType(FlutinsApp),
    matchesGoldenFile('captures/demo_$name.png'),
  );
  await tester.pumpWidget(const SizedBox.shrink());
}

void main() {
  setUpAll(loadRealFonts);

  testWidgets(
    'demo list',
    (t) => _show(t, name: 'liste_telephone', size: phoneSize),
  );
  testWidgets(
    'demo grid',
    (t) => _show(
      t,
      name: 'grille_telephone',
      size: phoneSize,
      layout: ListLayout.grid,
    ),
  );
  testWidgets(
    'demo desktop',
    (t) => _show(
      t,
      name: 'bureau_deux_volets',
      size: desktopSize,
      tapItem: 'demo-7',
    ),
  );
  testWidgets(
    'demo detail',
    (t) => _show(
      t,
      name: 'fiche_telephone',
      size: phoneSize,
      location: AppRoutes.itemDetailOf('demo-6'),
    ),
  );
  testWidgets(
    'demo edit',
    (t) => _show(
      t,
      name: 'formulaire_telephone',
      size: phoneSize,
      location: AppRoutes.itemEditOf('demo-0'),
    ),
  );
}
