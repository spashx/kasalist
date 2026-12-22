# PLAN-SCR-002: Main screen v2

## Overview
Delivered v2 main screen: sort control, filters, summary, list/grid layouts, empty state, additive selection, master-detail, desktop shortcuts and backup reminder banner, with the fixes of the v2 independent review.
Legacy: WP-3

## References
- **Requirements**: RQ-SCR-002, RQ-SCR-005, RQ-SCR-006, RQ-SCR-007, RQ-SCR-008, RQ-SCR-009, RQ-SEL-004, RQ-SEL-005, RQ-NFR-003, RQ-NFR-004, RQ-BCK-004, RQ-OBJ-020
- **ADRs**: ADR-SCR-002, ADR-NFR-004

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-SCR-002: Implement sort control
- **Tier**: L
- **Status**: Done
- **Description**: Add the sort menu in the main screen action bar over the sortable properties (DEC-SCR-006, DEC-NFR-019).
- **Requirement refs**: RQ-SCR-002, RQ-SCR-005
- **ADR refs**: ADR-SCR-002, ADR-NFR-004
- **Acceptance Criteria**:
  - Given the main screen
  - When the user picks a sortable property and direction in the action bar sort control
  - Then the list is sorted accordingly
- **Dependencies**: TASK-DET-007, TASK-BCK-004
- **Assignee**: AI
- **Verification**: Retro-documented: commit 1c84119 (feat(WP-3): main screen v2 (sort, filters, summary, list/grid, selection, master-detail, shortcuts))
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-SCR-003: Implement inventory filters
- **Tier**: L
- **Status**: Done
- **Description**: Add category, room and tag filters combined with each other and with the text search (DEC-SCR-006).
- **Requirement refs**: RQ-SCR-007
- **ADR refs**: ADR-SCR-002
- **Acceptance Criteria**:
  - Given active category, room and tag filters and a search text
  - When the list is displayed
  - Then only items satisfying all of them are shown
- **Dependencies**: TASK-SCR-002
- **Assignee**: AI
- **Verification**: Retro-documented: commit 1c84119 (feat(WP-3): main screen v2 (sort, filters, summary, list/grid, selection, master-detail, shortcuts))
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-SCR-004: Display inventory summary
- **Tier**: L
- **Status**: Done
- **Description**: Show the number of displayed items and the total of their values (DEC-SCR-006, DEC-NFR-018).
- **Requirement refs**: RQ-SCR-006
- **ADR refs**: ADR-SCR-002, ADR-NFR-004
- **Acceptance Criteria**:
  - Given displayed items with replacement values, purchase prices or neither
  - When the summary is shown
  - Then it states the item count and the total of replacement value, else purchase price, else zero
- **Dependencies**: TASK-SCR-002
- **Assignee**: AI
- **Verification**: Retro-documented: commit 1c84119 (feat(WP-3): main screen v2 (sort, filters, summary, list/grid, selection, master-detail, shortcuts))
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-SCR-005: Implement grid layout toggle
- **Tier**: L
- **Status**: Done
- **Description**: Add the list/grid layout switch persisted across restarts (DEC-SCR-006).
- **Requirement refs**: RQ-SCR-008
- **ADR refs**: ADR-SCR-002
- **Acceptance Criteria**:
  - Given the list layout
  - When the user switches to grid and restarts the application
  - Then the grid layout is displayed
- **Dependencies**: TASK-SCR-002
- **Assignee**: AI
- **Verification**: Retro-documented: commit 1c84119 (feat(WP-3): main screen v2 (sort, filters, summary, list/grid, selection, master-detail, shortcuts))
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-SCR-006: Implement empty inventory state
- **Tier**: L
- **Status**: Done
- **Description**: Show an empty state explaining the application with a button creating the first item (DEC-SCR-006).
- **Requirement refs**: RQ-SCR-009
- **ADR refs**: ADR-SCR-002
- **Acceptance Criteria**:
  - Given an inventory with no item
  - When the main screen is displayed
  - Then an explanation and a create-first-item button are shown
- **Dependencies**: TASK-SCR-002
- **Assignee**: AI
- **Verification**: Retro-documented: commit 1c84119 (feat(WP-3): main screen v2 (sort, filters, summary, list/grid, selection, master-detail, shortcuts))
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-SCR-007: Make selection additive on displayed items
- **Tier**: L
- **Status**: Done
- **Description**: Apply select-all and criteria selection to displayed items only, adding to the current selection (DEC-SCR-007).
- **Requirement refs**: RQ-SEL-004
- **ADR refs**: ADR-SCR-002
- **Acceptance Criteria**:
  - Given a filtered list with a current selection
  - When the user applies select all
  - Then only displayed items are added to the selection
- **Dependencies**: TASK-SCR-002
- **Assignee**: AI
- **Verification**: Retro-documented: commit 1c84119 (feat(WP-3): main screen v2 (sort, filters, summary, list/grid, selection, master-detail, shortcuts))
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-SCR-008: Implement adaptive master-detail layout
- **Tier**: L
- **Status**: Done
- **Description**: Show the list and the selected item detail side by side from 840 logical pixels (DEC-SCR-005).
- **Requirement refs**: RQ-NFR-003
- **ADR refs**: ADR-SCR-002
- **Acceptance Criteria**:
  - Given a window at least 840 logical pixels wide
  - When the user selects an item
  - Then the list and its detail view are displayed side by side
- **Dependencies**: TASK-SCR-002
- **Assignee**: AI
- **Verification**: Retro-documented: commit 1c84119 (feat(WP-3): main screen v2 (sort, filters, summary, list/grid, selection, master-detail, shortcuts))
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-SCR-009: Implement desktop keyboard shortcuts
- **Tier**: L
- **Status**: Done
- **Description**: Add Ctrl+N, Ctrl+F, Escape, Delete and right-click selection on Windows (DEC-SCR-011).
- **Requirement refs**: RQ-NFR-004, RQ-SEL-005
- **ADR refs**: ADR-SCR-002
- **Acceptance Criteria**:
  - Given the application on Windows
  - When the user presses Ctrl+N, Ctrl+F, Escape or Delete, or right-clicks an item
  - Then a new item opens, search gets focus, selection mode exits, deletion is confirmed, or selection mode starts
- **Dependencies**: TASK-SCR-002
- **Assignee**: AI
- **Verification**: Retro-documented: commit 1c84119 (feat(WP-3): main screen v2 (sort, filters, summary, list/grid, selection, master-detail, shortcuts))
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-SCR-010: Display backup reminder banner
- **Tier**: L
- **Status**: Done
- **Description**: Show the backup reminder card on the main screen with an action leading to backup creation (DEC-BCK-005).
- **Requirement refs**: RQ-BCK-004, RQ-OBJ-020
- **ADR refs**: ADR-SCR-002
- **Acceptance Criteria**:
  - Given an inventory with items and no backup in the last 30 days
  - When the main screen is displayed
  - Then a reminder with an action leading to backup creation is shown
- **Dependencies**: TASK-SCR-002, TASK-BCK-003
- **Assignee**: AI
- **Verification**: Retro-documented: commit 1c84119 (feat(WP-3): main screen v2 (sort, filters, summary, list/grid, selection, master-detail, shortcuts))
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list; warranty indicator in the list (RQ-OBJ-020) attributed to this work package by the legacy status table

### TASK-SCR-011: Ignore shortcuts during text entry
- **Tier**: M
- **Status**: Done
- **Description**: Ignore Delete and Escape while a text field has focus.
- **Requirement refs**: RQ-NFR-004
- **ADR refs**: ADR-SCR-002
- **Acceptance Criteria**:
  - Given a focused text field on Windows
  - When the user presses Delete or Escape
  - Then no item deletion or selection exit is triggered
- **Dependencies**: TASK-SCR-009
- **Assignee**: AI
- **Verification**: Retro-documented: commit 29df2c7 (fix(review): D1 D2 D3 D4 D5 D6 D7 D8 D10 D11 D12 D13, RQ-DET-002, export error codes)
- **Assumptions**: Task reconstructed from the review fix commit; tier M inferred (change in an existing file)
