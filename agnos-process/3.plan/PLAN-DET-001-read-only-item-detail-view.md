# PLAN-DET-001: Read-only item detail view

## Overview
Delivered v2 detail view: read-only item view, full-screen photo viewer, document opening with the OS, duplicate and delete actions, router v2, with the photo viewer entry added by the v2 independent review.
Legacy: WP-5

## References
- **Requirements**: RQ-OBJ-009, RQ-DET-001, RQ-DET-002, RQ-DET-003, RQ-OBJ-016, RQ-OBJ-017, RQ-OBJ-020, RQ-SEC-004
- **ADRs**: ADR-NFR-004, ADR-SCR-002, ADR-MED-002

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-DET-001: Implement router v2
- **Tier**: L
- **Status**: Done
- **Description**: Define the v2 route map with detail, edit and photo viewer routes (DEC-SCR-004).
- **Requirement refs**: RQ-OBJ-009, RQ-DET-001
- **ADR refs**: ADR-SCR-002
- **Acceptance Criteria**:
  - Given an item in the list
  - When the user taps it
  - Then its read-only detail view is displayed, and Edit opens the edit screen
- **Dependencies**: TASK-OBJ-010, TASK-DAT-006, TASK-MED-008, TASK-SEC-004, TASK-LNG-005, TASK-MED-013
- **Assignee**: AI
- **Verification**: Retro-documented: commit 706e6ac (feat(lot-A): shared v2 contracts (routes, document opener, formatters, enum labels, watchItem)); commit 73f76c3 (feat(WP-5): item detail view, photo viewer, document opening, duplicate/delete)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list; route contract delivered first in shared commit 706e6ac; dependency on lot A represented by the last task of each lot A plan

### TASK-DET-002: Implement item detail view
- **Tier**: L
- **Status**: Done
- **Description**: Add the detail pane and screen showing all properties, tags, photos and documents with a warranty badge (DEC-SCR-009).
- **Requirement refs**: RQ-DET-001, RQ-OBJ-020
- **ADR refs**: ADR-SCR-002
- **Acceptance Criteria**:
  - Given an item with a warranty ending within 30 days
  - When its detail view is displayed
  - Then all properties, tags, photos, documents, the actions and the warranty indicator are shown
- **Dependencies**: TASK-DET-001
- **Assignee**: AI
- **Verification**: Retro-documented: commit 73f76c3 (feat(WP-5): item detail view, photo viewer, document opening, duplicate/delete)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-DET-003: Implement document opening
- **Tier**: L
- **Status**: Done
- **Description**: Open a document with the OS default application through a decrypted temporary copy (DEC-NFR-021, DEC-MED-011).
- **Requirement refs**: RQ-DET-003, RQ-SEC-004
- **ADR refs**: ADR-NFR-004, ADR-MED-002
- **Acceptance Criteria**:
  - Given a document in the detail view
  - When the user taps it
  - Then it opens with the OS default application for its type
- **Dependencies**: TASK-DET-002
- **Assignee**: AI
- **Verification**: Retro-documented: commit 706e6ac (feat(lot-A): shared v2 contracts (routes, document opener, formatters, enum labels, watchItem)); commit 73f76c3 (feat(WP-5): item detail view, photo viewer, document opening, duplicate/delete)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list; opener contract delivered first in shared commit 706e6ac

### TASK-DET-004: Implement full-screen photo viewer
- **Tier**: L
- **Status**: Done
- **Description**: Add the photo viewer with zoom and previous/next navigation (DEC-SCR-009).
- **Requirement refs**: RQ-DET-002
- **ADR refs**: ADR-SCR-002
- **Acceptance Criteria**:
  - Given a photo in the detail view
  - When the user taps it
  - Then it is shown full screen with zoom and previous/next navigation
- **Dependencies**: TASK-DET-002
- **Assignee**: AI
- **Verification**: Retro-documented: commit 73f76c3 (feat(WP-5): item detail view, photo viewer, document opening, duplicate/delete)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-DET-005: Implement item duplication
- **Tier**: L
- **Status**: Done
- **Description**: Add the duplicate use case copying everything except the serial number, then open the copy in edit (DEC-NFR-020).
- **Requirement refs**: RQ-OBJ-017
- **ADR refs**: ADR-NFR-004
- **Acceptance Criteria**:
  - Given an item with tags, custom properties and media
  - When the user selects Duplicate
  - Then a copy without serial number, named with a localized copy marker, opens in the edit screen
- **Dependencies**: TASK-DET-002
- **Assignee**: AI
- **Verification**: Retro-documented: commit 73f76c3 (feat(WP-5): item detail view, photo viewer, document opening, duplicate/delete)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-DET-006: Delete item from detail view
- **Tier**: L
- **Status**: Done
- **Description**: Add the Delete action with confirmation in the detail view (DEC-SCR-009).
- **Requirement refs**: RQ-OBJ-016
- **ADR refs**: ADR-SCR-002
- **Acceptance Criteria**:
  - Given an item detail view
  - When the user selects Delete and confirms
  - Then the item is deleted
- **Dependencies**: TASK-DET-002
- **Assignee**: AI
- **Verification**: Retro-documented: commit 73f76c3 (feat(WP-5): item detail view, photo viewer, document opening, duplicate/delete)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-DET-007: Open form photos in viewer
- **Tier**: M
- **Status**: Done
- **Description**: Make photos tapped in the item form open the full-screen viewer.
- **Requirement refs**: RQ-DET-002
- **ADR refs**: ADR-SCR-002
- **Acceptance Criteria**:
  - Given a photo in the item form
  - When the user taps it
  - Then it is shown in the full-screen photo viewer
- **Dependencies**: TASK-DET-004
- **Assignee**: AI
- **Verification**: Retro-documented: commit 29df2c7 (fix(review): D1 D2 D3 D4 D5 D6 D7 D8 D10 D11 D12 D13, RQ-DET-002, export error codes)
- **Assumptions**: Task reconstructed from the review fix commit; tier M inferred (refactoring of existing files)
