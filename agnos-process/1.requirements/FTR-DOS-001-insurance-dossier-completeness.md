# FTR-DOS-001: Insurance dossier completeness

## Overview
Insurance dossier view of the inventory shown at the top of the main screen: the rule that makes an item
justified (proof document and declared value), the dossier summary with the share of justified items, the
next recommended action and the warranty alert. Covers RQ-DOS-001 to RQ-DOS-004. The "By room" section and
the photo grid of the same design version are in FTR-SCR-001 (RQ-SCR-011, RQ-SCR-012), the visual identity
in FTR-NFR-001 (RQ-NFR-006).

Legacy: top-level-requirements-ai-reviewed.md v3.0 section 5.1 (source: design exploration, direction C "Sérénité" + direction B "Galerie", stakeholder choice 2026-12-13); features-v2.md FEAT-21

## Stakeholders
- **Owner**: Project stakeholder (product owner)
- **Consumers**: Application user (asset owner); FTR-SCR-001 (RQ-SCR-006, RQ-SCR-011)

---

## Functional Requirements

### RQ-DOS-001: Item justification assessment
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The system SHALL consider an item justified when it has at least one document of type invoice or certificate / appraisal (RQ-MED-010) and a declared value, being a purchase price or a replacement value (RQ-OBJ-019).
- **Rationale**: An insurer accepts an item when its value is declared and backed by a proof document.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given item A with an invoice document and a purchase price, item B with a certificate / appraisal document and a replacement value, item C with a warranty document and a purchase price, and item D with an invoice document and no amount
  - When the justification of each item is assessed
  - Then items A and B are justified
  - And items C and D are not justified
- **Dependencies**: RQ-MED-010, RQ-OBJ-001, RQ-OBJ-019, ADR-DOS-001, RQ-DSN-001, ADR-DSN-001

### RQ-DOS-002: Dossier summary display
- **Category**: Functional
- **EARS Type**: State-driven
- **Statement**: WHILE no text search, filter or multi-selection is active, the system SHALL display on the main screen a dossier summary showing a greeting with the owner's first name, being the first word of the owner full name, when it is set (RQ-SET-002), the total value of all items (DEC-NFR-018), the number of justified items out of the total number of items, and the corresponding percentage as a progress ring.
- **Rationale**: Tells the user at a glance how complete the insurance dossier is.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given no search, filter or selection, the owner name "Marie Dupont", and four items of total value 2000 of which three are justified
  - When the main screen is displayed
  - Then the dossier summary shows a greeting with "Marie", the total 2000, "3 / 4" justified items and a progress ring at 75 %
  - And when the user types a search query, the dossier summary is not displayed
  - And given no owner name, the greeting shows no name
- **Dependencies**: RQ-DOS-001, RQ-SET-002, RQ-SCR-006, RQ-LNG-002, RQ-NFR-002, RQ-NFR-006, ADR-DOS-001, ADR-NFR-003, DEC-NFR-018, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-DOS-003: Next proof action recommendation
- **Category**: Functional
- **EARS Type**: Complex
- **Statement**: WHILE at least one item is not justified, the system SHALL show in the dossier summary the next recommended action, being the unjustified item with the highest value (ties broken by name) and stating what is missing (proof document, value, or both), and WHEN the user selects it, the system SHALL open that item's edit screen.
- **Rationale**: Guides the user to the single change that most increases the justified value of the dossier.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given unjustified items "Sofa" (value 900, no proof document) and "Bike" (value 900, no proof document), and the unjustified item "Lamp" with neither a proof document nor a value
  - When the dossier summary is displayed
  - Then the next action names "Bike" and states that a proof document is missing
  - And when the user selects it, the edit screen of "Bike" is displayed
  - And given every item is justified, no next action is shown
- **Dependencies**: RQ-DOS-001, RQ-DOS-002, RQ-OBJ-009, RQ-NFR-002, RQ-NFR-006, ADR-DOS-001, ADR-NFR-003, DEC-NFR-018, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-DOS-004: Warranty deadline alert
- **Category**: Functional
- **EARS Type**: Complex
- **Statement**: WHILE at least one item has a warranty that ends within the next 30 days or has ended within the last 30 days, the system SHALL display on the main screen an alert naming the item whose warranty end is the closest to today (between items equally close, the one listed first in the active sort order of RQ-SCR-005), and WHEN the user selects the alert, the system SHALL open that item's detail view.
- **Rationale**: Warns the user before a warranty is lost, in place of push notifications that were ruled out of scope.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given today is 2026-06-01, item A with a warranty end on 2026-06-20, item B on 2026-05-25 and item C on 2026-03-01
  - When the main screen is displayed
  - Then an alert names item B
  - And when the user selects the alert, the detail view of item B is displayed
  - And given only item C, no warranty alert is displayed
  - Given item D with a warranty end on 2026-05-27 and item E on 2026-06-06, E listed before D in the active sort order
  - When the main screen is displayed
  - Then the alert names item E
- **Dependencies**: RQ-OBJ-001, RQ-OBJ-020, RQ-DET-001, RQ-SCR-005, RQ-NFR-002, RQ-NFR-006, ADR-DOS-001, ADR-NFR-003, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

---

## Non-Functional Requirements

None
