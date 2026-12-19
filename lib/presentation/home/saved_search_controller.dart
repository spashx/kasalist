// RQ-SCR-014 / DEC-SCR-014 / DEC-SCR-015 / DEC-SCR-016 / RQ-SET-003
// Saves, lists, applies and deletes named searches kept in the encrypted
// settings.
// Generated with Claude Code

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/providers/repository_providers.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/value_objects/saved_search.dart';
import 'inventory_filter.dart';
import 'inventory_filters_notifier.dart';
import 'search_notifier.dart';

part 'saved_search_controller.g.dart';

/// Saved search holding [query] and [filters] under the trimmed [name]
/// -- RQ-SCR-014 / DEC-SCR-014.
SavedSearch savedSearchOf(
  String name,
  String query,
  InventoryFilters filters,
) => SavedSearch(
  name: name.trim(),
  query: query,
  categories: filters.categories,
  rooms: filters.rooms,
  tagIds: filters.tagIds,
  dossierStatuses: filters.dossierStatuses,
);

/// Filters stored in [search], unchanged -- RQ-SCR-014 / DEC-SCR-016.
InventoryFilters filtersOf(SavedSearch search) => InventoryFilters(
  categories: search.categories,
  rooms: search.rooms,
  tagIds: search.tagIds,
  dossierStatuses: search.dossierStatuses,
);

/// [searches] with [search] replacing the entry of the same name key at its
/// position, or appended -- RQ-SCR-014 / DEC-SCR-015.
List<SavedSearch> upsertSavedSearch(
  List<SavedSearch> searches,
  SavedSearch search,
) {
  final index = searches.indexWhere((s) => s.key == search.key);
  if (index < 0) return [...searches, search];
  return [...searches]..[index] = search;
}

/// Saved searches listed on the main screen -- RQ-SCR-014 / DEC-SCR-017.
@riverpod
List<SavedSearch> savedSearches(Ref ref) =>
    ref.watch(appSettingsProvider).valueOrNull?.savedSearches ?? const [];

/// Saved search intents -- RQ-SCR-014 / DEC-SCR-014.
@riverpod
class SavedSearchController extends _$SavedSearchController {
  // RQ-SCR-014
  @override
  FutureOr<void> build() {}

  /// Loads the settings, applies [change] to the list and saves -- DEC-SCR-014.
  Future<void> _update(
    List<SavedSearch> Function(List<SavedSearch>) change,
  ) async {
    final repository = ref.read(settingsRepositoryProvider);
    final AppSettings current = await repository.load();
    await repository.save(
      current.copyWith(savedSearches: change(current.savedSearches)),
    );
  }

  /// Saves the current search text and filters under [name]; false (nothing
  /// stored) for a blank name -- RQ-SCR-014 / DEC-SCR-015.
  Future<bool> save(String name) async {
    if (name.trim().isEmpty) return false;
    final search = savedSearchOf(
      name,
      ref.read(searchNotifierProvider),
      ref.read(inventoryFiltersNotifierProvider),
    );
    await _update((list) => upsertSavedSearch(list, search));
    return true;
  }

  /// Applies the search text and filters of [search] -- RQ-SCR-014 /
  /// DEC-SCR-016.
  void apply(SavedSearch search) {
    ref.read(searchNotifierProvider.notifier).setQuery(search.query);
    ref
        .read(inventoryFiltersNotifierProvider.notifier)
        .replace(filtersOf(search));
  }

  /// Deletes the saved search named [name] -- RQ-SCR-014 / DEC-SCR-015.
  Future<void> delete(String name) {
    final key = SavedSearch.nameKey(name);
    return _update(
      (list) => [
        for (final s in list)
          if (s.key != key) s,
      ],
    );
  }
}
