// RQ-SCR-006 / DEC-NFR-018 / RQ-DSN-001
// "N items · total X" line for the displayed items.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/formatting/app_formatters.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../domain/entities/app_settings.dart';
import '../../common/l10n_extension.dart';
import '../displayed_items_provider.dart';
import '../inventory_summary.dart';

/// Count and total value of the DISPLAYED items -- RQ-SCR-006.
class InventorySummaryHeader extends ConsumerWidget {
  const InventorySummaryHeader({super.key});

  static const double _horizontal = SemanticTokens.spaceDefault;
  static const double _vertical = SemanticTokens.spaceTight;

  // RQ-SCR-006
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(displayedItemsProvider).valueOrNull;
    if (items == null) return const SizedBox.shrink();
    final currency =
        ref.watch(appSettingsProvider).valueOrNull?.currencyCode ??
        SupportedCurrencies.defaultCode;
    final formatters = AppFormatters(context.l10n.localeName, currency);
    final total = formatters.money(inventoryTotal(items));
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: _horizontal,
        vertical: _vertical,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          context.l10n.homeSummary(items.length, total),
          style: Theme.of(context).textTheme.labelLarge,
        ),
      ),
    );
  }
}
