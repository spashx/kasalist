# PLAN-MIG-011: Missing requirement tests

## Overview
Tests for the two requirements that REQUIREMENT-STATUS.md lists as implemented but cited by no test (RQ-MED-004,
RQ-TAG-003), then update of CHECKPOINT-MIG-003. Reading the code before writing the RQ-MED-004 test (project
rule "Code claims need evidence") showed that the gallery checkbox edit mode of RQ-MED-004 (v1.1) and DEC-MED-006
is no longer coded: each extra photo and each document has its own delete button confirmed by a dialog, and the
main photo can only be replaced. Under RQ-MIG-008 (code > v1) the requirement is aligned with the code; the
decision level was already settled (ADR-MED-001 records DEC-MED-006 as superseded by DEC-SCR-010).

## References
- **Requirements**: RQ-MED-004, RQ-MED-006, RQ-TAG-003, RQ-MIG-008
- **ADRs**: ADR-MED-001 (DEC-MED-006), ADR-TAG-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-MIG-050: Align media deletion with code
- **Tier**: M
- **Status**: Done
- **Description**: Amend RQ-MED-004 to the coded per-media deletion (delete button on each extra photo and document, confirmation dialog, main photo replaced not deleted) and add widget tests of it.
- **Requirement refs**: RQ-MED-004, RQ-MED-006, RQ-MIG-008
- **ADR refs**: ADR-MED-001 (DEC-MED-006)
- **Acceptance Criteria**:
  - Given an item form with a main photo, an extra photo and a document
  - When the user taps Delete on the extra photo or the document and confirms
  - Then that media is removed from the item draft
  - And when the user cancels, the media stays
  - And the main photo offers no delete button
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: Code read: no checkbox or edit mode in photos_section.dart / documents_section.dart (grep 0); delete `IconButton` with tooltip Delete on extra photos (L286-288) and documents (L132-133), `confirmMediaDeletion` before `removeMediaAttachment`; `_MainPhoto` has only onTap/onReplace. Re-tiered L -> M: ADR-MED-001 already records DEC-MED-006 superseded by DEC-SCR-010, so no decision is amended. RQ-MED-004 title, statement, rationale and criteria aligned; ADR-MED-001 table row updated. New group in `item_form_screen_test.dart`: 3 tests (delete confirmed for photo and document, cancel keeps, main photo has no delete) green at first run (existing behaviour); file 13 passed.
- **Assumptions**: None

### TASK-MIG-051: Test tag impact counts
- **Tier**: M
- **Status**: Done
- **Description**: Add widget tests showing that the rename and delete dialogs of a used tag state the number of affected items and change nothing before confirmation.
- **Requirement refs**: RQ-TAG-003
- **ADR refs**: ADR-TAG-001
- **Acceptance Criteria**:
  - Given a tag used by 1 item
  - When the user asks to rename or to delete it
  - Then the dialog states that 1 item is affected
  - And when the user cancels, the tag is unchanged
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: Code read: `_onRenameTag` fetches `getItemCountForTag` and passes it to `showTagEditDialog` (warning `tagEditAffected` when > 0); `showTagDeleteDialog` shows `tagDeleteUsed` with the count before confirmation. New group in `tag_management_screen_test.dart`: rename and delete of "Apple" (used by 1 item) show "This tag is used by 1 item." / "Deleting “Apple” will remove it from 1 item. This cannot be undone.", cancel leaves the tag; file 5 passed. Full run: `flutter analyze` No issues found; `flutter test` 586 passed, 0 skipped, 0 failed; audit 0 declaration without RQ. REQUIREMENT-STATUS.md regenerated: 103 product RQs implemented and tested, 1 implemented as a test, 8 process.
- **Assumptions**: None

### TASK-MIG-052: Update session checkpoint
- **Tier**: S
- **Status**: Not Started
- **Description**: Update CHECKPOINT-MIG-003 with PLAN-MIG-010 and PLAN-MIG-011, and delete it if no open point remains.
- **Requirement refs**: RQ-MIG-008
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the open points of CHECKPOINT-MIG-003
  - When the checkpoint is updated
  - Then covered points are removed, and the file is deleted only if none remains
- **Dependencies**: TASK-MIG-050, TASK-MIG-051
- **Assignee**: AI
- **Verification**: N/A (Tier S)
- **Assumptions**: None
