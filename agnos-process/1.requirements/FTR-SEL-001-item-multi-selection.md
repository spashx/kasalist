# FTR-SEL-001: Item multi-selection

## Overview
Multi-selection of items on the main screen, used to delete (FTR-OBJ-001) or export (FTR-EXP-001) several
items at once: entry by long press or right click, cancellation, and batch selection by criteria applied to
the displayed items, and batch assignment of a room, a category or a tag. Covers RQ-SEL-001 to RQ-SEL-006.

Legacy: top-level-requirements-ai-reviewed.md v3.0 sections 2.6, 4.3; top-level-requirements.draft.md section 2.6; features-v2.md FEAT-08, FEAT-17; functional-analysis-v1.fr.md B14, section 4 (Desktop)

## Stakeholders
- **Owner**: Project stakeholder (product owner)
- **Consumers**: Application user (asset owner); FTR-OBJ-001 (deletion), FTR-EXP-001 (export)

---

## Functional Requirements

### RQ-SEL-001: Long-press selection entry
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user performs a long-press on an item, the system SHALL enter multi-selection mode and mark that item as selected.
- **Rationale**: Batch deletion and export need a way to select several items.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the main screen out of multi-selection mode with the item "Camera"
  - When the user long-presses "Camera"
  - Then multi-selection mode is active and "Camera" is marked as selected
- **Dependencies**: RQ-SCR-001, RQ-NFR-002, RQ-NFR-006, ADR-NFR-001, ADR-SEL-001, ADR-SCR-002, ADR-EXP-001, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-SEL-002: Multi-selection cancellation
- **Category**: Functional
- **EARS Type**: Complex
- **Statement**: WHILE in multi-selection mode, the system SHALL display a Cancel button in the action bar, and WHEN the user taps Cancel, the system SHALL exit multi-selection mode and clear all selections.
- **Rationale**: The user needs an explicit way out of multi-selection mode.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given multi-selection mode with two items selected and the Cancel button displayed in the action bar
  - When the user taps Cancel
  - Then multi-selection mode is exited and no item is selected
- **Dependencies**: RQ-SEL-001, RQ-NFR-002, RQ-NFR-006, ADR-SEL-001, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-SEL-003: Criteria-based batch selection
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The system SHALL provide a batch selection allowing the user to select all displayed items, or the displayed items sharing a given tag, category or room, within the scope defined by RQ-SEL-004.
- **Rationale**: Selecting items one by one is impractical for a whole group, such as every item tagged "Kitchen".
- **Priority**: Must
- **Acceptance Criteria**:
  - Given multi-selection mode, two items tagged "Kitchen" and one item without this tag
  - When the user selects by the tag "Kitchen"
  - Then the two tagged items are selected and the third item is not
  - And when the user selects by the category "Electronics" or by the room "Office", the displayed items of that category or room are added to the selection
- **Dependencies**: RQ-SEL-001, RQ-SEL-004, RQ-OBJ-002, RQ-NFR-002, RQ-NFR-006, ADR-NFR-001, ADR-SEL-001, ADR-SCR-002, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-SEL-004: Displayed-item selection scope
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user applies "select all" or a criteria-based selection (RQ-SEL-003), the system SHALL apply it only to the currently displayed items and SHALL add the matching items to the current selection.
- **Rationale**: "Select all" selected hidden items and each criterion replaced the previous selection.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a search that displays items A and B but hides item C, and item D selected beforehand
  - When the user applies "select all"
  - Then items A, B and D are selected and item C is not
- **Dependencies**: RQ-SEL-003, RQ-SCR-004, RQ-SCR-007, ADR-SCR-002, RQ-DSN-001, ADR-DSN-001

### RQ-SEL-005: Right-click selection entry
- **Category**: Functional
- **EARS Type**: Complex
- **Statement**: WHILE the application runs on Windows, WHEN the user right-clicks an item, the system SHALL enter multi-selection mode and mark that item as selected (equivalent to RQ-SEL-001).
- **Rationale**: A long press is unnatural with a mouse.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the application on Windows, out of multi-selection mode, with the item "Camera"
  - When the user right-clicks "Camera"
  - Then multi-selection mode is active and "Camera" is marked as selected
- **Dependencies**: RQ-SEL-001, RQ-NFR-001, ADR-SCR-002, RQ-DSN-001, ADR-DSN-001

---

### RQ-SEL-006: Batch attribute assignment
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user, in multi-selection mode, assigns a room, a category or a tag to the selection, the system SHALL apply that value to every selected item, SHALL add an assigned tag to the existing tags of each item, and SHALL keep the other properties of the selected items unchanged.
- **Rationale**: Editing items one by one to set a common room or tag is slow (UX proposal 3, session YOL).
- **Priority**: Should
- **Acceptance Criteria**:
  - Given three selected items, one of them in the room "Garage" with the tag "Gift"
  - When the user assigns the room "Office" to the selection
  - Then the three items have the room "Office" and their other properties unchanged
  - And when the user assigns the tag "Insured" to the selection
  - Then each selected item has the tag "Insured" and the item tagged "Gift" keeps it
- **Dependencies**: RQ-SEL-001, RQ-SEL-003, RQ-OBJ-001, RQ-OBJ-002, RQ-NFR-002, RQ-NFR-006, RQ-DSN-001, ADR-DSN-001

---

## Non-Functional Requirements

None
