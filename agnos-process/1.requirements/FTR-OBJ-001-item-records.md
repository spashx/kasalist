# FTR-OBJ-001: Item records

## Overview
Item records of the asset inventory used to justify the condition of the user's possessions to insurance
providers: the item property model (mandatory, optional, insurance-oriented and per-item custom properties),
tag association, item creation, editing, validation, duplication and deletion. Covers RQ-OBJ-001 to RQ-OBJ-024.
Selection of several items is in FTR-SEL-001, the read-only detail view in FTR-DET-001, media handling in
FTR-MED-001.

Legacy: top-level-requirements-ai-reviewed.md v3.0 sections 2.1, 2.3, 2.4, 2.5, 4.4, 4.5 (incl. [v2.0] amendments of RQ-OBJ-001 and RQ-OBJ-009); top-level-requirements.draft.md sections 2.1, 2.3, 2.4, 2.5; features-v2.md FEAT-06, FEAT-09, FEAT-14; functional-analysis-v1.fr.md B6, B7, B8, B16, section 3

## Stakeholders
- **Owner**: Project stakeholder (product owner)
- **Consumers**: Application user (asset owner); insurance providers receiving the exported reports (FTR-EXP-001); FTR-SCR-001, FTR-SEL-001, FTR-DET-001, FTR-DOS-001

---

## Functional Requirements

### RQ-OBJ-001: Item property representation
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The system SHALL represent each item as a collection of properties containing at minimum a name (mandatory), a nature / category (mandatory), an acquisition date (mandatory), a serial number (optional), a main photo (mandatory), additional photos (optional) and documents (optional) including the purchase invoice, and SHALL support the optional properties brand, model, purchase price (monetary amount, RQ-OBJ-019), replacement value (monetary amount, RQ-OBJ-019), place of purchase, room / location, condition (one of: new, very good, good, fair, poor), warranty end date and notes (free multi-line text).
- **Rationale**: An insurer needs the identification, value, location and proofs of each asset to settle a claim.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a new item with a name, a category, an acquisition date and a main photo
  - When the user also enters a brand, a model, a purchase price, a replacement value, a place of purchase, a room, the condition "good", a warranty end date and notes, then saves
  - Then the stored item holds every one of these properties
  - And an item with only the four mandatory properties is also stored
- **Dependencies**: RQ-OBJ-019, ADR-NFR-001, ADR-NFR-004, ADR-DAT-002, ADR-DAT-004, ADR-MED-001

### RQ-OBJ-002: Item tag association
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The system SHALL allow the user to associate any number of tags, reusable across items, with an item.
- **Rationale**: Tags group items across categories for search, filtering and batch selection.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given two items and an existing tag "Kitchen"
  - When the user associates "Kitchen" and two other tags with the first item and "Kitchen" with the second item
  - Then the first item holds three tags and both items reference the same tag "Kitchen"
- **Dependencies**: RQ-TAG-002, ADR-NFR-001, ADR-DAT-002

### RQ-OBJ-003: Per-item custom property association
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The system SHALL allow the user to associate any number of custom properties (key/value pairs) with an item, the custom property keys being specific to each item and not shared across items.
- **Rationale**: Users need to record item-specific facts that the predefined properties do not cover.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an item A with the custom property "Color" = "Black"
  - When the user creates an item B
  - Then item B holds no custom property
  - And the user can add the custom properties "Power" = "800 W" and "Color" = "White" to item B without changing item A
- **Dependencies**: ADR-NFR-001, ADR-DAT-002

### RQ-OBJ-004: Mandatory property deletion prevention
- **Category**: Functional
- **EARS Type**: State-driven
- **Statement**: WHILE an item is being created or edited, the system SHALL prevent the deletion of mandatory properties from the property collection.
- **Rationale**: An item without its mandatory properties cannot justify an asset.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an item open in the item form
  - When the user looks for a way to remove the name, the category, the acquisition date or the main photo property from the item
  - Then no action removes any of these properties from the item's property collection
- **Dependencies**: RQ-OBJ-001, ADR-DAT-002

### RQ-OBJ-005: Item creation
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The system SHALL allow the user to create a new item and enter its properties.
- **Rationale**: The inventory is built item by item by the user.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the main screen
  - When the user starts the creation of a new item
  - Then an empty item form is displayed in which every property of RQ-OBJ-001 can be entered
- **Dependencies**: RQ-OBJ-001, RQ-NFR-002, RQ-NFR-006, ADR-NFR-001, ADR-DAT-002, ADR-OBJ-001, ADR-TAG-001, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-OBJ-006: Mandatory property check before persistence
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user attempts to save a new item, the system SHALL require the name and the acquisition date to be filled in before persisting the item; a missing category or main photo does not prevent persistence and makes the item incomplete (RQ-OBJ-021).
- **Rationale**: Prevents incomplete records that could not justify an asset.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a new item form in which the acquisition date is empty
  - When the user saves
  - Then the item is not persisted
  - And when the user fills in the acquisition date and saves again, the item is persisted
- **Dependencies**: RQ-OBJ-001, RQ-OBJ-012, ADR-OBJ-001, ADR-OBJ-003

### RQ-OBJ-007: New item sorted insertion
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN a new item is saved, the system SHALL insert it into the item list at the position determined by the current sort order.
- **Rationale**: Keeps the list consistent with the sort the user chose.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the item list sorted by name ascending with the items "Bike" and "Drill"
  - When the user saves a new item named "Camera"
  - Then the list shows "Bike", "Camera", "Drill" in this order
- **Dependencies**: RQ-SCR-002, RQ-SCR-003, ADR-OBJ-001

### RQ-OBJ-008: Tag assignment from item form
- **Category**: Functional
- **EARS Type**: State-driven
- **Statement**: WHILE an item is being created or edited, the system SHALL allow the user to associate a tag with it by selecting an existing tag or by creating a new one.
- **Rationale**: Tagging at capture time avoids a second pass through the tag screen.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an item form and an existing tag "Office"
  - When the user selects "Office" and creates the new tag "Garage" from the form, then saves
  - Then the item is associated with "Office" and "Garage"
  - And "Garage" is listed among the existing tags
- **Dependencies**: RQ-OBJ-002, RQ-TAG-005, RQ-NFR-002, RQ-NFR-006, ADR-OBJ-001, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-OBJ-009: Item edit access through detail view
- **Category**: Functional
- **EARS Type**: Complex
- **Statement**: WHEN the user taps an item in the list, the system SHALL display its read-only detail view (RQ-DET-001), and WHEN the user selects the Edit action of the detail view, the system SHALL display the edit screen allowing the user to modify all item properties.
- **Rationale**: Consulting an item is more frequent than editing it and must not risk accidental changes.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the item list with the item "Camera"
  - When the user taps "Camera"
  - Then the read-only detail view of "Camera" is displayed
  - And when the user selects Edit, the edit screen of "Camera" is displayed with every property modifiable
- **Dependencies**: RQ-DET-001, RQ-NFR-002, RQ-NFR-006, ADR-DAT-002, ADR-OBJ-001, ADR-OBJ-002, ADR-SCR-002, ADR-SEL-001, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-OBJ-010: Selected item deletion
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The system SHALL allow the user to delete one or more selected items.
- **Rationale**: Removes possessions that are no longer owned from the inventory.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given three items of which two are selected in multi-selection mode
  - When the user deletes the selection and confirms
  - Then the two selected items are removed and the third item remains
- **Dependencies**: RQ-SEL-001, RQ-OBJ-011, ADR-DAT-002, ADR-SEL-001

### RQ-OBJ-011: Item deletion confirmation
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user requests deletion of selected items, the system SHALL display a confirmation dialog stating the count of items to be deleted before executing the deletion.
- **Rationale**: Deletion is irreversible and the count prevents deleting more items than intended.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given two selected items
  - When the user requests their deletion
  - Then a confirmation dialog stating 2 items is displayed and no item is deleted yet
  - And when the user cancels the dialog, both items remain
- **Dependencies**: RQ-OBJ-010, RQ-NFR-002, RQ-NFR-006, ADR-NFR-001, ADR-SEL-001, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-OBJ-012: Deferred validation error display
- **Category**: Functional
- **EARS Type**: Complex
- **Statement**: The system SHALL display the validation error of a mandatory field only after the user has modified that field or has attempted to save, and SHALL keep the save action enabled; IF the save action is activated while mandatory data is missing, THEN the system SHALL display all validation errors and SHALL NOT save.
- **Rationale**: Errors shown on a blank form and an unexplained disabled save button confused users.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a blank item form
  - When the form is opened and no field has been modified
  - Then no validation error is displayed and the save action is enabled
  - And when the user saves with the name and the category empty, the errors of all missing mandatory fields are displayed and the item is not saved
- **Dependencies**: RQ-OBJ-006, RQ-NFR-002, RQ-NFR-006, ADR-SCR-002, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-OBJ-013: Unsaved change discard confirmation
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user attempts to leave the item form with unsaved changes, the system SHALL ask for confirmation before discarding them.
- **Rationale**: Leaving the form silently lost the data entered.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an item form in which the user changed the name
  - When the user navigates back
  - Then a discard confirmation is displayed and the form stays open until the user confirms
  - And given an item form without changes, navigating back closes it without confirmation
- **Dependencies**: RQ-MED-006, RQ-NFR-002, RQ-NFR-006, ADR-SCR-002, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-OBJ-014: Custom property key editing
- **Category**: Functional
- **EARS Type**: Complex
- **Statement**: IF a custom property key is empty or equal (case-insensitive, trimmed) to another key of the same item, THEN the system SHALL reject the custom property; the system SHALL allow the user to rename the key of an existing custom property.
- **Rationale**: A duplicate key silently overwrote an existing value and keys could not be corrected.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an item with the custom property "Color" = "Black"
  - When the user adds a custom property with the key " color " or an empty key
  - Then the property is rejected with an error message and "Color" keeps the value "Black"
  - And when the user renames the key "Color" to "Finish", the item holds "Finish" = "Black"
- **Dependencies**: RQ-OBJ-003, ADR-SCR-002, RQ-DSN-001, ADR-DSN-001

### RQ-OBJ-015: Pending custom property commit
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user saves an item while a pending custom property row has a valid non-empty key, the system SHALL include that property in the saved item.
- **Rationale**: A custom property row not yet confirmed was lost at save.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an item form with a pending custom property row "Voltage" = "230 V" not yet confirmed
  - When the user saves the item
  - Then the saved item holds the custom property "Voltage" = "230 V"
- **Dependencies**: RQ-OBJ-003, RQ-OBJ-014, ADR-SCR-002, RQ-DSN-001, ADR-DSN-001

### RQ-OBJ-016: Item deletion from detail view
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user selects Delete in the detail view and confirms, the system SHALL delete the item.
- **Rationale**: The user consulting an item must be able to remove it without returning to multi-selection.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the detail view of the item "Camera"
  - When the user selects Delete and confirms
  - Then "Camera" is deleted and no longer listed
  - And when the user selects Delete and cancels, "Camera" remains
- **Dependencies**: RQ-DET-001, RQ-MED-005, ADR-SCR-002, RQ-DSN-001, ADR-DSN-001

### RQ-OBJ-017: Item duplication
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user selects Duplicate in the detail view, the system SHALL create a new item copying all properties, tags, custom properties and media of the original except the serial number, with the name suffixed by a localized "(copy)" marker, and SHALL open it in the edit screen.
- **Rationale**: Users often own several similar items and should not re-enter them.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the item "Chair" with a serial number, two tags, one custom property and two photos, in English
  - When the user selects Duplicate in its detail view
  - Then a new item "Chair (copy)" with the same tags, custom property, photos and other properties and no serial number is created
  - And it is displayed in the edit screen
- **Dependencies**: RQ-DET-001, RQ-LNG-001, ADR-NFR-004, ADR-SCR-002, RQ-DSN-001, ADR-DSN-001

### RQ-OBJ-018: Item field value suggestion
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user enters the category or the room of an item, the system SHALL suggest values already used in the inventory, and, for the category, SHALL also suggest a predefined list of common categories in the active language: Electronics, Household appliances, Furniture, Jewellery and watches, Art and collectibles, Clothing and accessories, Sports and leisure, Tools and DIY, Vehicles and bikes, Musical instruments, Kitchenware and tableware, Other.
- **Rationale**: Free-text categories without suggestions produced inconsistent values for the same kind of item.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an inventory with an item in the room "Living room" and the active language French
  - When the user types in the room field of another item
  - Then "Living room" is suggested
  - And when the user types in the category field, the categories already used and the predefined common categories in French are suggested
- **Dependencies**: RQ-OBJ-001, RQ-LNG-001, RQ-NFR-002, RQ-NFR-006, ADR-SCR-002, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-OBJ-019: Monetary amount input validation
- **Category**: Functional
- **EARS Type**: Complex
- **Statement**: The system SHALL accept monetary amounts as non-negative decimal numbers with at most twelve integer digits and at most two decimal places, expressed in the default currency (RQ-SET-002); IF any other input is entered as a monetary amount, THEN the system SHALL reject it with an error message.
- **Rationale**: Item values feed the totals and the insurance report and must be exact.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the purchase price field of an item with the default currency EUR
  - When the user enters "1299.99"
  - Then the amount is accepted in EUR
  - And when the user enters "-5", "12.345", "1234567890123" or "abc", an error message is displayed and the item is not saved
- **Dependencies**: RQ-SET-002, RQ-LNG-002, ADR-NFR-004, ADR-SCR-002, RQ-DSN-001, ADR-DSN-001

### RQ-OBJ-020: Warranty expiry indicator
- **Category**: Functional
- **EARS Type**: State-driven
- **Statement**: WHILE an item has a warranty end date that is past or falls within the next 30 days, the system SHALL display a warranty indicator on that item in the list and in the detail view.
- **Rationale**: An in-app indicator replaces warranty notifications, which were ruled out of scope.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given today is 2026-06-01, item A with a warranty end date 2026-06-20, item B with 2026-05-01 and item C with 2026-09-01
  - When the item list and the detail views are displayed
  - Then items A and B show the warranty indicator in the list and in their detail view
  - And item C shows no warranty indicator
- **Dependencies**: RQ-OBJ-001, RQ-DET-001, RQ-NFR-002, RQ-NFR-006, ADR-SCR-002, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

---

### RQ-OBJ-021: Incomplete item saving
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user saves an item whose name is filled in but which does not meet every completeness criterion (RQ-OBJ-023), the system SHALL persist the item and SHALL display an incomplete indicator on that item in the list and in the detail view until every completeness criterion is met.
- **Rationale**: Requiring a category and a photo at once blocks the quick capture of an item away from its documents (UX proposal 1, session YOL).
- **Priority**: Should
- **Acceptance Criteria**:
  - Given the item form with the name "Drill", no category and no main photo
  - When the user saves the item
  - Then the item "Drill" is persisted and shown with the incomplete indicator in the list and in its detail view
  - And when the user later fills in a category, a main photo, a proof document and a declared value and saves
  - Then the incomplete indicator is no longer shown
  - Given the item form with an empty name
  - When the user attempts to save
  - Then the item is not persisted (RQ-OBJ-006)
- **Dependencies**: RQ-OBJ-005, RQ-OBJ-006, RQ-OBJ-012, RQ-OBJ-023, RQ-SCR-001, RQ-DET-001, RQ-NFR-002, RQ-NFR-006, RQ-DSN-001, ADR-DSN-001, ADR-OBJ-003, ADR-OBJ-004

---

### RQ-OBJ-022: Item deletion undo
- **Category**: Functional
- **EARS Type**: Complex
- **Statement**: WHEN items have been deleted after confirmation (RQ-OBJ-011, RQ-OBJ-016), the system SHALL offer an Undo action for 5 seconds, and WHEN the user activates Undo within that delay, the system SHALL restore the deleted items with all their properties, tags and media attachments.
- **Rationale**: A confirmation dialog alone gives no way back from a mistaken deletion (UX proposal 2, session YOL).
- **Priority**: Should
- **Acceptance Criteria**:
  - Given the item "Camera" with two photos and the tag "Office"
  - When the user deletes "Camera", confirms, then activates Undo within 5 seconds
  - Then "Camera" is displayed again with its two photos and the tag "Office"
  - Given the item "Lamp" deleted after confirmation
  - When 5 seconds elapse without Undo
  - Then "Lamp" and its media files are permanently deleted (RQ-MED-005)
- **Dependencies**: RQ-OBJ-010, RQ-OBJ-011, RQ-OBJ-016, RQ-MED-005, RQ-NFR-002, RQ-NFR-006, RQ-DSN-001, ADR-DSN-001, ADR-OBJ-003

---

### RQ-OBJ-023: Item completeness criteria
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The system SHALL consider an item complete when it meets the four completeness criteria, being a category, a main photo, a proof document and a declared value as defined by RQ-DOS-001, and SHALL show on the incomplete indicator (RQ-OBJ-021) the number of criteria met out of four.
- **Rationale**: The indicator gave no hint of why an item is incomplete nor how far it is from complete (UX proposal 2, session UXE).
- **Priority**: Should
- **Acceptance Criteria**:
  - Given item A with a category, a main photo, an invoice document and a purchase price
  - When its completeness is assessed
  - Then item A is complete and shows no incomplete indicator
  - Given item B with a category and a main photo, a warranty document only and no amount
  - When its completeness is assessed
  - Then item B is incomplete and its indicator shows "2/4"
- **Dependencies**: RQ-OBJ-021, RQ-DOS-001, RQ-MED-010, RQ-OBJ-019, RQ-SCR-013, RQ-INV-003, RQ-NFR-002, RQ-NFR-006, RQ-DSN-001, ADR-DSN-001, ADR-OBJ-004

---

### RQ-OBJ-024: Missing information explanation
- **Category**: Functional
- **EARS Type**: Complex
- **Statement**: WHEN the user taps the incomplete indicator of an item in the list, the grid or the detail view, the system SHALL display each completeness criterion (RQ-OBJ-023) as met or missing with the number met out of four, and WHEN the user then selects the Complete action, the system SHALL open the edit screen of that item at the section of the first missing criterion.
- **Rationale**: The user must understand what is missing and be led straight to the place to fill it in (UX proposal 2, session UXE).
- **Priority**: Should
- **Acceptance Criteria**:
  - Given the item "Drill" with a category and a purchase price, no main photo and no proof document
  - When the user taps its incomplete indicator
  - Then the panel lists category and declared value as met, main photo and proof document as missing, and shows "2/4"
  - And when the user selects Complete
  - Then the edit screen of "Drill" is displayed with the photos section visible
- **Dependencies**: RQ-OBJ-009, RQ-OBJ-021, RQ-OBJ-023, RQ-DET-008, RQ-SCR-001, RQ-NFR-002, RQ-NFR-006, RQ-DSN-001, ADR-DSN-001, ADR-OBJ-004, ADR-DET-003

---

## Non-Functional Requirements

None
