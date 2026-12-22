// RQ-BCK-004 / DEC-BCK-005
// Boundary tests of the backup reminder rule.
// Generated with Claude Code

import 'package:flutter_test/flutter_test.dart';

import 'package:flutins/domain/services/backup_reminder.dart';

final DateTime _now = DateTime.utc(2026, 6, 30, 12);
const int _someItems = 3;

// RQ-BCK-004
void main() {
  group('isBackupReminderDue -- RQ-BCK-004 / DEC-BCK-005', () {
    test('Given an empty inventory, When checked, Then no reminder', () {
      expect(
        isBackupReminderDue(itemCount: 0, lastBackupAt: null, now: _now),
        isFalse,
      );
    });

    test('Given items and no backup ever, When checked, Then due', () {
      expect(
        isBackupReminderDue(
          itemCount: _someItems,
          lastBackupAt: null,
          now: _now,
        ),
        isTrue,
      );
    });

    test('Given a backup exactly 30 days old, When checked, Then not due', () {
      expect(
        isBackupReminderDue(
          itemCount: _someItems,
          lastBackupAt: _now.subtract(backupReminderInterval),
          now: _now,
        ),
        isFalse,
      );
    });

    test('Given a backup 30 days and 1 second old, When checked, Then due', () {
      expect(
        isBackupReminderDue(
          itemCount: _someItems,
          lastBackupAt: _now.subtract(
            backupReminderInterval + const Duration(seconds: 1),
          ),
          now: _now,
        ),
        isTrue,
      );
    });

    test('Given a recent backup, When checked, Then not due', () {
      expect(
        isBackupReminderDue(
          itemCount: _someItems,
          lastBackupAt: _now.subtract(const Duration(days: 1)),
          now: _now,
        ),
        isFalse,
      );
    });
  });
}
