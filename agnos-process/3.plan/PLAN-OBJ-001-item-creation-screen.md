# PLAN-OBJ-001: Item creation screen

## Overview
Delivered v1 item creation: sort-aware home list, item form controller and inline tag picker (DEC-OBJ-001..DEC-OBJ-004).
Legacy: ADR-005

## References
- **Requirements**: RQ-OBJ-005, RQ-OBJ-006, RQ-OBJ-007, RQ-OBJ-008, RQ-SCR-001, RQ-SCR-002, RQ-SCR-003
- **ADRs**: ADR-OBJ-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-OBJ-001: Implement item creation interface
- **Tier**: L
- **Status**: Done
- **Description**: Implement the home item list, the creation form and the tag picker (DEC-OBJ-001, DEC-OBJ-002, DEC-OBJ-003, DEC-OBJ-004).
- **Requirement refs**: RQ-OBJ-005, RQ-OBJ-006, RQ-OBJ-007, RQ-OBJ-008, RQ-SCR-001, RQ-SCR-002, RQ-SCR-003
- **ADR refs**: ADR-OBJ-001
- **Acceptance Criteria**:
  - Given the main screen sorted by name ascending
  - When the user creates an item with all mandatory properties and a tag
  - Then the item is saved and appears with its thumbnail and name at its sort position
- **Dependencies**: TASK-DAT-002
- **Assignee**: AI
- **Verification**: Retro-documented: no distinct commit; delivered per legacy implementation status (Appendix B of top-level-requirements-ai-reviewed-implementation-status.md, 2026-03-26); v1 history squashed in commit a4de41a (fix sqlcypher bug)
- **Assumptions**: Granularity reconstructed: no phase list in the legacy decision record and v1 history squashed in commit a4de41a; tier L inferred (domain and presentation layers); dependency inferred
