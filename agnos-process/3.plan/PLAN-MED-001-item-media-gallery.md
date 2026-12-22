# PLAN-MED-001: Item media gallery

## Overview
Delivered v1 media acquisition: photo and document pickers with camera detection, gallery grid, gallery edit mode with batch deletion (DEC-MED-001..DEC-MED-006).
Legacy: ADR-009

## References
- **Requirements**: RQ-MED-001, RQ-MED-002, RQ-MED-003, RQ-MED-004
- **ADRs**: ADR-MED-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-MED-001: Implement media picking
- **Tier**: L
- **Status**: Done
- **Description**: Add image_picker and file_picker, the picker service, the photo source sheet, the main photo picker and the gallery (DEC-MED-001, DEC-MED-002, DEC-MED-003, DEC-MED-004, DEC-MED-005).
- **Requirement refs**: RQ-MED-001, RQ-MED-002, RQ-MED-003
- **ADR refs**: ADR-MED-001
- **Acceptance Criteria**:
  - Given the item form
  - When the user adds a photo or a document
  - Then photos come from the camera (only when one is detected) or the file system, documents only from the file system
- **Dependencies**: TASK-OBJ-002
- **Assignee**: AI
- **Verification**: Retro-documented: no distinct commit; delivered per legacy implementation status (Appendix B of top-level-requirements-ai-reviewed-implementation-status.md, 2026-03-29); v1 history squashed in commit a4de41a (fix sqlcypher bug)
- **Assumptions**: Task = legacy phase 1; v1 history squashed in commit a4de41a; tier L inferred (new dependencies); dependency inferred

### TASK-MED-002: Implement gallery batch deletion
- **Tier**: M
- **Status**: Done
- **Description**: Add the gallery edit mode with checkboxes and confirmed deletion of the selected media (DEC-MED-006).
- **Requirement refs**: RQ-MED-004
- **ADR refs**: ADR-MED-001
- **Acceptance Criteria**:
  - Given an item with photos and documents
  - When the user activates the gallery edit mode
  - Then a checkbox is shown on each thumbnail and the checked media can be deleted
- **Dependencies**: TASK-MED-001
- **Assignee**: AI
- **Verification**: Retro-documented: no distinct commit; delivered per legacy implementation status (Appendix B of top-level-requirements-ai-reviewed-implementation-status.md, 2026-03-29); v1 history squashed in commit a4de41a (fix sqlcypher bug)
- **Assumptions**: Task = legacy phase 2; v1 history squashed in commit a4de41a; tier M inferred (one widget module)
