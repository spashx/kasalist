# FTR-INV-001: Guided room inventory

## Overview
Guided capture of the items of one room in a row: the user starts a room inventory, each new item form is
pre-filled with the room, "Save and next" chains the items, and a summary closes the session. Combined with
the incomplete item saving (RQ-OBJ-021), it lets the user walk through a room capturing a photo and a name per
item. Covers RQ-INV-001 to RQ-INV-003 (UX proposal 9, session YOL).

## Stakeholders
- **Owner**: Project stakeholder (product owner)
- **Consumers**: Application user (asset owner); FTR-OBJ-001 (item creation), FTR-SCR-001 ("By room" section)

---

## Functional Requirements

### RQ-INV-001: Room inventory start
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user starts a room inventory from the main screen or from a room of the "By room" section (RQ-SCR-011) and chooses or enters a room, the system SHALL open the item creation form with that room pre-filled.
- **Rationale**: Capturing a whole room starts from the room, not from an empty form.
- **Priority**: Should
- **Acceptance Criteria**:
  - Given the main screen with the room "Kitchen" in the "By room" section
  - When the user starts a room inventory for "Kitchen"
  - Then the item creation form opens with the room "Kitchen" pre-filled
- **Dependencies**: RQ-OBJ-005, RQ-SCR-011, RQ-NFR-002, RQ-NFR-006, RQ-DSN-001, ADR-DSN-001

---

### RQ-INV-002: Consecutive item capture
- **Category**: Functional
- **EARS Type**: State-driven
- **Statement**: WHILE a room inventory is in progress, WHEN the user activates "Save and next" on the item form, the system SHALL persist the item and SHALL open a new item creation form with the same room pre-filled.
- **Rationale**: Returning to the main screen after each item breaks the capture rhythm.
- **Priority**: Should
- **Acceptance Criteria**:
  - Given a room inventory of "Kitchen" in progress and the item form with the name "Kettle"
  - When the user activates "Save and next"
  - Then "Kettle" is persisted with the room "Kitchen"
  - And a new item creation form opens with the room "Kitchen" pre-filled
- **Dependencies**: RQ-INV-001, RQ-OBJ-006, RQ-OBJ-021, RQ-NFR-002, RQ-NFR-006, RQ-DSN-001, ADR-DSN-001

---

### RQ-INV-003: Room inventory summary
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user ends a room inventory, the system SHALL display the number of items saved during that inventory, how many of them are incomplete (RQ-OBJ-021) and their total declared value, and SHALL then return to the main screen.
- **Rationale**: The user needs feedback on what the session captured and what remains to complete.
- **Priority**: Should
- **Acceptance Criteria**:
  - Given a room inventory of "Kitchen" during which three items were saved, one of them incomplete, with declared values 20 EUR and 30 EUR
  - When the user ends the room inventory
  - Then a summary shows 3 items, 1 incomplete and a total of 50 EUR
  - And the main screen is displayed after the summary is closed
- **Dependencies**: RQ-INV-002, RQ-OBJ-019, RQ-OBJ-021, RQ-OBJ-023, RQ-LNG-002, RQ-NFR-002, RQ-NFR-006, RQ-DSN-001, ADR-DSN-001

---

## Non-Functional Requirements

None
