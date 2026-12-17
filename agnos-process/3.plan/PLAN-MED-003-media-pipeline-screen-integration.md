# PLAN-MED-003: Media pipeline integration in v1 screens

## Overview
Delivered v2 rewiring of the v1 form, thumbnails and export readers on the encrypted media pipeline, with the persisted sort option and ZIP entry fixes attributed to this work package.
Legacy: WP-A6

## References
- **Requirements**: RQ-MED-005, RQ-MED-006, RQ-SCR-005, RQ-EXP-005, RQ-SEC-003, RQ-SEC-004, RQ-EXP-001, RQ-EXP-002
- **ADRs**: ADR-MED-002

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-MED-009: Implement media edit session
- **Tier**: M
- **Status**: Done
- **Description**: Track imported and original media keys in the item form and delete unused files on save or discard (DEC-MED-010).
- **Requirement refs**: RQ-MED-006
- **ADR refs**: ADR-MED-002
- **Acceptance Criteria**:
  - Given an item form session that imported and removed media
  - When the user saves or discards the form
  - Then removed or replaced files are deleted on save and imported files are deleted on discard
- **Dependencies**: TASK-MED-008, TASK-LNG-005
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline); tests: commit 90176e7 (test(lot-A): unit tests for v2 foundations)
- **Assumptions**: Tier inherited from the legacy work package (M); task split from the work package scope list

### TASK-MED-010: Display thumbnails from encrypted store
- **Tier**: M
- **Status**: Done
- **Description**: Replace file-based images of the v1 screens by the encrypted image provider (DEC-MED-009).
- **Requirement refs**: RQ-SEC-003
- **ADR refs**: ADR-MED-002
- **Acceptance Criteria**:
  - Given an item with an encrypted main photo
  - When the list is displayed
  - Then its thumbnail is decoded from the encrypted store
- **Dependencies**: TASK-MED-007
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline)
- **Assumptions**: Tier inherited from the legacy work package (M); task split from the work package scope list

### TASK-MED-011: Read export media through store
- **Tier**: M
- **Status**: Done
- **Description**: Make the PDF and ZIP services read media bytes from the media store (DEC-MED-011).
- **Requirement refs**: RQ-SEC-004, RQ-EXP-001, RQ-EXP-002
- **ADR refs**: ADR-MED-002
- **Acceptance Criteria**:
  - Given a selection with encrypted media
  - When it is exported
  - Then the report and archive contain the decrypted media
- **Dependencies**: TASK-MED-006
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline)
- **Assumptions**: Tier inherited from the legacy work package (M); task split from the work package scope list

### TASK-MED-012: Normalise ZIP entry names
- **Tier**: M
- **Status**: Done
- **Description**: Use '/' separators and unique entry names in the ZIP archive.
- **Requirement refs**: RQ-EXP-005
- **ADR refs**: ADR-MED-002
- **Acceptance Criteria**:
  - Given media files with identical names
  - When they are archived
  - Then every entry uses '/' separators and no two entries share a name
- **Dependencies**: TASK-MED-011
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline); tests: commit 90176e7 (test(lot-A): unit tests for v2 foundations)
- **Assumptions**: Tier inherited from the legacy work package (M); task split from the work package scope list

### TASK-MED-013: Persist selected sort option
- **Tier**: M
- **Status**: Done
- **Description**: Keep the sort option in the settings store across refresh and restart.
- **Requirement refs**: RQ-SCR-005
- **ADR refs**: ADR-MED-002
- **Acceptance Criteria**:
  - Given a chosen sort option
  - When the list refreshes or the application restarts
  - Then the same sort option is applied
- **Dependencies**: TASK-DAT-005
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline); tests: commit 90176e7 (test(lot-A): unit tests for v2 foundations)
- **Assumptions**: Tier inherited from the legacy work package (M); task split from the work package scope list; sort persistence attributed to this work package by the legacy implementation status
