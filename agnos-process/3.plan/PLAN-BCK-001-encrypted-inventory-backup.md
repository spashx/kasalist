# PLAN-BCK-001: Encrypted inventory backup

## Overview
Delivered v2 password-encrypted backup and all-or-nothing restore with reminder state, with the fixes of the v2 independent review (DEC-BCK-001..DEC-BCK-005).
Legacy: WP-7

## References
- **Requirements**: RQ-BCK-001, RQ-BCK-002, RQ-BCK-003, RQ-BCK-004
- **ADRs**: ADR-BCK-001, ADR-MED-002

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-BCK-001: Implement encrypted backup creation
- **Tier**: L
- **Status**: Done
- **Description**: Add the backup service writing a password-encrypted container, and the backup screen to save or share it (DEC-BCK-001, DEC-BCK-002, DEC-BCK-003).
- **Requirement refs**: RQ-BCK-001
- **ADR refs**: ADR-BCK-001, ADR-MED-002
- **Acceptance Criteria**:
  - Given a password of at least 8 characters entered twice
  - When the user creates a backup
  - Then a file with all items, tags, custom properties, settings and media, encrypted with that password, can be saved or shared
- **Dependencies**: TASK-SET-004
- **Assignee**: AI
- **Verification**: Retro-documented: commit 1a0d775 (feat(WP-7): encrypted backup and restore, reminder state)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package title; dependency on legacy WP-1 (PLAN-SET-001) represented by its last task TASK-SET-004

### TASK-BCK-002: Implement atomic backup restore
- **Tier**: L
- **Status**: Done
- **Description**: Restore a backup after password entry and confirmation, leaving data unchanged on wrong password or corruption (DEC-BCK-004).
- **Requirement refs**: RQ-BCK-002, RQ-BCK-003
- **ADR refs**: ADR-BCK-001
- **Acceptance Criteria**:
  - Given a backup file
  - When the user enters a wrong password or the file is corrupted
  - Then an error is displayed and the current data is unchanged
- **Dependencies**: TASK-BCK-001
- **Assignee**: AI
- **Verification**: Retro-documented: commit 1a0d775 (feat(WP-7): encrypted backup and restore, reminder state)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package title

### TASK-BCK-003: Implement backup reminder state
- **Tier**: L
- **Status**: Done
- **Description**: Compute whether a reminder is due: items exist and no backup, or the last backup older than 30 days (DEC-BCK-005).
- **Requirement refs**: RQ-BCK-004
- **ADR refs**: ADR-BCK-001
- **Acceptance Criteria**:
  - Given an inventory with items whose last backup is 31 days old
  - When the reminder state is computed
  - Then a reminder is due
- **Dependencies**: TASK-BCK-001
- **Assignee**: AI
- **Verification**: Retro-documented: commit 1a0d775 (feat(WP-7): encrypted backup and restore, reminder state)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package title

### TASK-BCK-004: Correct backup review defects
- **Tier**: M
- **Status**: Done
- **Description**: Make restore crash-safe, record the backup date only after Share or Save as, keep rows whose files are missing.
- **Requirement refs**: RQ-BCK-001, RQ-BCK-002, RQ-BCK-003, RQ-BCK-004
- **ADR refs**: ADR-BCK-001
- **Acceptance Criteria**:
  - Given a restore interrupted before completion
  - When the application starts again
  - Then the previous data is recovered intact
- **Dependencies**: TASK-BCK-002, TASK-BCK-003
- **Assignee**: AI
- **Verification**: Retro-documented: commit 29df2c7 (fix(review): D1 D2 D3 D4 D5 D6 D7 D8 D10 D11 D12 D13, RQ-DET-002, export error codes)
- **Assumptions**: Task reconstructed from the review fix commit; tier M inferred (changes in existing files plus one recovery class)
