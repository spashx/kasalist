// RQ-SET-003 / RQ-SCR-005 / RQ-SCR-008 / DEC-DAT-013 / RQ-SCR-014 / DEC-SCR-014
// Unit tests for SettingsRepositoryImpl (encoding, decoding, persistence).
// Generated with Claude Code

import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/repositories/settings_repository_impl.dart';
import 'package:flutins/domain/entities/app_settings.dart';
import 'package:flutins/domain/value_objects/saved_search.dart';
import 'package:flutins/domain/value_objects/sort_option.dart';

import '../../helpers/test_database.dart';

const String _owner = 'Jane Doe';
const String _blank = '   ';
const String _unknownCode = 'XXX';
const String _address = '1 Main Street';
const int _backupMillis = 1700000000000;

final AppSettings _full = AppSettings(
  languageCode: SupportedLanguages.french,
  currencyCode: 'GBP',
  ownerName: _owner,
  ownerAddress: _address,
  insurerName: 'Insurer',
  policyNumber: 'P-1',
  sortOption: const SortOption(
    field: ItemSortField.purchasePrice,
    direction: SortDirection.descending,
  ),
  listLayout: ListLayout.grid,
  appLockEnabled: true,
  lastBackupAt: DateTime.fromMillisecondsSinceEpoch(_backupMillis, isUtc: true),
  // RQ-SCR-014 / DEC-SCR-014
  savedSearches: const [
    SavedSearch(name: 'Office', rooms: {'Office'}),
  ],
);

// RQ-SET-003 / RQ-SCR-005 / RQ-SCR-008
void main() {
  group('SettingsRepositoryImpl encode/decode -- RQ-SET-003', () {
    test('Given full settings, When encoded and decoded, Then equal', () {
      final decoded = SettingsRepositoryImpl.decode(
        SettingsRepositoryImpl.encode(_full),
      );
      expect(decoded, _full);
    });

    test('Given blank or null texts, When encoded, Then keys omitted', () {
      final encoded = SettingsRepositoryImpl.encode(
        const AppSettings(ownerName: _blank, languageCode: ''),
      );
      expect(encoded.containsKey(SettingsKeys.ownerName), isFalse);
      expect(encoded.containsKey(SettingsKeys.languageCode), isFalse);
      expect(encoded.containsKey(SettingsKeys.lastBackupAt), isFalse);
      // RQ-SCR-014 / DEC-SCR-014: no saved search, no row.
      expect(encoded.containsKey(SettingsKeys.savedSearches), isFalse);
      expect(encoded[SettingsKeys.currencyCode], 'EUR');
    });

    test('Given padded text, When encoded, Then it is trimmed', () {
      final encoded = SettingsRepositoryImpl.encode(
        const AppSettings(ownerName: '  $_owner '),
      );
      expect(encoded[SettingsKeys.ownerName], _owner);
    });

    test('Given unknown currency and language, Then defaults apply', () {
      final decoded = SettingsRepositoryImpl.decode({
        SettingsKeys.currencyCode: _unknownCode,
        SettingsKeys.languageCode: _unknownCode,
      });
      expect(decoded.currencyCode, SupportedCurrencies.defaultCode);
      expect(decoded.languageCode, isNull);
    });

    test('Given an empty map, When decoded, Then defaults', () {
      expect(SettingsRepositoryImpl.decode({}), AppSettings.defaults);
    });

    test('Given invalid sort and layout, When decoded, Then defaults', () {
      final decoded = SettingsRepositoryImpl.decode({
        SettingsKeys.sortField: _unknownCode,
        SettingsKeys.sortDirection: _unknownCode,
        SettingsKeys.listLayout: _unknownCode,
        SettingsKeys.lastBackupAt: 'not-a-number',
      });
      expect(decoded.sortOption, SortOption.defaultSort);
      expect(decoded.listLayout, ListLayout.list);
      expect(decoded.lastBackupAt, isNull);
    });
  });

  group('SettingsRepositoryImpl with database -- RQ-SET-003', () {
    late AppDatabase db;
    late SettingsRepositoryImpl repo;

    setUp(() {
      db = createTestDatabase();
      repo = SettingsRepositoryImpl(db);
    });

    tearDown(() => db.close());

    test('Given an empty database, When loaded, Then defaults', () async {
      expect(await repo.load(), AppSettings.defaults);
    });

    test('Given saved settings, When loaded, Then they are returned', () async {
      await repo.save(_full);
      expect(await repo.load(), _full);
    });

    test(
      'Given saved settings, When a value is removed, Then cleared',
      () async {
        await repo.save(_full);
        await repo.save(_full.copyWith(ownerName: null, lastBackupAt: null));

        final loaded = await repo.load();
        expect(loaded.ownerName, isNull);
        expect(loaded.lastBackupAt, isNull);
        expect(loaded.ownerAddress, _address);
      },
    );

    test('Given saved searches, When another setting is saved, Then the '
        'saved searches are kept -- RQ-SCR-014 / DEC-SCR-014', () async {
      await repo.save(_full);
      final current = await repo.load();
      await repo.save(current.copyWith(listLayout: ListLayout.list));

      expect((await repo.load()).savedSearches, _full.savedSearches);
    });

    test('Given a watcher, When saved, Then updates are emitted', () async {
      final emitted = <AppSettings>[];
      final sub = repo.watch().listen(emitted.add);
      await pumpEventQueue();
      await repo.save(_full);
      await pumpEventQueue();
      await sub.cancel();

      expect(emitted.first, AppSettings.defaults);
      expect(emitted.last, _full);
    });
  });
}
