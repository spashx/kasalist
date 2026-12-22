// RQ-DOS-002 / RQ-DOS-003 / RQ-DOS-004 / RQ-SCR-011 / DEC-DOS-001 / DEC-DOS-002
// Riverpod providers of the dossier dashboard, computed from all items.
// Generated with Claude Code

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../domain/dossier/dossier.dart';
import '../../../domain/entities/item.dart';
import '../inventory_filters_notifier.dart';
import '../item_list_provider.dart';
import '../search_notifier.dart';
import '../selection_notifier.dart';

part 'dossier_providers.g.dart';

/// Clock of the dashboard, overridable in tests (RQ-DOS-004).
@riverpod
DateTime Function() dossierClock(Ref ref) => DateTime.now;

// RQ-DOS-002 / RQ-DOS-003 / RQ-DOS-004 / RQ-SCR-011
List<Item> _allItems(Ref ref) =>
    ref.watch(itemListNotifierProvider).valueOrNull?.items ?? const [];

/// Summary of the whole inventory (not of the filtered list) -- RQ-DOS-002.
@riverpod
DossierSummary dossierSummary(Ref ref) => DossierSummary.of(_allItems(ref));

/// Item to show in the warranty alert, or null -- RQ-DOS-004.
@riverpod
Item? warrantyAlert(Ref ref) =>
    nextWarrantyAlert(_allItems(ref), ref.watch(dossierClockProvider)());

/// "By room" cards -- RQ-SCR-011.
@riverpod
List<RoomSummary> roomSummaryList(Ref ref) => roomSummaries(_allItems(ref));

/// True while no search, filter or selection is active (RQ-DOS-002 /
/// RQ-SCR-011): the dashboard is then shown above the collection.
@riverpod
bool dashboardVisible(Ref ref) {
  final query = ref.watch(searchNotifierProvider);
  final filters = ref.watch(inventoryFiltersNotifierProvider);
  final selection = ref.watch(selectionNotifierProvider);
  return query.trim().isEmpty && !filters.isActive && !selection.isActive;
}
