# PLAN-EXP-002: ZIP archive save location

## Overview
Delivered v1 amendment of the ZIP export: native save dialog with a documents/home folder fallback (DEC-EXP-007..DEC-EXP-011).
Legacy: ADR-012

## References
- **Requirements**: RQ-EXP-002
- **ADRs**: ADR-EXP-002, ADR-EXP-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-EXP-004: Implement archive save location dialog
- **Tier**: L
- **Status**: Done
- **Description**: Add the save location service with file_picker and path_provider fallback, the targetPath ZIP parameter and the dialog-fallback-write orchestration (DEC-EXP-007, DEC-EXP-008, DEC-EXP-009, DEC-EXP-010, DEC-EXP-011).
- **Requirement refs**: RQ-EXP-002
- **ADR refs**: ADR-EXP-002, ADR-EXP-001
- **Acceptance Criteria**:
  - Given a ZIP export
  - When the archive is written
  - Then the user chooses the location in the OS file manager, otherwise the archive goes to the documents or home folder
- **Dependencies**: TASK-EXP-002
- **Assignee**: AI
- **Verification**: Retro-documented: no distinct commit; delivered per legacy implementation status (Appendix B of top-level-requirements-ai-reviewed-implementation-status.md, 2026-03-31); v1 history squashed in commit a4de41a (fix sqlcypher bug)
- **Assumptions**: Task = legacy phase 4; v1 history squashed in commit a4de41a; tier L inferred (public interface change); legacy record status was still Proposed while the implementation status marks it delivered
