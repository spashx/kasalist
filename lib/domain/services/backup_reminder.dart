// RQ-BCK-004 / DEC-BCK-005
// Pure rule deciding when the "back up now" reminder is shown.
// Generated with Claude Code

/// Delay after which a backup is considered stale -- RQ-BCK-004 / DEC-BCK-005.
const Duration backupReminderInterval = Duration(days: 30);

/// True when the inventory is not empty and has never been backed up or was
/// last backed up more than [backupReminderInterval] ago -- RQ-BCK-004 / DEC-BCK-005.
bool isBackupReminderDue({
  required int itemCount,
  required DateTime? lastBackupAt,
  required DateTime now,
}) {
  if (itemCount <= 0) return false;
  if (lastBackupAt == null) return true;
  return now.difference(lastBackupAt) > backupReminderInterval;
}
