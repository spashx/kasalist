# PLAN-TAG-002: Tag name uniqueness with usage counts

## Overview
Delivered v2 tag integrity: rejection of duplicate tag names and per-tag usage counts (DEC-SCR-012).
Legacy: WP-2

## References
- **Requirements**: RQ-TAG-005, RQ-TAG-006
- **ADRs**: ADR-SCR-002

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-TAG-004: Enforce unique tag names
- **Tier**: M
- **Status**: Done
- **Description**: Reject a created or renamed tag whose trimmed name equals another tag case-insensitively, in the dialog and the picker (DEC-SCR-012).
- **Requirement refs**: RQ-TAG-005
- **ADR refs**: ADR-SCR-002
- **Acceptance Criteria**:
  - Given an existing tag 'Kitchen'
  - When the user creates or renames a tag to ' kitchen '
  - Then the change is rejected with an error message
- **Dependencies**: TASK-OBJ-010, TASK-DAT-006, TASK-MED-008, TASK-SEC-004, TASK-LNG-005, TASK-MED-013
- **Assignee**: AI
- **Verification**: Retro-documented: commit 559bf5d (feat(WP-2): tag integrity and usage counts)
- **Assumptions**: Tier inherited from the legacy work package (M); task split from the work package title; dependency on lot A represented by the last task of each lot A plan

### TASK-TAG-005: Display tag usage counts
- **Tier**: M
- **Status**: Done
- **Description**: Show on the tag management screen the number of items using each tag (DEC-SCR-012).
- **Requirement refs**: RQ-TAG-006
- **ADR refs**: ADR-SCR-002
- **Acceptance Criteria**:
  - Given tags used by items
  - When the tag management screen is displayed
  - Then each tag shows the number of items using it
- **Dependencies**: TASK-OBJ-010, TASK-DAT-006, TASK-MED-008, TASK-SEC-004, TASK-LNG-005, TASK-MED-013
- **Assignee**: AI
- **Verification**: Retro-documented: commit 559bf5d (feat(WP-2): tag integrity and usage counts)
- **Assumptions**: Tier inherited from the legacy work package (M)
