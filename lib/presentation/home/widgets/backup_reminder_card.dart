// RQ-BCK-004 / DEC-BCK-005 / RQ-DSN-001 / RQ-BCK-005
// Card inviting the user to back up, dismissible for the session.
// Generated with Claude Code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_tokens.dart';
import '../../../core/router/app_routes.dart';
import '../../backup/backup_reminder_provider.dart';
import '../../common/l10n_extension.dart';

/// Backup reminder at the top of the main screen; renders nothing unless the
/// reminder is due and not dismissed -- RQ-BCK-004 / RQ-BCK-005.
class BackupReminderCard extends ConsumerWidget {
  const BackupReminderCard({super.key});

  static const double _margin = SemanticTokens.spaceSmall;
  static const double _padding = SemanticTokens.spaceMedium;

  // RQ-BCK-004
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final due = ref.watch(backupReminderDueProvider);
    final dismissed = ref.watch(backupReminderDismissedProvider);
    if (!due || dismissed) return const SizedBox.shrink();
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.all(_margin),
      color: scheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.backup_outlined, color: scheme.onTertiaryContainer),
                const SizedBox(width: _margin),
                Expanded(
                  child: Text(
                    l10n.backupReminderTitle,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: scheme.onTertiaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: _margin / 2),
            Text(
              l10n.backupReminderBody,
              style: TextStyle(color: scheme.onTertiaryContainer),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                children: [
                  TextButton(
                    onPressed: () => ref
                        .read(backupReminderDismissedProvider.notifier)
                        .dismiss(),
                    child: Text(l10n.backupReminderLater),
                  ),
                  FilledButton(
                    onPressed: () => context.push(AppRoutes.backup),
                    child: Text(l10n.backupReminderAction),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
