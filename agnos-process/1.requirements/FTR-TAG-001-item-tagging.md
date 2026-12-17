# FTR-TAG-001: Item tagging

## Overview
Administration of the reusable tags attached to items: tag list screen, creation, renaming and deletion,
disclosure of the items affected by a change, silent removal of a deleted tag from its items, unique tag
names and usage counts. Covers RQ-TAG-001 to RQ-TAG-006. The association of tags with an item is in
FTR-OBJ-001 (RQ-OBJ-002, RQ-OBJ-008).

Legacy: top-level-requirements-ai-reviewed.md v3.0 sections 2.7, 4.7; top-level-requirements.draft.md section 2.7; features-v2.md FEAT-07; functional-analysis-v1.fr.md B9, section 4 (Tags); implementation status ISS-007

## Stakeholders
- **Owner**: Project stakeholder (product owner)
- **Consumers**: Application user (asset owner); FTR-OBJ-001, FTR-SCR-001 (search, filters), FTR-SEL-001 (selection by tag)

---

## Functional Requirements

### RQ-TAG-001: Tag list display
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The system SHALL provide a tag management screen listing all existing tags.
- **Rationale**: The user must see every tag in one place to maintain them.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the tags "Garage", "Kitchen" and "Office"
  - When the user opens the tag management screen from the main screen
  - Then the three tags are listed
- **Dependencies**: RQ-NFR-002, RQ-NFR-006, ADR-NFR-001, ADR-TAG-001, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-TAG-002: Tag lifecycle operations
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The system SHALL support the create, read, update and delete operations on tags.
- **Rationale**: Tags evolve with the inventory and must be created, renamed and removed.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the tag management screen
  - When the user creates the tag "Attic", renames it to "Loft", then deletes it
  - Then the list shows "Attic" after creation, "Loft" after renaming and no longer shows it after deletion
- **Dependencies**: RQ-TAG-001, RQ-TAG-003, RQ-TAG-005, ADR-NFR-001, ADR-DAT-002, ADR-TAG-001

### RQ-TAG-003: Impact count before tag change
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user requests the modification or the deletion of a tag, the system SHALL display the number of items that will be affected before applying the change.
- **Rationale**: A tag change applies to every item using it and the user must know its extent.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the tag "Kitchen" used by 3 items
  - When the user requests to rename or to delete "Kitchen"
  - Then the dialog states that 3 items will be affected and the change is not applied before the user confirms
- **Dependencies**: RQ-TAG-002, RQ-NFR-002, RQ-NFR-006, ADR-DAT-002, ADR-TAG-001, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-TAG-004: Silent tag unlinking on deletion
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user confirms the deletion of a tag, the system SHALL silently remove that tag from all items that reference it.
- **Rationale**: The confirmation already stated the impact, so no further prompt per item is needed.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the tag "Kitchen" used by items A and B
  - When the user confirms the deletion of "Kitchen"
  - Then items A and B no longer reference "Kitchen", no further prompt is displayed and no association to the deleted tag remains stored
- **Dependencies**: RQ-TAG-003, RQ-OBJ-002, ADR-NFR-001, ADR-DAT-002, ADR-DAT-004, ADR-TAG-001

### RQ-TAG-005: Tag name uniqueness enforcement
- **Category**: Functional
- **EARS Type**: Unwanted-behavior
- **Statement**: IF the user creates or renames a tag with a trimmed name equal (case-insensitive) to the name of another tag, THEN the system SHALL reject the operation and SHALL display an error message.
- **Rationale**: Duplicate tags, differing only by case, split the items of one group.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the existing tag "Kitchen"
  - When the user creates the tag " kitchen " from the tag screen or from the item form, or renames another tag to "KITCHEN"
  - Then the operation is rejected with an error message and only one tag "Kitchen" exists
- **Dependencies**: RQ-TAG-002, RQ-OBJ-008, ADR-SCR-002, RQ-DSN-001, ADR-DSN-001

### RQ-TAG-006: Tag usage count display
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The system SHALL display on the tag management screen, for each tag, the number of items using it.
- **Rationale**: The user needs to spot unused or widely used tags.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the tag "Kitchen" used by 3 items and the tag "Attic" used by none
  - When the tag management screen is displayed
  - Then "Kitchen" shows 3 and "Attic" shows 0
- **Dependencies**: RQ-TAG-001, RQ-NFR-002, RQ-NFR-006, ADR-SCR-002, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

---

## Non-Functional Requirements

None
