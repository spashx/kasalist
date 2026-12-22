// RQ-SCR-014 / DEC-SCR-014 / DEC-SCR-015 / DEC-SCR-016 / RQ-SCR-013 / DEC-SCR-013 / RQ-SET-003
// Unit tests of the saved search controller and the filter notifier against
// the in-memory encrypted-settings database.
// Generated with Claude Code

import 'package:flutins/data/database/app_database.dart';
import 'package:flutins/data/providers/database_providers.dart';
import 'package:flutins/data/providers/repository_providers.dart';
import 'package:flutins/domain/dossier/dossier_status_filter.dart';
import 'package:flutins/domain/value_objects/saved_search.dart';
import 'package:flutins/presentation/home/inventory_filter.dart';
import 'package:flutins/presentation/home/inventory_filters_notifier.dart';
import 'package:flutins/presentation/home/saved_search_controller.dart';
import 'package:flutins/presentation/home/search_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_database.dart';

const String _name = 'Office electronics';
const String _query = 'sony';
const String _office = 'Office';

// RQ-SCR-014 / DEC-SCR-014 / DEC-SCR-015 / DEC-SCR-016
void main() {
  late AppDatabase db;
  late ProviderContainer container;

  ProviderContainer newContainer() =>
      ProviderContainer(overrides: [appDatabaseProvider.overrideWithValue(db)]);

  setUp(() {
    db = createTestDatabase();
    container = newContainer();
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  SavedSearchController controller() =>
      container.read(savedSearchControllerProvider.notifier);

  Future<List<SavedSearch>> stored() async =>
      (await container.read(settingsRepositoryProvider).load()).savedSearches;

  void composeView() {
    container.read(searchNotifierProvider.notifier).setQuery(_query);
    container.read(inventoryFiltersNotifierProvider.notifier)
      ..setRooms({_office})
      ..setDossierStatuses({DossierStatusFilter.warranty});
  }

  group('InventoryFiltersNotifier -- RQ-SCR-013 / DEC-SCR-013', () {
    test('Given no filter, When dossier statuses are set then the filters '
        'replaced, Then the state follows each call', () {
      final notifier = container.read(
        inventoryFiltersNotifierProvider.notifier,
      );
      notifier.setDossierStatuses({DossierStatusFilter.incomplete});
      expect(container.read(inventoryFiltersNotifierProvider).dossierStatuses, {
        DossierStatusFilter.incomplete,
      });
      notifier.replace(const InventoryFilters(rooms: {_office}));
      final state = container.read(inventoryFiltersNotifierProvider);
      expect(state.rooms, {_office});
      expect(state.dossierStatuses, isEmpty);
    });
  });

  group('SavedSearchController -- RQ-SCR-014 / DEC-SCR-014', () {
    test('Given the search "sony" and the room filter "Office", When saved '
        'as "Office electronics", the view cleared and the saved search '
        'applied, Then the search and the filters are restored', () async {
      composeView();
      expect(await controller().save(_name), isTrue);
      container.read(searchNotifierProvider.notifier).clear();
      container.read(inventoryFiltersNotifierProvider.notifier).clear();

      controller().apply((await stored()).single);

      expect(container.read(searchNotifierProvider), _query);
      final filters = container.read(inventoryFiltersNotifierProvider);
      expect(filters.rooms, {_office});
      expect(filters.dossierStatuses, {DossierStatusFilter.warranty});
    });

    test('Given a saved search, When the application restarts, Then it is '
        'still listed (RQ-SET-003)', () async {
      composeView();
      await controller().save(_name);
      container.dispose();
      container = newContainer();

      final sub = container.listen(savedSearchesProvider, (_, _) {});
      await container.read(appSettingsProvider.future);
      expect(sub.read().map((s) => s.name), [_name]);
      sub.close();
    });

    test('Given a saved search, When it is deleted, Then it is no longer '
        'listed', () async {
      composeView();
      await controller().save(_name);
      await controller().save('Other');
      await controller().delete(_name);
      expect((await stored()).map((s) => s.name), ['Other']);
    });

    test('Given "Office electronics" saved, When another view is saved as '
        '" office ELECTRONICS ", Then it replaces the first at the same '
        'position (DEC-SCR-015)', () async {
      composeView();
      await controller().save(_name);
      await controller().save('Kitchen');
      container.read(searchNotifierProvider.notifier).setQuery('tv');
      await controller().save(' office ELECTRONICS ');

      final list = await stored();
      expect(list.map((s) => s.name), ['office ELECTRONICS', 'Kitchen']);
      expect(list.first.query, 'tv');
    });

    test('Given a blank name, When saved, Then it is refused and nothing is '
        'stored (DEC-SCR-015)', () async {
      composeView();
      expect(await controller().save('   '), isFalse);
      expect(await stored(), isEmpty);
    });

    test('Given a saved search on a deleted tag, When applied, Then the '
        'stored tag id is applied unchanged (DEC-SCR-016)', () {
      controller().apply(
        const SavedSearch(name: _name, tagIds: {'deleted-tag'}),
      );
      expect(container.read(inventoryFiltersNotifierProvider).tagIds, {
        'deleted-tag',
      });
      expect(container.read(searchNotifierProvider), isEmpty);
    });
  });

  group('saved search mapping -- RQ-SCR-014 / DEC-SCR-014', () {
    test('Given a query and filters, When mapped to a saved search and back, '
        'Then the same filters are returned', () {
      const filters = InventoryFilters(
        categories: {'Electronics'},
        rooms: {_office},
        tagIds: {'t1'},
        dossierStatuses: {DossierStatusFilter.notJustified},
      );
      final search = savedSearchOf(' $_name ', _query, filters);
      expect(search.name, _name);
      expect(search.query, _query);
      final back = filtersOf(search);
      expect(back.categories, filters.categories);
      expect(back.rooms, filters.rooms);
      expect(back.tagIds, filters.tagIds);
      expect(back.dossierStatuses, filters.dossierStatuses);
    });

    test('Given a list, When a search with a new name is upserted, Then it is '
        'appended', () {
      const first = SavedSearch(name: 'A');
      const second = SavedSearch(name: 'B');
      expect(upsertSavedSearch(const [first], second), [first, second]);
    });
  });
}
