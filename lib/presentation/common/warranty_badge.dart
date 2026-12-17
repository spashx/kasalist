// RQ-OBJ-020 / DEC-SCR-009 / RQ-DSN-001
// Small chip flagging an expired or soon-to-expire warranty.
// Generated with Claude Code

import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';
import '../../domain/value_objects/warranty_status.dart';
import 'l10n_extension.dart';

/// Badge shown for warranties that are expiring soon or expired; renders
/// nothing otherwise -- RQ-OBJ-020.
class WarrantyBadge extends StatelessWidget {
  const WarrantyBadge({super.key, required this.endDate, this.now});

  final DateTime? endDate;

  /// Reference date, defaults to the current time (injectable for tests).
  final DateTime? now;

  static const double _iconSize = SemanticTokens.iconSmall;

  // RQ-OBJ-020
  @override
  Widget build(BuildContext context) {
    final status = warrantyStatusOf(endDate, now ?? DateTime.now());
    final scheme = Theme.of(context).colorScheme;
    final (label, background, foreground, icon) = switch (status) {
      WarrantyStatus.expired => (
        context.l10n.warrantyExpired,
        scheme.errorContainer,
        scheme.onErrorContainer,
        Icons.error_outline,
      ),
      WarrantyStatus.expiringSoon => (
        context.l10n.warrantyExpiring,
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
        Icons.schedule,
      ),
      _ => (null, null, null, null),
    };
    if (label == null) return const SizedBox.shrink();
    return Chip(
      avatar: Icon(icon, size: _iconSize, color: foreground),
      label: Text(label, style: TextStyle(color: foreground)),
      backgroundColor: background,
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
