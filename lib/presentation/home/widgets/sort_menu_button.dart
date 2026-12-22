// RQ-SCR-002 / RQ-SCR-005 / RQ-DSN-001
// App bar sort menu: field choice (checked) and direction toggle.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../domain/value_objects/sort_option.dart';
import '../../common/enum_labels.dart';
import '../../common/l10n_extension.dart';
import '../item_list_provider.dart';

/// Sort menu calling [ItemListNotifier.setSort] (persisted) -- RQ-SCR-002.
class SortMenuButton extends ConsumerWidget {
  const SortMenuButton({super.key});

  // RQ-SCR-002
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final current =
        ref.watch(itemListNotifierProvider).valueOrNull?.sort ??
        SortOption.defaultSort;
    final ascending = current.direction == SortDirection.ascending;
    final notifier = ref.read(itemListNotifierProvider.notifier);
    return PopupMenuButton<Object>(
      icon: const Icon(Icons.sort),
      tooltip: l10n.homeSort,
      onSelected: (value) {
        if (value is ItemSortField) {
          notifier.setSort(current.withField(value));
        } else {
          notifier.setSort(current.toggleDirection());
        }
      },
      itemBuilder: (context) => [
        for (final field in ItemSortField.values)
          CheckedPopupMenuItem<Object>(
            value: field,
            checked: field == current.field,
            child: Text(field.label(l10n)),
          ),
        const PopupMenuDivider(),
        PopupMenuItem<Object>(
          value: current.direction,
          child: Row(
            children: [
              Icon(ascending ? Icons.arrow_upward : Icons.arrow_downward),
              const SizedBox(width: SemanticTokens.spaceMedium),
              Text(
                ascending ? l10n.homeSortAscending : l10n.homeSortDescending,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
