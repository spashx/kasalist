# FTR-DET-001: Item detail consultation

## Overview
Read-only consultation of one item: detail view with its properties, tags, photos and documents and the
actions Edit, Duplicate, Export and Delete, full-screen photo viewer, opening of documents with the operating
system application, and the responsive corrections of the detail app bar and main photo. Covers RQ-DET-001
to RQ-DET-008, including the navigation to the adjacent items and the double-tap edit opening. The Delete and Duplicate behaviors are in FTR-OBJ-001 (RQ-OBJ-016, RQ-OBJ-017).

Legacy: top-level-requirements-ai-reviewed.md v3.0 section 4.5 ([v2.1] for RQ-DET-004, RQ-DET-005); features-v2.md FEAT-14, FEAT-20; functional-analysis-v1.fr.md section 3 item 7, section 4 (Galerie); implementation status UI-1..3

## Stakeholders
- **Owner**: Project stakeholder (product owner)
- **Consumers**: Application user (asset owner); FTR-OBJ-001 (RQ-OBJ-009, RQ-OBJ-016, RQ-OBJ-017), FTR-DOS-001 (RQ-DOS-004)

---

## Functional Requirements

### RQ-DET-001: Item detail display
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The system SHALL provide a read-only detail view of an item showing all its properties, tags, photos and documents, with the actions Edit, Duplicate, Export and Delete.
- **Rationale**: Tapping an item opened the edit form directly, with no safe way to consult it.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an item with all properties of RQ-OBJ-001, two tags, three photos and one document
  - When its detail view is displayed
  - Then every property, both tags, the three photos and the document are shown and none of them is editable in place
  - And the actions Edit, Duplicate, Export and Delete are available
- **Dependencies**: RQ-OBJ-001, RQ-OBJ-009, RQ-OBJ-016, RQ-OBJ-017, RQ-NFR-002, RQ-NFR-006, ADR-SCR-002, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-DET-002: Full-screen photo viewing
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user taps a photo in the detail view or in the item form, the system SHALL display it full screen with pinch / wheel zoom and the ability to move to the previous and next photo of the item.
- **Rationale**: Photos are the main proof and must be inspected in detail.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an item with three photos
  - When the user taps the second photo in the detail view
  - Then the second photo is displayed full screen and can be zoomed by pinch or mouse wheel
  - And the user can move to the first and to the third photo
  - And tapping a photo in the item form opens the same full-screen viewer
- **Dependencies**: RQ-DET-001, RQ-NFR-002, RQ-NFR-006, ADR-SCR-002, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-DET-003: Document opening in system application
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user taps a document in the detail view, the system SHALL open it with the operating system default application for its file type.
- **Rationale**: An attached document such as an invoice could not be opened at all.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an item with the PDF document "invoice.pdf"
  - When the user taps it in the detail view
  - Then the operating system default application for PDF files is asked to open the document
- **Dependencies**: RQ-DET-001, RQ-SEC-004, ADR-NFR-004

### RQ-DET-004: Detail action overflow on narrow width
- **Category**: Functional
- **EARS Type**: State-driven
- **Statement**: WHILE the width of the detail view app bar is below the `AppBreakpoints.compactActions` breakpoint, the system SHALL show in it only the Edit action and group Duplicate, Export and Delete in an overflow menu, so that the item name remains readable on at most two lines.
- **Rationale**: Four app bar actions left too little room and truncated the item name on phones.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the detail view of an item with a long name and `AppBreakpoints.compactActions` equal to 600 logical pixels
  - When the app bar is 400 logical pixels wide
  - Then only the Edit action and an overflow menu holding Duplicate, Export and Delete are shown, and the name is displayed on at most two lines
  - And when the app bar is 800 logical pixels wide, the four actions are shown in the app bar
- **Dependencies**: RQ-DET-001, RQ-NFR-002, RQ-NFR-006, ADR-DET-001, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-DET-005: Detail main photo height cap
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The system SHALL limit the height of the main photo of the detail view to 40 % of the window height, with a maximum of 360 logical pixels, keeping the photo aspect ratio and centring it, so that the first property cards remain visible without scrolling on a 800 px high window.
- **Rationale**: On wide windows the photo filled the pane width and pushed the properties out of view.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a 1400 x 800 logical pixel window showing the detail view of an item with a landscape main photo
  - When the detail view is displayed
  - Then the main photo is at most 320 logical pixels high, centred, with its aspect ratio kept
  - And the first property card is visible without scrolling
  - And on a window 1200 logical pixels high the photo is at most 360 logical pixels high
- **Dependencies**: RQ-DET-001, RQ-NFR-002, RQ-NFR-006, ADR-DET-001, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-DET-006: Detail screen on narrow width
- **Category**: Functional
- **EARS Type**: Complex
- **Statement**: WHILE the application window is less than 840 logical pixels wide, WHEN the user taps an item, the application SHALL display its detail view as a separate screen.
- **Rationale**: Completes RQ-NFR-003, which only states the wide layout (coded in lib/presentation/home/home_screen.dart, RQ-MIG-008 rule 3).
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a window 600 logical pixels wide
  - When the user taps the item "Camera"
  - Then the detail view of "Camera" is displayed as a separate screen
- **Dependencies**: RQ-DET-001, RQ-NFR-003, RQ-MIG-008, ADR-SCR-002, RQ-DSN-001, ADR-DSN-001

---

### RQ-DET-007: Adjacent item navigation
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user, in the detail view, swipes horizontally or activates the previous or next control, the system SHALL display the detail view of the previous or next item in the order of the displayed list (search, filters and sort applied).
- **Rationale**: Returning to the list to open each item in turn slows down the review of an inventory (UX proposal 5, session YOL).
- **Priority**: Should
- **Acceptance Criteria**:
  - Given the displayed list sorted by name "Camera", "Drill", "Lamp" and the detail view of "Drill"
  - When the user activates the next control
  - Then the detail view of "Lamp" is displayed
  - And when the user swipes towards the previous item twice
  - Then the detail view of "Camera" is displayed and the previous control is disabled
- **Dependencies**: RQ-DET-001, RQ-SCR-002, RQ-SCR-004, RQ-SCR-007, RQ-NFR-003, RQ-NFR-002, RQ-NFR-006, RQ-DSN-001, ADR-DSN-001

---

### RQ-DET-008: Double-tap edit opening
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user double-taps a section of the detail view (photos, identification, purchase and value, location, documents, custom properties or notes), the system SHALL open the edit screen of the item with that section visible.
- **Rationale**: The edit pen in the top corner is not discovered by every user; acting on the displayed information itself is more direct (UX proposal 1, session UXE).
- **Priority**: Should
- **Acceptance Criteria**:
  - Given the detail view of the item "Drill" with a purchase price
  - When the user double-taps the purchase and value section
  - Then the edit screen of "Drill" is displayed with the purchase section visible
  - Given the detail view of the item "Drill" with a main photo
  - When the user double-taps the main photo
  - Then the edit screen of "Drill" is displayed with the photos section visible
  - And when the user taps the main photo once, it is displayed full screen (RQ-DET-002)
- **Dependencies**: RQ-DET-001, RQ-DET-002, RQ-DET-003, RQ-OBJ-009, RQ-NFR-002, RQ-NFR-006, RQ-DSN-001, ADR-DSN-001, ADR-DET-003

---

## Non-Functional Requirements

None
