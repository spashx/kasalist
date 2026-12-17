# PLAN-SCR-001: Main screen text search

## Overview
Delivered v1 text search over all item properties and tag names (DEC-SCR-001..DEC-SCR-003).
Legacy: ADR-008

## References
- **Requirements**: RQ-SCR-004
- **ADRs**: ADR-SCR-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-SCR-001: Implement text search
- **Tier**: M
- **Status**: Done
- **Description**: Add the search notifier, the search bar and client-side filtering with tag name resolution (DEC-SCR-001, DEC-SCR-002, DEC-SCR-003).
- **Requirement refs**: RQ-SCR-004
- **ADR refs**: ADR-SCR-001
- **Acceptance Criteria**:
  - Given items with various properties and tags
  - When the user types text in the search bar
  - Then only items whose properties or tags match the text are displayed
- **Dependencies**: TASK-OBJ-001
- **Assignee**: AI
- **Verification**: Retro-documented: no distinct commit; delivered per legacy implementation status (Appendix B of top-level-requirements-ai-reviewed-implementation-status.md, 2026-03-29); v1 history squashed in commit a4de41a (fix sqlcypher bug)
- **Assumptions**: Granularity reconstructed: no phase list in the legacy decision record and v1 history squashed in commit a4de41a; tier M inferred (presentation module); dependency inferred
