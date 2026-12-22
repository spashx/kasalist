# FTR-SCR-001: Inventory main screen

## Overview
Main screen of the asset inventory: display of the item collection as a list or a photo grid, sorting, text
search, filters, the summary of displayed values, the empty state and the "By room" section. Covers
RQ-SCR-001 to RQ-SCR-014, including the dossier status filters and the saved searches. Multi-selection is in FTR-SEL-001 and the dossier dashboard in FTR-DOS-001.

Legacy: top-level-requirements-ai-reviewed.md v3.0 sections 2.2 (incl. [v2.0] amendment of RQ-SCR-002), 4.3 (incl. [v3.0] amendment of RQ-SCR-006), 5.2; top-level-requirements.draft.md section 2.2; features-v2.md FEAT-04, FEAT-16, FEAT-20, FEAT-21; functional-analysis-v1.fr.md B1, B2, sections 3 and 4

## Stakeholders
- **Owner**: Project stakeholder (product owner)
- **Consumers**: Application user (asset owner); FTR-SEL-001, FTR-DOS-001, FTR-DET-001

---

## Functional Requirements

### RQ-SCR-001: Item collection display
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The system SHALL display all items on the main screen in the layout chosen by the user (RQ-SCR-008), each row of the list layout showing the main photo thumbnail, the item name, its category followed by its room when set, its value when not zero and the warranty indicator (RQ-OBJ-020), and each card of the grid layout following RQ-SCR-012.
- **Rationale**: The user needs to recognise each possession at a glance.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the list layout and the item "Camera" with a main photo, the category "Electronics", the room "Office" and the value 450
  - When the main screen is displayed
  - Then the row of "Camera" shows the thumbnail of its main photo, the name "Camera", "Electronics" followed by "Office", and the value 450
  - And given the grid layout, the card of "Camera" follows RQ-SCR-012
- **Dependencies**: RQ-OBJ-001, RQ-OBJ-020, RQ-SCR-008, RQ-SCR-012, RQ-NFR-002, RQ-NFR-006, ADR-NFR-001, ADR-OBJ-001, ADR-SCR-001, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-SCR-002: Item list sorting
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The system SHALL allow the user, through a sort control reachable from the main screen action bar, to sort the item list in ascending or descending order by name, category, acquisition date, purchase price, replacement value, room or creation date, custom properties not being sortable (RQ-OBJ-003), and SHALL place the items lacking the sort property last whatever the direction.
- **Rationale**: The user must find items by the property relevant to the task, such as value for a claim.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given items A (purchase price 100), B (purchase price 300) and C (no purchase price)
  - When the user opens the sort control of the action bar and selects purchase price descending
  - Then the list shows B, A, C
  - And when the user selects purchase price ascending, the list shows A, B, C
  - And the sort control offers no custom property
- **Dependencies**: RQ-OBJ-001, RQ-OBJ-003, RQ-SCR-005, RQ-NFR-002, RQ-NFR-006, ADR-NFR-004, ADR-OBJ-001, ADR-SCR-002, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-SCR-003: Default alphabetical sort
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The system SHALL sort the item list by item name in ascending alphabetical order by default.
- **Rationale**: Gives a predictable order before the user chooses another one.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a fresh installation in which no sort option has been selected, and the items "Drill", "Bike" and "Camera"
  - When the main screen is displayed
  - Then the list shows "Bike", "Camera", "Drill"
- **Dependencies**: RQ-SCR-002, RQ-SCR-005, ADR-OBJ-001, ADR-SCR-001

### RQ-SCR-004: Text search filtering
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The system SHALL display a text search bar on the main screen allowing the user to filter the items whose name, category, serial number, custom property keys or values, or tag names contain the typed text, ignoring letter case.
- **Rationale**: The user must find one possession quickly in a large inventory.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given item A with the serial number "SN-42", item B tagged "Garage" and item C matching neither
  - When the user types "sn-42" in the search bar
  - Then only item A is displayed
  - And when the user types "garage", only item B is displayed
  - And given item D whose brand only is "Sony", when the user types "sony", item D is not displayed
- **Dependencies**: RQ-OBJ-001, RQ-OBJ-002, RQ-OBJ-003, RQ-NFR-002, RQ-NFR-006, ADR-NFR-001, ADR-SCR-001, ADR-TAG-001, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-SCR-005: Sort option persistence
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The system SHALL keep the selected sort option when the item list is refreshed and across application restarts.
- **Rationale**: The sort was reset on every data change, making it unusable.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the user selected the sort by replacement value descending
  - When an item is saved and the list refreshes
  - Then the list is still sorted by replacement value descending
  - And after the application is restarted, the list is still sorted by replacement value descending
- **Dependencies**: RQ-SCR-002, RQ-SET-003, ADR-SCR-002, RQ-DSN-001, ADR-DSN-001

### RQ-SCR-006: Displayed item value summary
- **Category**: Functional
- **EARS Type**: Complex
- **Statement**: The system SHALL display above the item list the number of displayed items and the total of their values, the value of an item being its replacement value if defined, otherwise its purchase price, otherwise zero; WHILE the dossier dashboard is shown (RQ-DOS-002), the system SHALL show these figures in the dashboard and SHALL NOT display the separate summary line.
- **Rationale**: The total insured value is the first figure of a claim declaration.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a search that displays item A (replacement value 500, purchase price 400), item B (purchase price 200) and item C (no amount)
  - When the main screen is displayed
  - Then the summary line above the list shows 3 items and a total of 700
  - And given no search, filter or selection is active, the dashboard shows the count and total and no separate summary line is displayed
- **Dependencies**: RQ-OBJ-001, RQ-OBJ-019, RQ-DOS-002, RQ-LNG-002, RQ-NFR-002, RQ-NFR-006, ADR-NFR-004, ADR-SCR-002, ADR-DOS-001, ADR-NFR-003, DEC-NFR-018, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-SCR-007: Attribute-based list filtering
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The system SHALL allow the user to filter the displayed items by category, by room and by tag, and SHALL display an item only if it satisfies all active filters and the text search.
- **Rationale**: Filters previously served only selection; the user needs them to browse the inventory.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given item A (category "TV", room "Living room"), item B (category "TV", room "Bedroom") and item C (category "Chair", room "Living room")
  - When the user activates the category filter "TV" and the room filter "Living room"
  - Then only item A is displayed
  - And when the user also types "zzz" in the search bar, no item is displayed
- **Dependencies**: RQ-OBJ-001, RQ-OBJ-002, RQ-SCR-004, RQ-NFR-002, RQ-NFR-006, ADR-SCR-002, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-SCR-008: Collection layout switching
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The system SHALL allow the user to switch the item list between a list layout and a grid layout, and SHALL keep the chosen layout across application restarts.
- **Rationale**: Photos are the main proof and a grid shows them better than a dense list.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the item list in the list layout
  - When the user switches to the grid layout
  - Then the items are displayed as a grid
  - And after the application is restarted, the items are still displayed as a grid
- **Dependencies**: RQ-SCR-001, RQ-SCR-012, RQ-SET-003, RQ-NFR-002, RQ-NFR-006, ADR-SCR-002, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-SCR-009: Empty inventory state
- **Category**: Functional
- **EARS Type**: State-driven
- **Statement**: WHILE the inventory contains no item, the system SHALL display an empty state explaining the purpose of the application and offering a button to create the first item.
- **Rationale**: A first-time user needs to understand the application and how to start.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an inventory with no item
  - When the main screen is displayed
  - Then a text explaining the purpose of the application and a button to create an item are displayed
  - And when the user activates the button, the new item form is displayed
- **Dependencies**: RQ-OBJ-005, RQ-NFR-002, RQ-NFR-006, ADR-SCR-002, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-SCR-010: Grid card content sizing
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The system SHALL size each card of the grid layout to its content (square photo with its overlays, followed by the item name, as defined by RQ-SCR-012), without reserving empty space below the last line.
- **Rationale**: Fixed-height grid rows left dead space in the cards.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a grid row with one item without warranty badge and one item with a warranty badge
  - When the grid layout is displayed
  - Then no card shows empty space below its last line of content
- **Dependencies**: RQ-SCR-008, RQ-SCR-012, RQ-OBJ-020, RQ-NFR-002, RQ-NFR-006, ADR-DET-001, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-SCR-011: Room summary display
- **Category**: Functional
- **EARS Type**: Complex
- **Statement**: WHILE no text search, filter or multi-selection is active and the inventory has items with a room, the system SHALL display on the main screen a "By room" section with one card per room showing the number of items, their total value and up to three thumbnails, the cards being ordered by decreasing total value then by room name ignoring letter case, and WHEN the user selects a card, the system SHALL apply the corresponding room filter (RQ-SCR-007).
- **Rationale**: A value total per room is expected in an insurance declaration, and the card gives a shortcut to the items of the room.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given no search, filter or selection, four items in the room "Kitchen" and one item without room
  - When the main screen is displayed
  - Then a "By room" section shows a "Kitchen" card with 4 items, their total value and three thumbnails
  - And given a "Bedroom" card of total value lower than the "Kitchen" card, the "Kitchen" card is shown first
  - And when the user selects the "Kitchen" card, the room filter "Kitchen" is active and only the four items are displayed
- **Dependencies**: RQ-OBJ-001, RQ-SCR-006, RQ-SCR-007, RQ-DOS-002, RQ-NFR-002, RQ-NFR-006, ADR-DOS-001, ADR-NFR-003, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-SCR-012: Photo-first grid card display
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The system SHALL show each item of the grid layout (RQ-SCR-008) as a square photo with its value overlaid on the photo and, when relevant, the warranty indicator (RQ-OBJ-020) overlaid on the top of the photo, followed by the item name.
- **Rationale**: The stakeholder chose the photo-first "Galerie" design direction for the grid.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the grid layout, item A with a warranty ending within 30 days and item B without warranty
  - When the grid is displayed
  - Then each card shows a square photo with the item value overlaid, followed by the item name
  - And only the card of item A shows the warranty indicator on the top of the photo
- **Dependencies**: RQ-SCR-006, RQ-SCR-008, RQ-OBJ-020, RQ-NFR-002, RQ-NFR-006, ADR-DOS-001, ADR-NFR-003, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

---

### RQ-SCR-013: Dossier status filtering
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The system SHALL provide list filters restricting the displayed items to the items not justified (RQ-DOS-001), the items showing the warranty indicator (RQ-OBJ-020), the items without declared value (RQ-OBJ-019) or the incomplete items (RQ-OBJ-021), combinable with the attribute filters (RQ-SCR-007) and the text search (RQ-SCR-004).
- **Rationale**: The dashboard shows what is missing but the list cannot show only the items to complete (UX proposal 4, session YOL).
- **Priority**: Should
- **Acceptance Criteria**:
  - Given item A justified, item B without document, item C without declared value and item D incomplete
  - When the user applies the "not justified" filter
  - Then items B, C and D are displayed and item A is not
  - And when the user applies the "without value" filter with the room filter "Office" and C is in "Office"
  - Then only item C is displayed
- **Dependencies**: RQ-SCR-004, RQ-SCR-007, RQ-DOS-001, RQ-OBJ-019, RQ-OBJ-020, RQ-OBJ-021, RQ-OBJ-023, RQ-NFR-002, RQ-NFR-006, RQ-DSN-001, ADR-DSN-001

---

### RQ-SCR-014: Saved search recall
- **Category**: Functional
- **EARS Type**: Complex
- **Statement**: WHEN the user saves the current search text and filters under a name, the system SHALL store them in the encrypted settings (RQ-SET-003) and list them on the main screen, and WHEN the user selects a saved search, the system SHALL apply its search text and filters.
- **Rationale**: Re-entering the same search and filters for recurring checks is tedious (UX proposal 11, session YOL).
- **Priority**: Should
- **Acceptance Criteria**:
  - Given the search text "sony" and the room filter "Office"
  - When the user saves them as "Office electronics", clears the search and filters, then selects "Office electronics"
  - Then the search text "sony" and the room filter "Office" are applied
  - And the saved search is still listed after an application restart
  - And when the user deletes "Office electronics", it is no longer listed
- **Dependencies**: RQ-SCR-004, RQ-SCR-007, RQ-SCR-013, RQ-SET-003, RQ-NFR-002, RQ-NFR-006, RQ-DSN-001, ADR-DSN-001

---

## Non-Functional Requirements

None
