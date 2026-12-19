// RQ-SCR-004 / RQ-SCR-007 / RQ-SCR-006 / DEC-SCR-006 / RQ-SCR-013 / DEC-SCR-013
// Items actually displayed on the main screen: sorted list narrowed by the
// search query and the filters.
// Generated with Claude Code

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/item.dart';
import 'inventory_filter.dart';
import 'inventory_filters_notifier.dart';
import 'item_list_provider.dart';
import 'search_notifier.dart';
import 'tag_list_provider.dart';

part 'displayed_items_provider.g.dart';

/// Sorted items narrowed by query and filters -- RQ-SCR-004 / RQ-SCR-007.
///
/// Summary, selection and "Select by..." all work on this list (DEC-SCR-007).
@riverpod
AsyncValue<List<Item>> displayedItems(Ref ref) {
  final list = ref.watch(itemListNotifierProvider);
  final query = ref.watch(searchNotifierProvider);
  final filters = ref.watch(inventoryFiltersNotifierProvider);
  final tags = ref.watch(tagListProvider).valueOrNull ?? const [];
  final tagNames = {for (final tag in tags) tag.id: tag.name};
  return list.whenData(
    (state) => applyInventoryFilters(state.items, query, filters, tagNames),
  );
}
