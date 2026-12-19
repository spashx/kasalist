// RQ-INV-003 / DEC-INV-004 / RQ-LNG-002 / RQ-DSN-001
// Dialog closing a room inventory: saved items, incomplete ones and total
// declared value.
// Generated with Claude Code

import 'package:flutter/material.dart';

import '../../../core/formatting/app_formatters.dart';
import '../../../domain/inventory/room_inventory.dart';
import '../../common/l10n_extension.dart';

/// Shows the summary of the inventory [session], amounts formatted with
/// [formatters] (RQ-LNG-002); completes when closed -- RQ-INV-003 / DEC-INV-004.
Future<void> showRoomInventorySummaryDialog(
  BuildContext context, {
  required RoomInventorySession session,
  required AppFormatters formatters,
}) {
  final l10n = context.l10n;
  final summary = session.summary;
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.roomInventorySummaryTitle(session.room)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.roomInventorySummaryItems(summary.itemCount)),
          Text(l10n.roomInventorySummaryIncomplete(summary.incompleteCount)),
          Text(
            l10n.roomInventorySummaryTotal(
              formatters.money(summary.totalValue),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(MaterialLocalizations.of(dialogContext).okButtonLabel),
        ),
      ],
    ),
  );
}
