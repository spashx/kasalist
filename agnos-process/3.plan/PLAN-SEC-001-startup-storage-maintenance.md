# PLAN-SEC-001: Startup storage maintenance

## Overview
Delivered v2 startup sequence: relocation and encryption of legacy files, media garbage collection and temporary directory purge, with the fixes of the v2 independent review (DEC-DAT-012, DEC-MED-010).
Legacy: WP-A4

## References
- **Requirements**: RQ-SEC-002, RQ-SEC-003, RQ-SEC-004, RQ-NFR-005, RQ-MED-006
- **ADRs**: ADR-DAT-004, ADR-MED-002

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-SEC-001: Relocate legacy storage files
- **Tier**: L
- **Status**: Done
- **Description**: Move the v1 database and referenced media to the private support directory and encrypt plaintext media (DEC-DAT-012).
- **Requirement refs**: RQ-SEC-002, RQ-SEC-003, RQ-NFR-005
- **ADR refs**: ADR-DAT-004, ADR-MED-002
- **Acceptance Criteria**:
  - Given files of a previous version in the former location
  - When the application starts after the upgrade
  - Then they are moved to the application-private support directory and plaintext media are encrypted
- **Dependencies**: TASK-DAT-006, TASK-MED-008
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline); tests: commit 90176e7 (test(lot-A): unit tests for v2 foundations)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-SEC-002: Collect unreferenced media files
- **Tier**: L
- **Status**: Done
- **Description**: Remove at startup every media file or item folder not referenced by the database (DEC-MED-010).
- **Requirement refs**: RQ-MED-006
- **ADR refs**: ADR-MED-002
- **Acceptance Criteria**:
  - Given media files left by an interrupted edit session
  - When the application starts
  - Then files not referenced by the database are deleted
- **Dependencies**: TASK-MED-006
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline); tests: commit 90176e7 (test(lot-A): unit tests for v2 foundations)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list; requirement RQ-MED-006 inferred from the file lifecycle decision

### TASK-SEC-003: Purge temporary media directory
- **Tier**: L
- **Status**: Done
- **Description**: Empty the decrypted-copy temporary directory at each start (DEC-MED-010, DEC-MED-011).
- **Requirement refs**: RQ-SEC-004
- **ADR refs**: ADR-MED-002
- **Acceptance Criteria**:
  - Given decrypted copies left in the temporary directory
  - When the application starts
  - Then the directory is emptied
- **Dependencies**: TASK-MED-006
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline); tests: commit 90176e7 (test(lot-A): unit tests for v2 foundations)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-SEC-004: Correct startup maintenance review defects
- **Tier**: M
- **Status**: Done
- **Description**: Keep legacy sources until their row is rewritten, import photos verbatim, never block startup on maintenance failure, run restore recovery first.
- **Requirement refs**: RQ-NFR-005, RQ-SEC-002
- **ADR refs**: ADR-DAT-004, ADR-MED-002
- **Acceptance Criteria**:
  - Given a legacy media file whose import fails
  - When the application starts
  - Then the source file is kept, the failure is not fatal and the application still starts
- **Dependencies**: TASK-SEC-001
- **Assignee**: AI
- **Verification**: Retro-documented: commit 29df2c7 (fix(review): D1 D2 D3 D4 D5 D6 D7 D8 D10 D11 D12 D13, RQ-DET-002, export error codes)
- **Assumptions**: Task reconstructed from the review fix commit; tier M inferred (changes in existing files)
