// RQ-SET-002 / RQ-SET-003 / RQ-SCR-005 / RQ-SCR-008 / DEC-DAT-013 / RQ-SCR-014 / DEC-SCR-014
// Unit tests for AppSettings defaults, copyWith and equality.
// Generated with Claude Code

import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/domain/entities/app_settings.dart';
import 'package:flutins/domain/value_objects/saved_search.dart';
import 'package:flutins/domain/value_objects/sort_option.dart';

const String _owner = 'Jane';
const String _usd = 'USD';

// RQ-SET-002 / RQ-SET-003 / RQ-SCR-005 / RQ-SCR-008
void main() {
  group('AppSettings defaults -- RQ-SET-003', () {
    test('Given defaults, When read, Then documented values apply', () {
      const s = AppSettings.defaults;
      expect(s.languageCode, isNull);
      expect(s.currencyCode, SupportedCurrencies.defaultCode);
      expect(s.ownerName, isNull);
      expect(s.ownerAddress, isNull);
      expect(s.insurerName, isNull);
      expect(s.policyNumber, isNull);
      expect(s.sortOption, SortOption.defaultSort);
      expect(s.listLayout, ListLayout.list);
      expect(s.appLockEnabled, isFalse);
      expect(s.lastBackupAt, isNull);
    });

    test('Given layout names, When fromName, Then known or null', () {
      expect(ListLayout.fromName('grid'), ListLayout.grid);
      expect(ListLayout.fromName('x'), isNull);
      expect(ListLayout.fromName(null), isNull);
    });
  });

  group('AppSettings.copyWith -- RQ-SET-002', () {
    final full = AppSettings(
      languageCode: SupportedLanguages.french,
      currencyCode: _usd,
      ownerName: _owner,
      ownerAddress: 'Street',
      insurerName: 'Insurer',
      policyNumber: 'P1',
      listLayout: ListLayout.grid,
      appLockEnabled: true,
      lastBackupAt: DateTime(2024),
    );

    test('Given settings, When fields omitted, Then all kept', () {
      expect(full.copyWith(), full);
      expect(full.copyWith().ownerName, _owner);
      expect(full.copyWith().lastBackupAt, DateTime(2024));
    });

    test('Given settings, When null passed, Then nullable fields cleared', () {
      final cleared = full.copyWith(
        languageCode: null,
        ownerName: null,
        ownerAddress: null,
        insurerName: null,
        policyNumber: null,
        lastBackupAt: null,
      );
      expect(cleared.languageCode, isNull);
      expect(cleared.ownerName, isNull);
      expect(cleared.ownerAddress, isNull);
      expect(cleared.insurerName, isNull);
      expect(cleared.policyNumber, isNull);
      expect(cleared.lastBackupAt, isNull);
      expect(cleared.currencyCode, _usd);
    });

    test('Given settings, When values replaced, Then they change', () {
      final next = full.copyWith(
        currencyCode: 'GBP',
        sortOption: const SortOption(
          field: ItemSortField.room,
          direction: SortDirection.descending,
        ),
        listLayout: ListLayout.list,
        appLockEnabled: false,
      );
      expect(next.currencyCode, 'GBP');
      expect(next.sortOption.field, ItemSortField.room);
      expect(next.listLayout, ListLayout.list);
      expect(next.appLockEnabled, isFalse);
    });
  });

  group('AppSettings equality -- RQ-SET-003', () {
    test('Given identical values, When compared, Then equal hashes', () {
      const a = AppSettings(ownerName: _owner);
      const b = AppSettings(ownerName: _owner);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('Given one different field, When compared, Then not equal', () {
      expect(
        const AppSettings(ownerName: _owner),
        isNot(const AppSettings(ownerName: 'Bob')),
      );
    });
  });

  group('AppSettings saved searches -- RQ-SCR-014 / DEC-SCR-014', () {
    const search = SavedSearch(name: 'Office', rooms: {'Office'});

    test('Given defaults, When copied with a saved search, Then only the '
        'saved searches change and equality compares them', () {
      const settings = AppSettings(ownerName: _owner);
      final next = settings.copyWith(savedSearches: const [search]);

      expect(AppSettings.defaults.savedSearches, isEmpty);
      expect(next.savedSearches, const [search]);
      expect(next.ownerName, _owner);
      expect(next, isNot(settings));
      expect(next, settings.copyWith(savedSearches: const [search]));
      expect(
        next.hashCode,
        settings.copyWith(savedSearches: const [search]).hashCode,
      );
    });
  });
}
