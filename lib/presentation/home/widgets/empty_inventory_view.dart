// RQ-SCR-009 / RQ-SCR-007 / RQ-DSN-001
// Empty-inventory state with a call to action, and the "no results" state.
// Generated with Claude Code

import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens.dart';
import '../../common/l10n_extension.dart';

// RQ-SCR-009 / RQ-SCR-007
abstract final class _Layout {
  static const double iconSize = SemanticTokens.iconHeroLarge;
  static const double gap = SemanticTokens.spaceDefault;
  static const double padding = SemanticTokens.spaceLoose;
  static const double maxTextWidth = SemanticTokens.layoutTextMaxWidth;
}

/// Shown when the inventory has no item -- RQ-SCR-009.
class EmptyInventoryView extends StatelessWidget {
  const EmptyInventoryView({super.key, required this.onCreate});

  final VoidCallback onCreate;

  // RQ-SCR-009
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(_Layout.padding),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _Layout.maxTextWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: _Layout.iconSize,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: _Layout.gap),
              Text(
                l10n.homeEmptyTitle,
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: _Layout.gap),
              Text(l10n.homeEmptyBody, textAlign: TextAlign.center),
              const SizedBox(height: _Layout.gap),
              FilledButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.add),
                label: Text(l10n.homeEmptyAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown when search or filters hide every item -- RQ-SCR-007.
class NoResultsView extends StatelessWidget {
  const NoResultsView({super.key, required this.onClear});

  final VoidCallback onClear;

  // RQ-SCR-007
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(_Layout.padding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.homeNoResults, textAlign: TextAlign.center),
            const SizedBox(height: _Layout.gap),
            OutlinedButton(
              onPressed: onClear,
              child: Text(l10n.homeFilterClear),
            ),
          ],
        ),
      ),
    );
  }
}
