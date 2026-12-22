# PLAN-DAT-002: Domain repository implementations

## Overview
Delivered v1 repository layer: three Drift DAOs, row/entity naming, static mappers between data and domain, and the domain item validator (DEC-DAT-005..DEC-DAT-008).
Legacy: ADR-004

## References
- **Requirements**: RQ-OBJ-001, RQ-OBJ-002, RQ-OBJ-003, RQ-OBJ-004, RQ-OBJ-010, RQ-TAG-002, RQ-TAG-003
- **ADRs**: ADR-DAT-002

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-DAT-002: Implement repository layer
- **Tier**: L
- **Status**: Done
- **Description**: Implement item, tag and media repositories on three DAOs with static mappers and the item validator (DEC-DAT-005, DEC-DAT-006, DEC-DAT-007, DEC-DAT-008).
- **Requirement refs**: RQ-OBJ-001, RQ-OBJ-002, RQ-OBJ-003, RQ-OBJ-004, RQ-OBJ-010, RQ-TAG-002, RQ-TAG-003
- **ADR refs**: ADR-DAT-002
- **Acceptance Criteria**:
  - Given an item with tags and per-item custom properties
  - When it is saved, read back or deleted through the repositories
  - Then all its properties, tags and custom properties round-trip and mandatory properties cannot be removed
- **Dependencies**: TASK-DAT-001
- **Assignee**: AI
- **Verification**: Retro-documented: no distinct commit; delivered per legacy implementation status (Appendix B of top-level-requirements-ai-reviewed-implementation-status.md, 2026-03-25); v1 history squashed in commit a4de41a (fix sqlcypher bug)
- **Assumptions**: Granularity reconstructed: no phase list in the legacy decision record and v1 history squashed in commit a4de41a; tier L inferred (new public API); dependency inferred
