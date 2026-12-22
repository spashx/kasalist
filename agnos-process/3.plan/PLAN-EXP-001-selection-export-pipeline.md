# PLAN-EXP-001: Selection export pipeline

## Overview
Delivered v1 export of a selection as PDF report or ZIP archive, and native sharing of the result (DEC-EXP-001..DEC-EXP-006).
Legacy: ADR-011

## References
- **Requirements**: RQ-EXP-001, RQ-EXP-002, RQ-EXP-003
- **ADRs**: ADR-EXP-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-EXP-001: Implement PDF report export
- **Tier**: L
- **Status**: Done
- **Description**: Add the pdf dependency, the PDF export service and provider, the export notifier, screen, route and selection app bar entry (DEC-EXP-001, DEC-EXP-002, DEC-EXP-003, DEC-EXP-004, DEC-EXP-005, DEC-EXP-006).
- **Requirement refs**: RQ-EXP-001
- **ADR refs**: ADR-EXP-001
- **Acceptance Criteria**:
  - Given a selection of items
  - When the user exports it as PDF
  - Then a PDF report with the item photos and all properties is generated
- **Dependencies**: TASK-SEL-001
- **Assignee**: AI
- **Verification**: Retro-documented: no distinct commit; delivered per legacy implementation status (Appendix B of top-level-requirements-ai-reviewed-implementation-status.md, 2026-03-30); v1 history squashed in commit a4de41a (fix sqlcypher bug)
- **Assumptions**: Task = legacy phase 1; v1 history squashed in commit a4de41a; tier L inferred (new dependency); dependency inferred (selection app bar entry)

### TASK-EXP-002: Implement ZIP archive export
- **Tier**: L
- **Status**: Done
- **Description**: Add the archive dependency, the ZIP export service holding the PDF and the media files, and the Export ZIP action.
- **Requirement refs**: RQ-EXP-002
- **ADR refs**: ADR-EXP-001
- **Acceptance Criteria**:
  - Given a selection of items with media
  - When the user exports it as ZIP
  - Then an archive containing the PDF report and all associated media files is generated
- **Dependencies**: TASK-EXP-001
- **Assignee**: AI
- **Verification**: Retro-documented: no distinct commit; delivered per legacy implementation status (Appendix B of top-level-requirements-ai-reviewed-implementation-status.md, 2026-03-31); v1 history squashed in commit a4de41a (fix sqlcypher bug)
- **Assumptions**: Task = legacy phase 2; v1 history squashed in commit a4de41a; tier L inferred (new dependency)

### TASK-EXP-003: Implement native file sharing
- **Tier**: L
- **Status**: Done
- **Description**: Add share_plus, the share service and the Share action for the generated PDF or ZIP.
- **Requirement refs**: RQ-EXP-003
- **ADR refs**: ADR-EXP-001
- **Acceptance Criteria**:
  - Given a generated PDF or ZIP
  - When the user selects Share
  - Then the native OS share mechanism is opened with that file
- **Dependencies**: TASK-EXP-002
- **Assignee**: AI
- **Verification**: Retro-documented: no distinct commit; delivered per legacy implementation status (Appendix B of top-level-requirements-ai-reviewed-implementation-status.md, 2026-03-31); v1 history squashed in commit a4de41a (fix sqlcypher bug)
- **Assumptions**: Task = legacy phase 3; v1 history squashed in commit a4de41a; tier L inferred (new dependency)
