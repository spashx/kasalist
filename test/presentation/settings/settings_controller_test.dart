// RQ-SET-001 / RQ-SET-002 / RQ-LNG-001 / DEC-DAT-013
// Unit tests of SettingsController against the in-memory database.
// Generated with Claude Code

import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/presentation/settings/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_database.dart';

// RQ-SET-001 / RQ-SET-002 / RQ-LNG-001
void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = createTestDatabase();
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  group('RQ-SET-002 SettingsController', () {
    test('Given defaults, When setCurrency, Then currency persisted', () async {
      await container
          .read(settingsControllerProvider.notifier)
          .setCurrency('USD');
      final s = await container.read(settingsRepositoryProvider).load();
      expect(s.currencyCode, 'USD');
    });

    test(
      'Given owner fields, When set with padding, Then trimmed and stored',
      () async {
        final c = container.read(settingsControllerProvider.notifier);
        await c.setOwnerName('  Jane Doe ');
        await c.setOwnerAddress('1 rue X\n75000 Paris');
        await c.setInsurerName('Acme');
        await c.setPolicyNumber('P-42');
        final s = await container.read(settingsRepositoryProvider).load();
        expect(s.ownerName, 'Jane Doe');
        expect(s.ownerAddress, '1 rue X\n75000 Paris');
        expect(s.insurerName, 'Acme');
        expect(s.policyNumber, 'P-42');
      },
    );

    test(
      'Given stored owner name, When set with blank text, Then null',
      () async {
        final c = container.read(settingsControllerProvider.notifier);
        await c.setOwnerName('Jane');
        await c.setOwnerName('   ');
        final s = await container.read(settingsRepositoryProvider).load();
        expect(s.ownerName, isNull);
      },
    );
  });

  group('RQ-LNG-001 SettingsController language', () {
    test('Given French, When setLanguage(null), Then system default', () async {
      final c = container.read(settingsControllerProvider.notifier);
      await c.setLanguage('fr');
      expect(
        (await container.read(settingsRepositoryProvider).load()).languageCode,
        'fr',
      );
      await c.setLanguage(null);
      expect(
        (await container.read(settingsRepositoryProvider).load()).languageCode,
        isNull,
      );
    });
  });
}
