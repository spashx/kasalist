# PLAN-OBJ-004: Item form v2

## Overview
Delivered v2 item form: sectioned cards, new fields, deferred validation display, unsaved-changes guard, multi-pick, main photo choice and document types, with the fixes of the v2 independent review (DEC-SCR-010).
Legacy: WP-4

## References
- **Requirements**: RQ-OBJ-012, RQ-OBJ-013, RQ-OBJ-014, RQ-OBJ-015, RQ-OBJ-018, RQ-OBJ-019, RQ-OBJ-001, RQ-MED-006, RQ-MED-008, RQ-MED-009, RQ-MED-010
- **ADRs**: ADR-SCR-002, ADR-MED-002, ADR-LNG-001, ADR-NFR-004

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-OBJ-011: Split item form into sections
- **Tier**: L
- **Status**: Done
- **Description**: Rebuild the item form as section cards with category and room suggestions (DEC-SCR-010).
- **Requirement refs**: RQ-OBJ-001, RQ-OBJ-018
- **ADR refs**: ADR-SCR-002
- **Acceptance Criteria**:
  - Given the item form
  - When the user enters a category or a room
  - Then values already used and, for the category, predefined localized categories are suggested
- **Dependencies**: TASK-OBJ-010, TASK-DAT-006, TASK-MED-008, TASK-SEC-004, TASK-LNG-005, TASK-MED-013
- **Assignee**: AI
- **Verification**: Retro-documented: commit 72d0c51 (feat(WP-4): item form v2 (sectioned cards, validation display, dirty guard, media))
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list; dependency on lot A represented by the last task of each lot A plan

### TASK-OBJ-012: Add insurance property fields
- **Tier**: L
- **Status**: Done
- **Description**: Add brand, model, money, place, room, condition, warranty and notes fields with money validation (DEC-SCR-010, DEC-NFR-016).
- **Requirement refs**: RQ-OBJ-001, RQ-OBJ-019
- **ADR refs**: ADR-SCR-002, ADR-NFR-004
- **Acceptance Criteria**:
  - Given the item form
  - When the user enters an amount with three decimals
  - Then the amount is rejected with an error message
- **Dependencies**: TASK-OBJ-011
- **Assignee**: AI
- **Verification**: Retro-documented: commit 72d0c51 (feat(WP-4): item form v2 (sectioned cards, validation display, dirty guard, media))
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-OBJ-013: Defer validation error display
- **Tier**: L
- **Status**: Done
- **Description**: Show mandatory field errors only after modification or a save attempt, keeping Save enabled (DEC-SCR-010, DEC-LNG-003).
- **Requirement refs**: RQ-OBJ-012, RQ-OBJ-014, RQ-OBJ-015
- **ADR refs**: ADR-SCR-002, ADR-LNG-001
- **Acceptance Criteria**:
  - Given a new item form with missing mandatory data
  - When the user activates Save
  - Then all validation errors are displayed and the item is not saved
- **Dependencies**: TASK-OBJ-011
- **Assignee**: AI
- **Verification**: Retro-documented: commit 72d0c51 (feat(WP-4): item form v2 (sectioned cards, validation display, dirty guard, media))
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-OBJ-014: Guard unsaved form changes
- **Tier**: L
- **Status**: Done
- **Description**: Ask for confirmation before discarding unsaved changes of the item form (DEC-SCR-010).
- **Requirement refs**: RQ-OBJ-013
- **ADR refs**: ADR-SCR-002
- **Acceptance Criteria**:
  - Given an item form with unsaved changes
  - When the user leaves it
  - Then a confirmation is requested before discarding
- **Dependencies**: TASK-OBJ-011
- **Assignee**: AI
- **Verification**: Retro-documented: commit 72d0c51 (feat(WP-4): item form v2 (sectioned cards, validation display, dirty guard, media))
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-OBJ-015: Implement multiple media picking
- **Tier**: L
- **Status**: Done
- **Description**: Allow several photos or documents in one file-system picker operation (DEC-SCR-010, DEC-MED-012).
- **Requirement refs**: RQ-MED-008
- **ADR refs**: ADR-SCR-002, ADR-MED-002
- **Acceptance Criteria**:
  - Given the item form
  - When the user picks several photos in one picker operation
  - Then all of them are added to the item
- **Dependencies**: TASK-OBJ-011
- **Assignee**: AI
- **Verification**: Retro-documented: commit 72d0c51 (feat(WP-4): item form v2 (sectioned cards, validation display, dirty guard, media))
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-OBJ-016: Implement main photo selection
- **Tier**: L
- **Status**: Done
- **Description**: Let any additional photo become the main photo, the previous one becoming additional (DEC-SCR-010).
- **Requirement refs**: RQ-MED-009
- **ADR refs**: ADR-SCR-002
- **Acceptance Criteria**:
  - Given an item with additional photos
  - When the user sets one as main
  - Then it becomes the main photo and the previous main photo becomes additional
- **Dependencies**: TASK-OBJ-011
- **Assignee**: AI
- **Verification**: Retro-documented: commit 72d0c51 (feat(WP-4): item form v2 (sectioned cards, validation display, dirty guard, media))
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-OBJ-017: Implement document type assignment
- **Tier**: L
- **Status**: Done
- **Description**: Let the user assign a type to each document, default other, displayed next to it (DEC-SCR-010).
- **Requirement refs**: RQ-MED-010
- **ADR refs**: ADR-SCR-002
- **Acceptance Criteria**:
  - Given a document attached to an item
  - When the user assigns the type invoice
  - Then the type is displayed next to the document
- **Dependencies**: TASK-OBJ-011
- **Assignee**: AI
- **Verification**: Retro-documented: commit 72d0c51 (feat(WP-4): item form v2 (sectioned cards, validation display, dirty guard, media))
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-OBJ-018: Report media import failures
- **Tier**: M
- **Status**: Done
- **Description**: Show import failures in a snack bar and delete media imported after the form was discarded.
- **Requirement refs**: RQ-MED-006
- **ADR refs**: ADR-MED-002
- **Acceptance Criteria**:
  - Given a media import that fails or ends after the form was discarded
  - When the import completes
  - Then the failure is reported and the late file is deleted
- **Dependencies**: TASK-OBJ-015
- **Assignee**: AI
- **Verification**: Retro-documented: commit 29df2c7 (fix(review): D1 D2 D3 D4 D5 D6 D7 D8 D10 D11 D12 D13, RQ-DET-002, export error codes)
- **Assumptions**: Task reconstructed from the review fix commit; tier M inferred (changes in existing files)
