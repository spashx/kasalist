# PLAN-NFR-002: Material 3 visual theme

## Overview
Delivered v1 visual theme: Material 3 colour scheme, typography, component styling and system dark mode (DEC-NFR-012..DEC-NFR-015).
Legacy: ADR-013

## References
- **Requirements**: RQ-NFR-002
- **ADRs**: ADR-NFR-003

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-NFR-002: Configure Material 3 theme
- **Tier**: M
- **Status**: Done
- **Description**: Set the full ThemeData of the application with seed colour, typography, component styles and ThemeMode.system (DEC-NFR-012, DEC-NFR-013, DEC-NFR-014, DEC-NFR-015).
- **Requirement refs**: RQ-NFR-002
- **ADR refs**: ADR-NFR-003
- **Acceptance Criteria**:
  - Given the operating system in light or dark mode
  - When any screen is displayed
  - Then it uses the Material 3 colour scheme, typography and component styling of the matching mode
- **Dependencies**: TASK-NFR-001
- **Assignee**: AI
- **Verification**: Retro-documented: no distinct commit; delivered per legacy implementation status (Appendix B of top-level-requirements-ai-reviewed-implementation-status.md, 2026-03-31); v1 history squashed in commit a4de41a (fix sqlcypher bug)
- **Assumptions**: Task = legacy implementation steps 1-4 (one phase); v1 history squashed in commit a4de41a; tier M inferred (more than 5 lines, no new file); legacy record status was still Proposed while the implementation status marks it delivered
