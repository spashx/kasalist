# PLAN-EXP-003: Export flow v2

## Overview
Delivered v2 export: format choice, result actions Share / Save as / Open, insurance-grade PDF report and ZIP fixes, with the fixes of the v2 independent review (DEC-SCR-008, DEC-EXP-012..DEC-EXP-014).
Legacy: WP-6

## References
- **Requirements**: RQ-EXP-001, RQ-EXP-002, RQ-EXP-003, RQ-EXP-004, RQ-EXP-005, RQ-EXP-006, RQ-EXP-007, RQ-EXP-008, RQ-SEC-004, RQ-LNG-001
- **ADRs**: ADR-SCR-002, ADR-EXP-003, ADR-MED-002, ADR-NFR-004

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-EXP-005: Implement export flow v2
- **Tier**: L
- **Status**: Done
- **Description**: Add the format choice sheet, progress dialog and result sheet with Share, Save as and Open, exiting selection mode (DEC-SCR-008, DEC-MED-011).
- **Requirement refs**: RQ-EXP-004, RQ-EXP-006, RQ-EXP-002, RQ-EXP-003, RQ-SEC-004
- **ADR refs**: ADR-SCR-002, ADR-MED-002
- **Acceptance Criteria**:
  - Given a selection of items
  - When the user requests an export
  - Then a PDF or ZIP choice is asked first, then Share, Save as and Open are offered and selection mode exits
- **Dependencies**: TASK-OBJ-010, TASK-DAT-006, TASK-MED-008, TASK-SEC-004, TASK-LNG-005, TASK-MED-013
- **Assignee**: AI
- **Verification**: Retro-documented: commit 77b4ec8 (feat: export flow entry-point contract (RQ-EXP-004, D-104)); commit 6563475 (feat(WP-6): export flow v2, insurance PDF report v2, ZIP in temp dir)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package title; entry-point contract delivered first in commit 77b4ec8; dependency on lot A represented by the last task of each lot A plan

### TASK-EXP-006: Implement insurance PDF report
- **Tier**: L
- **Status**: Done
- **Description**: Produce the cover, summary table with totals and per-item sections, localized with an embedded font and 1600 px photos (DEC-EXP-012, DEC-EXP-013, DEC-EXP-014, DEC-NFR-018).
- **Requirement refs**: RQ-EXP-001, RQ-EXP-007, RQ-EXP-008
- **ADR refs**: ADR-EXP-003, ADR-NFR-004
- **Acceptance Criteria**:
  - Given a selection and owner information
  - When the PDF report is generated
  - Then it holds a cover, a summary table with both totals and one section per item, in the active language with photos at most 1600 px
- **Dependencies**: TASK-EXP-005
- **Assignee**: AI
- **Verification**: Retro-documented: commit 6563475 (feat(WP-6): export flow v2, insurance PDF report v2, ZIP in temp dir)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package title

### TASK-EXP-007: Write ZIP archive in temporary directory
- **Tier**: L
- **Status**: Done
- **Description**: Place the PDF at the archive root, generate it within the ZIP export and write the archive in the temporary directory.
- **Requirement refs**: RQ-EXP-002, RQ-EXP-005, RQ-SEC-004
- **ADR refs**: ADR-SCR-002, ADR-MED-002
- **Acceptance Criteria**:
  - Given a ZIP export
  - When the archive is generated
  - Then it contains its own PDF at the root and is written in the temporary directory
- **Dependencies**: TASK-EXP-006
- **Assignee**: AI
- **Verification**: Retro-documented: commit 6563475 (feat(WP-6): export flow v2, insurance PDF report v2, ZIP in temp dir)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package title; Android Save as fix included per the commit body

### TASK-EXP-008: Correct export review defects
- **Tier**: M
- **Status**: Done
- **Description**: Sanitise '.', '..' and empty ZIP entry names and replace export errors by localized codes.
- **Requirement refs**: RQ-EXP-005, RQ-LNG-001
- **ADR refs**: ADR-SCR-002
- **Acceptance Criteria**:
  - Given an item named '..'
  - When it is exported as ZIP
  - Then the archive entry name is sanitised
- **Dependencies**: TASK-EXP-007
- **Assignee**: AI
- **Verification**: Retro-documented: commit 29df2c7 (fix(review): D1 D2 D3 D4 D5 D6 D7 D8 D10 D11 D12 D13, RQ-DET-002, export error codes)
- **Assumptions**: Task reconstructed from the review fix commit; tier M inferred (changes in existing files)
