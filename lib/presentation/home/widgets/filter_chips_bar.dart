// RQ-SCR-007 / DEC-SCR-006 / RQ-DSN-001 / RQ-SCR-013 / DEC-SCR-013 / RQ-OBJ-021
// Category / Room / Tag / Dossier filter chips below the search field.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../domain/dossier/dossier_status_filter.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/l10n_extension.dart';
import '../inventory_filters_notifier.dart';
import '../item_list_provider.dart';
import '../tag_list_provider.dart';
import 'filter_multi_select_sheet.dart';

/// Four multi-select chips (values present in the inventory, dossier
/// statuses) and a "Clear filters" action -- RQ-SCR-007 / RQ-SCR-013.
class FilterChipsBar extends ConsumerWidget {
  const FilterChipsBar({super.key});

  /// Localized label of a dossier status -- RQ-SCR-013 / DEC-SCR-013.
  static String dossierLabel(AppLocalizations l10n, DossierStatusFilter s) =>
      switch (s) {
        DossierStatusFilter.notJustified => l10n.dossierFilterNotJustified,
        DossierStatusFilter.warranty => l10n.dossierFilterWarranty,
        DossierStatusFilter.withoutValue => l10n.dossierFilterWithoutValue,
        DossierStatusFilter.incomplete => l10n.dossierFilterIncomplete,
      };

  static const double _padding = SemanticTokens.spaceSmall;
  static const double _spacing = SemanticTokens.spaceSmall;

  // RQ-SCR-007
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filters = ref.watch(inventoryFiltersNotifierProvider);
    final notifier = ref.read(inventoryFiltersNotifierProvider.notifier);
    final items = ref.watch(itemListNotifierProvider).valueOrNull?.items ?? [];
    final tags = ref.watch(tagListProvider).valueOrNull ?? const [];

    // RQ-OBJ-021: an incomplete item may have a blank category, which is not
    // a filter value (the dossier "incomplete" status covers it).
    final categories = {
      for (final i in items)
        if (i.category.trim().isNotEmpty) i.category,
    }.toList()..sort();
    final rooms = {
      for (final i in items)
        if (i.room != null && i.room!.trim().isNotEmpty) i.room!,
    }.toList()..sort();
    final usedTagIds = {for (final i in items) ...i.tagIds};
    final usedTags = tags.where((t) => usedTagIds.contains(t.id)).toList();

    Widget chip(
      String label,
      Set<String> selected,
      List<FilterOption> options,
      ValueChanged<Set<String>> onChanged,
    ) {
      return FilterChip(
        label: Text(selected.isEmpty ? label : '$label (${selected.length})'),
        selected: selected.isNotEmpty,
        onSelected: (_) => showFilterMultiSelectSheet(
          context: context,
          title: label,
          options: options,
          selected: selected,
          onChanged: onChanged,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: _padding,
        vertical: SemanticTokens.spaceTight,
      ),
      child: Wrap(
        spacing: _spacing,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          chip(l10n.fieldCategory, filters.categories, [
            for (final c in categories) FilterOption(c, c),
          ], notifier.setCategories),
          chip(l10n.fieldRoom, filters.rooms, [
            for (final r in rooms) FilterOption(r, r),
          ], notifier.setRooms),
          chip(l10n.fieldTags, filters.tagIds, [
            for (final t in usedTags) FilterOption(t.id, t.name),
          ], notifier.setTagIds),
          // RQ-SCR-013 / DEC-SCR-013: statuses stored by enum name.
          chip(
            l10n.homeFilterDossier,
            {for (final s in filters.dossierStatuses) s.name},
            [
              for (final s in DossierStatusFilter.values)
                FilterOption(s.name, dossierLabel(l10n, s)),
            ],
            (names) => notifier.setDossierStatuses({
              for (final name in names) ?DossierStatusFilter.fromName(name),
            }),
          ),
          if (filters.isActive)
            TextButton(
              onPressed: notifier.clear,
              child: Text(l10n.homeFilterClear),
            ),
        ],
      ),
    );
  }
}
