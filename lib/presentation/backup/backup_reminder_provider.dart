// RQ-BCK-004 / DEC-BCK-005 / RQ-BCK-005
// State of the "back up now" reminder shown on the home screen.
// Generated with Claude Code

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/providers/repository_providers.dart';
import '../../domain/services/backup_reminder.dart';

part 'backup_reminder_provider.g.dart';

/// Number of items in the inventory -- RQ-BCK-004.
@riverpod
Stream<int> inventoryItemCount(Ref ref) =>
    ref.watch(itemRepositoryProvider).watchItems().map((items) => items.length);

/// True when the backup reminder should be offered -- RQ-BCK-004 / DEC-BCK-005.
///
/// Does not account for the session dismissal: combine with
/// [backupReminderDismissedProvider].
@riverpod
bool backupReminderDue(Ref ref) {
  final count = ref.watch(inventoryItemCountProvider).valueOrNull;
  final settings = ref.watch(appSettingsProvider).valueOrNull;
  if (count == null || settings == null) return false;
  return isBackupReminderDue(
    itemCount: count,
    lastBackupAt: settings.lastBackupAt,
    now: DateTime.now(),
  );
}

/// Whether the user dismissed the reminder during this session (not
/// persisted, so hidden until restart) -- RQ-BCK-004 / RQ-BCK-005 / DEC-BCK-005.
@Riverpod(keepAlive: true)
class BackupReminderDismissed extends _$BackupReminderDismissed {
  // RQ-BCK-004
  @override
  bool build() => false;

  // RQ-BCK-004
  void dismiss() => state = true;
}
