// RQ-SCR-007 / DEC-SCR-006 / RQ-SCR-013 / DEC-SCR-013 / RQ-SCR-014 / DEC-SCR-016
// Riverpod notifier holding the active category / room / tag / dossier filters.
// Generated with Claude Code

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/dossier/dossier_status_filter.dart';
import 'inventory_filter.dart';

part 'inventory_filters_notifier.g.dart';

/// Active inventory filters of the main screen -- RQ-SCR-007.
@riverpod
class InventoryFiltersNotifier extends _$InventoryFiltersNotifier {
  // RQ-SCR-007
  @override
  InventoryFilters build() => InventoryFilters.none;

  // RQ-SCR-007
  void setCategories(Set<String> values) =>
      state = state.copyWith(categories: values);

  // RQ-SCR-007
  void setRooms(Set<String> values) => state = state.copyWith(rooms: values);

  // RQ-SCR-007
  void setTagIds(Set<String> values) => state = state.copyWith(tagIds: values);

  // RQ-SCR-013 / DEC-SCR-013
  void setDossierStatuses(Set<DossierStatusFilter> values) =>
      state = state.copyWith(dossierStatuses: values);

  /// Replaces every criterion at once (saved search recall) -- RQ-SCR-014 /
  /// DEC-SCR-016.
  void replace(InventoryFilters filters) => state = filters;

  /// Removes every filter -- RQ-SCR-007.
  void clear() => state = InventoryFilters.none;
}
