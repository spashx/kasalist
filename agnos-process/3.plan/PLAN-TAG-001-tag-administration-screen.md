# PLAN-TAG-001: Tag administration screen

## Overview
Delivered v1 tag management: screen and route, create/rename dialog, deletion with affected item count (DEC-TAG-001..DEC-TAG-006).
Legacy: ADR-010

## References
- **Requirements**: RQ-TAG-001, RQ-TAG-002, RQ-TAG-003, RQ-TAG-004
- **ADRs**: ADR-TAG-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-TAG-001: Implement tag list screen
- **Tier**: M
- **Status**: Done
- **Description**: Add the tag management notifier, the reactive tag list screen, its route and the home app bar entry (DEC-TAG-001, DEC-TAG-002, DEC-TAG-003, DEC-TAG-004).
- **Requirement refs**: RQ-TAG-001, RQ-TAG-002
- **ADR refs**: ADR-TAG-001
- **Acceptance Criteria**:
  - Given existing tags
  - When the user opens the tag management screen from the main screen
  - Then all existing tags are listed
- **Dependencies**: TASK-DAT-002
- **Assignee**: AI
- **Verification**: Retro-documented: no distinct commit; delivered per legacy implementation status (Appendix B of top-level-requirements-ai-reviewed-implementation-status.md, 2026-03-30); v1 history squashed in commit a4de41a (fix sqlcypher bug)
- **Assumptions**: Task = legacy phase 1; v1 history squashed in commit a4de41a; tier M inferred (new files in one module); dependency inferred

### TASK-TAG-002: Implement tag edit dialog
- **Tier**: M
- **Status**: Done
- **Description**: Add the create and rename dialog showing the number of affected items before renaming (DEC-TAG-005).
- **Requirement refs**: RQ-TAG-002, RQ-TAG-003
- **ADR refs**: ADR-TAG-001
- **Acceptance Criteria**:
  - Given a tag used by items
  - When the user renames it
  - Then the number of affected items is displayed before the change is applied
- **Dependencies**: TASK-TAG-001
- **Assignee**: AI
- **Verification**: Retro-documented: no distinct commit; delivered per legacy implementation status (Appendix B of top-level-requirements-ai-reviewed-implementation-status.md, 2026-03-30); v1 history squashed in commit a4de41a (fix sqlcypher bug)
- **Assumptions**: Task = legacy phase 2; v1 history squashed in commit a4de41a; tier M inferred (new file)

### TASK-TAG-003: Implement tag deletion confirmation
- **Tier**: M
- **Status**: Done
- **Description**: Add the deletion dialog with the affected item count; confirmed deletion removes the tag from all items (DEC-TAG-006).
- **Requirement refs**: RQ-TAG-002, RQ-TAG-003, RQ-TAG-004
- **ADR refs**: ADR-TAG-001
- **Acceptance Criteria**:
  - Given a tag used by items
  - When the user deletes it and confirms the dialog showing the affected item count
  - Then the tag is deleted and silently removed from every item
- **Dependencies**: TASK-TAG-002
- **Assignee**: AI
- **Verification**: Retro-documented: no distinct commit; delivered per legacy implementation status (Appendix B of top-level-requirements-ai-reviewed-implementation-status.md, 2026-03-30); v1 history squashed in commit a4de41a (fix sqlcypher bug)
- **Assumptions**: Task = legacy phase 3; v1 history squashed in commit a4de41a; tier M inferred (new file)
