# PLAN-OBJ-003: Insurance-oriented domain model

## Overview
Delivered v2 domain layer: money value object, condition and document type enumerations, new item and media attachment fields, application settings entity, validation error codes and missing-last sorting.
Legacy: WP-A1

## References
- **Requirements**: RQ-OBJ-001, RQ-OBJ-019, RQ-MED-010, RQ-SET-003, RQ-SCR-002, RQ-LNG-001
- **ADRs**: ADR-NFR-004, ADR-DAT-004, ADR-LNG-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-OBJ-003: Implement money value object
- **Tier**: L
- **Status**: Done
- **Description**: Add the Money value object holding an integer number of minor units (DEC-NFR-016, DEC-NFR-017).
- **Requirement refs**: RQ-OBJ-019
- **ADR refs**: ADR-NFR-004
- **Acceptance Criteria**:
  - Given a monetary amount input
  - When it is parsed
  - Then non-negative amounts with at most two decimals are accepted and any other input is rejected
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline); tests: commit 90176e7 (test(lot-A): unit tests for v2 foundations)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-OBJ-004: Define item condition enumeration
- **Tier**: L
- **Status**: Done
- **Description**: Add the ItemCondition enumeration new, very good, good, fair, poor (DEC-DAT-014).
- **Requirement refs**: RQ-OBJ-001
- **ADR refs**: ADR-DAT-004
- **Acceptance Criteria**:
  - Given an item
  - When its condition is set
  - Then only the values new, very good, good, fair and poor are possible
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline); tests: commit 90176e7 (test(lot-A): unit tests for v2 foundations)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-OBJ-005: Define document type enumeration
- **Tier**: L
- **Status**: Done
- **Description**: Add the DocumentType enumeration invoice, warranty, user manual, certificate, other (DEC-DAT-014).
- **Requirement refs**: RQ-MED-010
- **ADR refs**: ADR-DAT-004
- **Acceptance Criteria**:
  - Given a document attachment
  - When its type is set
  - Then it is one of invoice, warranty, user manual, certificate / appraisal, other
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline); tests: commit 90176e7 (test(lot-A): unit tests for v2 foundations)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-OBJ-006: Extend item entity fields
- **Tier**: L
- **Status**: Done
- **Description**: Add the nine optional insurance properties to Item with a clearable copyWith (DEC-DAT-014).
- **Requirement refs**: RQ-OBJ-001
- **ADR refs**: ADR-DAT-004
- **Acceptance Criteria**:
  - Given an item
  - When brand, model, prices, place of purchase, room, condition, warranty end date or notes are set or cleared
  - Then the item holds or clears each optional property
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline); tests: commit 90176e7 (test(lot-A): unit tests for v2 foundations)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-OBJ-007: Extend media attachment entity
- **Tier**: L
- **Status**: Done
- **Description**: Rename the media path to a relative storage key and add document type and sort order (DEC-DAT-011, DEC-DAT-014).
- **Requirement refs**: RQ-MED-010
- **ADR refs**: ADR-DAT-004
- **Acceptance Criteria**:
  - Given a media attachment
  - When it is created
  - Then it carries a relative storage key, a document type for documents and a sort order
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline); tests: commit 90176e7 (test(lot-A): unit tests for v2 foundations)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-OBJ-008: Implement application settings entity
- **Tier**: L
- **Status**: Done
- **Description**: Add the immutable AppSettings entity and the SettingsRepository contract (DEC-DAT-013).
- **Requirement refs**: RQ-SET-003
- **ADR refs**: ADR-DAT-004
- **Acceptance Criteria**:
  - Given user settings
  - When they are read with no stored value
  - Then each setting takes its default value
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline); tests: commit 90176e7 (test(lot-A): unit tests for v2 foundations)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-OBJ-009: Return validation error codes
- **Tier**: L
- **Status**: Done
- **Description**: Make domain validation return codes that the presentation layer translates (DEC-LNG-003).
- **Requirement refs**: RQ-OBJ-001, RQ-LNG-001
- **ADR refs**: ADR-LNG-001
- **Acceptance Criteria**:
  - Given an item with a missing mandatory property
  - When it is validated
  - Then the domain returns an error code, not a display text
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline); tests: commit 90176e7 (test(lot-A): unit tests for v2 foundations)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-OBJ-010: Place missing sort keys last
- **Tier**: L
- **Status**: Done
- **Description**: Add the SortOption comparison placing items without the sort value last whatever the direction (DEC-NFR-019).
- **Requirement refs**: RQ-SCR-002
- **ADR refs**: ADR-NFR-004
- **Acceptance Criteria**:
  - Given items of which some lack the sort property
  - When the list is sorted ascending or descending
  - Then the items lacking the property are placed last
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline); tests: commit 90176e7 (test(lot-A): unit tests for v2 foundations)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list; sorting rule attributed to this work package by the legacy implementation status
