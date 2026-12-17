# PLAN-ABT-001: Application information dialog

## Overview
Delivered v1 About dialog built on showAboutDialog with runtime package metadata (DEC-ABT-001..DEC-ABT-004).
Legacy: ADR-014

## References
- **Requirements**: RQ-ABT-001
- **ADRs**: ADR-ABT-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-ABT-001: Implement application information dialog
- **Tier**: L
- **Status**: Done
- **Description**: Add package_info_plus, the About dialog with its string constants and the home app bar entry (DEC-ABT-001, DEC-ABT-002, DEC-ABT-003, DEC-ABT-004).
- **Requirement refs**: RQ-ABT-001
- **ADR refs**: ADR-ABT-001
- **Acceptance Criteria**:
  - Given the main screen
  - When the user opens the About dialog
  - Then it shows the application name, package identifier, version, author, licence and the AI-generation statement
- **Dependencies**: TASK-NFR-001
- **Assignee**: AI
- **Verification**: Retro-documented: no distinct commit; delivered per legacy implementation status (Appendix B of top-level-requirements-ai-reviewed-implementation-status.md, 2026-03-31); v1 history squashed in commit a4de41a (fix sqlcypher bug)
- **Assumptions**: Granularity reconstructed: no phase list in the legacy decision record and v1 history squashed in commit a4de41a; tier L inferred (new dependency); legacy record status was still Proposed while the implementation status marks it delivered
