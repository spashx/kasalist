// RQ-OBJ-007 / RQ-SCR-002 / RQ-SCR-003 / RQ-SCR-005 / DEC-OBJ-002 / DEC-NFR-019
// RQ-OBJ-022 / DEC-OBJ-013
// Riverpod AsyncNotifier that exposes a sorted item list to the home screen.
// Watches ItemRepository.watchItems() and re-sorts whenever the stream emits
// or the active SortOption changes. Items pending deletion are left out.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/item.dart';
import '../../domain/value_objects/sort_option.dart';
import '../../data/providers/repository_providers.dart';
import 'pending_deletion_notifier.dart';

part 'item_list_provider.g.dart';

// ---------------------------------------------------------------------------
// Notifier
// ---------------------------------------------------------------------------

/// State held by [ItemListNotifier]: the sorted item list and active sort.
/// RQ-OBJ-007 / RQ-SCR-002 / RQ-SCR-003 / RQ-SCR-005
class ItemListState {
  const ItemListState({required this.items, required this.sort});

  final List<Item> items;
  final SortOption sort;

  // RQ-OBJ-007 / RQ-SCR-002 / RQ-SCR-003 / RQ-SCR-005
  ItemListState copyWith({List<Item>? items, SortOption? sort}) {
    return ItemListState(items: items ?? this.items, sort: sort ?? this.sort);
  }
}

/// Stream-backed notifier that emits a sorted list of [Item] -- RQ-OBJ-007 / DEC-OBJ-002.
///
/// v2.0: the sort option comes from, and is saved to, the persisted settings
/// (RQ-SCR-005), and comparison follows DEC-NFR-019 (missing values last).
/// Call [setSort] to change sort field or direction at runtime (RQ-SCR-002).
/// Items held by [PendingDeletionNotifier] are excluded from the emitted list
/// (RQ-OBJ-022 / DEC-OBJ-013).
@riverpod
class ItemListNotifier extends _$ItemListNotifier {
  /// Active sort; loaded from settings on first emission (RQ-SCR-005).
  SortOption? _sort;

  /// Last repository list, sorted, pending deletions included (DEC-OBJ-013).
  List<Item> _sortedItems = const [];

  // RQ-SCR-002 / RQ-SCR-005 / RQ-OBJ-007 / RQ-OBJ-022 / DEC-OBJ-013
  @override
  Stream<ItemListState> build() {
    final repo = ref.watch(itemRepositoryProvider);
    final settings = ref.watch(settingsRepositoryProvider);
    // A pending change re-filters the cached list without re-subscribing.
    ref.listen(pendingDeletionNotifierProvider, (_, _) => _emitVisible());

    return repo.watchItems().asyncMap((rawItems) async {
      final sort = _sort ??= (await settings.load()).sortOption;
      _sortedItems = sort.sorted(rawItems);
      return ItemListState(items: _visible(), sort: sort);
    });
  }

  /// Cached sorted items minus those pending deletion -- DEC-OBJ-013.
  List<Item> _visible() {
    final pending = ref.read(pendingDeletionNotifierProvider);
    if (pending.isEmpty) return _sortedItems;
    return _sortedItems.where((i) => !pending.contains(i.id)).toList();
  }

  /// Re-emits the current list after a pending-deletion change -- DEC-OBJ-013.
  void _emitVisible() {
    final previous = state.valueOrNull;
    if (previous == null) return;
    state = AsyncValue.data(previous.copyWith(items: _visible()));
  }

  /// Changes the active sort, re-sorts immediately and persists the choice
  /// -- RQ-SCR-002 / RQ-SCR-005.
  Future<void> setSort(SortOption sort) async {
    _sort = sort;
    final previous = state.valueOrNull;
    if (previous != null) {
      _sortedItems = sort.sorted(_sortedItems);
      state = AsyncValue.data(previous.copyWith(items: _visible(), sort: sort));
    }
    final repo = ref.read(settingsRepositoryProvider);
    final current = await repo.load();
    await repo.save(current.copyWith(sortOption: sort));
  }
}
