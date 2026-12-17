# FTR-BCK-001: Encrypted inventory backup

## Overview
Password-protected backup of the whole inventory (items, tags, custom properties, settings, media) into a
portable file, restoration of that file on the same or another device, protection of the current data
against a failed restoration, and a main-screen reminder when no recent backup exists. The database and
media keys are device-bound (RQ-SEC-001, RQ-SEC-003), so without this feature the loss of the device
destroys the inventory. Requirements RQ-BCK-001 to RQ-BCK-004.
Legacy: top-level-requirements-ai-reviewed.md v3.0 §4.9; features-v2.md FEAT-12, §4; top-level-requirements-ai-reviewed-implementation-status.md Appendix B, Appendix C REV-D1..D12; functional-analysis-v1.fr.md §3.9, §5 Lot 2

## Stakeholders
- **Owner**: Project stakeholder (product owner)
- **Consumers**: Application user (item owner), OS save and share services, main screen (FTR-SCR-001), settings store (FTR-SET-001)

---

## Functional Requirements

### RQ-BCK-001: Password-encrypted backup creation
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL allow the user to create a backup file containing all items, tags, custom properties, settings except the device-specific app lock setting, and media, encrypted with a password chosen by the user (at least 8 characters, entered twice), and SHALL allow the user to save it through the native save dialog or share it.
- **Rationale**: The inventory must survive the loss of the device, which is the very event it documents.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an inventory with items, tags, custom properties, settings and media
  - When the user enters the same password of at least 8 characters twice and creates a backup
  - Then a backup file encrypted with that password is produced
  - And it contains no app lock setting
  - And the user can save it through the native save dialog or share it
  - Given a password shorter than 8 characters, or two entries that differ
  - When the user tries to create a backup
  - Then no backup file is produced
- **Dependencies**: RQ-NFR-002, RQ-NFR-006, ADR-DAT-004, ADR-BCK-001, ADR-SCR-002, ADR-NFR-003, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-BCK-002: Backup restoration after replacement confirmation
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL allow the user to restore a backup file after the user has entered its password and confirmed that all current data will be replaced.
- **Rationale**: Restoration replaces the whole inventory, so it must be deliberate and protected by the backup password.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a valid backup file and its password
  - When the user selects the file, enters the password and confirms that all current data will be replaced
  - Then the current data is replaced by the content of the backup
  - When the user cancels the replacement confirmation
  - Then the current data is unchanged
- **Dependencies**: RQ-BCK-001, RQ-NFR-002, RQ-NFR-006, ADR-BCK-001, ADR-NFR-003, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-BCK-003: Data preservation on failed restoration
- **Category**: Functional
- **EARS Type**: Unwanted-behavior
- **Statement**: IF the backup password is wrong, or the backup file is invalid or corrupted, THEN the application SHALL display an error message and SHALL leave the current data unchanged.
- **Rationale**: A failed restoration must never cost the user the inventory currently on the device.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a valid backup file and a wrong password
  - When the user starts the restoration
  - Then an error message is displayed
  - And the current data is unchanged
  - Given a corrupted or invalid backup file
  - When the user starts the restoration with any password
  - Then an error message is displayed
  - And the current data is unchanged
- **Dependencies**: RQ-BCK-002, RQ-NFR-002, RQ-NFR-006, ADR-BCK-001, ADR-NFR-003, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-BCK-004: Backup reminder
- **Category**: Functional
- **EARS Type**: State-driven
- **Statement**: WHILE the inventory contains at least one item and either no backup has been created or the last backup is older than 30 days, the application SHALL display on the main screen a reminder with an action leading to backup creation.
- **Rationale**: Without a recent backup, the loss of the device also loses the items recorded since the last backup.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an inventory with at least one item and no backup ever created
  - When the main screen is displayed
  - Then a backup reminder is displayed
  - And its action opens the backup creation
  - Given an inventory with at least one item and a last backup 31 days old
  - When the main screen is displayed
  - Then the backup reminder is displayed
  - Given an empty inventory, or a last backup 10 days old
  - When the main screen is displayed
  - Then no backup reminder is displayed
- **Dependencies**: RQ-BCK-001, RQ-NFR-002, RQ-NFR-006, ADR-BCK-001, ADR-SCR-002, ADR-NFR-003, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-BCK-005: Backup reminder dismissal
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user dismisses the backup reminder (RQ-BCK-004), the application SHALL hide it until the application is restarted.
- **Rationale**: Lets the user postpone the backup without being prompted again during the same use (coded in lib/presentation/home/widgets/backup_reminder_card.dart, RQ-MIG-008 rule 3).
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the backup reminder displayed on the main screen
  - When the user dismisses it
  - Then the reminder is hidden
  - And after the application is restarted, the reminder is displayed again while its condition holds
- **Dependencies**: RQ-BCK-004, RQ-MIG-008, ADR-BCK-001

### RQ-BCK-006: Interrupted restoration recovery
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the application starts after a backup restoration was interrupted, the application SHALL keep the restored data if the restoration was committed to the database, and SHALL otherwise put back the previous media files and data.
- **Rationale**: A crash during restoration must never leave the database and the media files out of step (coded in lib/data/backup/restore_recovery.dart, RQ-MIG-008 rule 3).
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a restoration interrupted after its database commit
  - When the application starts
  - Then the restored items and media are kept
  - And given a restoration interrupted before its database commit, when the application starts, the previous items and media are kept
- **Dependencies**: RQ-BCK-002, RQ-BCK-003, RQ-MIG-008, ADR-BCK-001

---

## Non-Functional Requirements

None
