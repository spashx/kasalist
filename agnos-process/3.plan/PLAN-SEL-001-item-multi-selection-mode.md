# PLAN-SEL-001: Item multi-selection mode

## Overview
Delivered v1 multi-selection: selection state, selection app bar, deletion confirmation with count, criteria-based selection (DEC-SEL-001..DEC-SEL-004).
Legacy: ADR-007

## References
- **Requirements**: RQ-SEL-001, RQ-SEL-002, RQ-SEL-003, RQ-OBJ-010, RQ-OBJ-011
- **ADRs**: ADR-SEL-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-SEL-001: Implement multi-selection interface
- **Tier**: M
- **Status**: Done
- **Description**: Add the selection notifier, the selection app bar, the counted deletion dialog and the filter-select sheet (DEC-SEL-001, DEC-SEL-002, DEC-SEL-003, DEC-SEL-004).
- **Requirement refs**: RQ-SEL-001, RQ-SEL-002, RQ-SEL-003, RQ-OBJ-010, RQ-OBJ-011
- **ADR refs**: ADR-SEL-001
- **Acceptance Criteria**:
  - Given the item list
  - When the user long-presses an item, selects by criteria, then requests deletion
  - Then selection mode starts, a confirmation states the item count before deletion, and Cancel clears the selection
- **Dependencies**: TASK-OBJ-001
- **Assignee**: AI
- **Verification**: Retro-documented: no distinct commit; delivered per legacy implementation status (Appendix B of top-level-requirements-ai-reviewed-implementation-status.md, 2026-03-29); v1 history squashed in commit a4de41a (fix sqlcypher bug)
- **Assumptions**: Granularity reconstructed: no phase list in the legacy decision record and v1 history squashed in commit a4de41a; tier M inferred (presentation module); dependency inferred
