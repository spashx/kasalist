# PLAN-DAT-004: Data layer v2

## Overview
Delivered v2 data layer: schema v2 with automatic migration, settings repository and v2 mappers.
Legacy: WP-A2

## References
- **Requirements**: RQ-NFR-005, RQ-SET-003, RQ-OBJ-001, RQ-TAG-004, RQ-MED-010
- **ADRs**: ADR-DAT-004

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-DAT-004: Implement schema migration to v2
- **Tier**: L
- **Status**: Done
- **Description**: Add the v2 columns and settings table with one Drift migration, enable foreign keys and clean orphan rows (DEC-DAT-010).
- **Requirement refs**: RQ-NFR-005, RQ-TAG-004
- **ADR refs**: ADR-DAT-004
- **Acceptance Criteria**:
  - Given a database created by the previous schema version
  - When the application starts
  - Then it is migrated without loss of any item, tag, custom property, media attachment or tag association
- **Dependencies**: TASK-OBJ-010
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline); tests: commit 90176e7 (test(lot-A): unit tests for v2 foundations)
- **Assumptions**: Tier inherited from the legacy work package (L); foreign key and orphan cleanup belong to the migration per the commit body

### TASK-DAT-005: Implement settings repository
- **Tier**: L
- **Status**: Done
- **Description**: Add the settings DAO and repository storing one encrypted database row per setting (DEC-DAT-013).
- **Requirement refs**: RQ-SET-003
- **ADR refs**: ADR-DAT-004
- **Acceptance Criteria**:
  - Given a changed user setting
  - When it is saved and the application restarts
  - Then the setting is read back from the encrypted database
- **Dependencies**: TASK-OBJ-010
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline); tests: commit 90176e7 (test(lot-A): unit tests for v2 foundations)
- **Assumptions**: Tier inherited from the legacy work package (L)

### TASK-DAT-006: Extend data mappers
- **Tier**: L
- **Status**: Done
- **Description**: Map the new item and media attachment columns between rows and domain entities (DEC-DAT-014).
- **Requirement refs**: RQ-OBJ-001, RQ-MED-010
- **ADR refs**: ADR-DAT-004
- **Acceptance Criteria**:
  - Given an item with every v2 property
  - When it is saved and read back
  - Then every v2 property is preserved
- **Dependencies**: TASK-OBJ-010
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline); tests: commit 90176e7 (test(lot-A): unit tests for v2 foundations)
- **Assumptions**: Tier inherited from the legacy work package (L)
