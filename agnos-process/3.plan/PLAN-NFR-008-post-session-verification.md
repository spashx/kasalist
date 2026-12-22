# PLAN-NFR-008: Post-session verification

## Overview
Open points that only the session checkpoints held (CHECKPOINT-MIG-003, CHECKPOINT-YOL-001, CHECKPOINT-YOL-002),
turned into tasks so that the checkpoints could be removed (stakeholder request, session YOL; the removed files stay in
the git history).

## References
- **Requirements**: RQ-MED-003, RQ-MED-013, RQ-MED-014, RQ-EXP-011, RQ-DET-007, RQ-NFR-001, RQ-NFR-007, RQ-NFR-008, RQ-MIG-005
- **ADRs**: ADR-MED-003, ADR-EXP-004, ADR-DET-002, ADR-NFR-005

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-NFR-018: Verify session features on devices
- **Tier**: S
- **Status**: Not Started
- **Description**: Check on a real Android phone and a real Windows PC the behaviours that the container could not run.
- **Requirement refs**: RQ-MED-003, RQ-MED-013, RQ-MED-014, RQ-EXP-011, RQ-DET-007, RQ-NFR-007, RQ-NFR-008
- **ADR refs**: ADR-MED-003, ADR-EXP-004, ADR-DET-002, ADR-NFR-005
- **Acceptance Criteria**:
  - Given the release builds of main on Android and Windows
  - When the tester shares an image and a PDF into the app (cold start, app running, app locked), drops files on the item form on Windows, exports a report with a PDF invoice, swipes between item details, uses the keyboard shortcuts, leaves through the launcher while the camera is open, and opens the document picker
  - Then shares and drops attach the files, invoice annexes are rendered by pdfx, swipe and shortcuts work, the singleTask side effect is noted, the picker initial folder is noted, and the app is named KasaList with its data kept after an in-place upgrade
- **Dependencies**: None
- **Assignee**: Human
- **Verification**: Pending
- **Assumptions**: Pending

### TASK-NFR-019: Regenerate requirement status table
- **Tier**: S
- **Status**: Not Started
- **Description**: Regenerate agnos-process/REQUIREMENT-STATUS.md so that it lists the requirements added in session YOL with their implementation and test status.
- **Requirement refs**: RQ-MIG-005
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the requirements of agnos-process/1.requirements
  - When the status table is regenerated
  - Then every RQ ID of the index appears once with its source and test file counts
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: Pending
- **Assumptions**: Pending
