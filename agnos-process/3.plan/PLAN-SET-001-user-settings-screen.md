# PLAN-SET-001: User settings screen

## Overview
Delivered v2 settings screen reachable from the main screen: language, currency and owner information.
Legacy: WP-1

## References
- **Requirements**: RQ-SET-001, RQ-SET-002, RQ-LNG-001, RQ-BCK-004
- **ADRs**: ADR-DAT-004, ADR-LNG-001, ADR-SCR-002

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-SET-001: Implement settings screen
- **Tier**: M
- **Status**: Done
- **Description**: Add the settings screen, its controller and the route reached from the main screen (DEC-SCR-004).
- **Requirement refs**: RQ-SET-001, RQ-BCK-004
- **ADR refs**: ADR-SCR-002, ADR-DAT-004
- **Acceptance Criteria**:
  - Given the main screen
  - When the user opens the settings
  - Then the settings screen is displayed
- **Dependencies**: TASK-OBJ-010, TASK-DAT-006, TASK-MED-008, TASK-SEC-004, TASK-LNG-005, TASK-MED-013
- **Assignee**: AI
- **Verification**: Retro-documented: commit 794baeb (feat(WP-1): settings screen)
- **Assumptions**: Tier inherited from the legacy work package (M); task split from the work package scope list; dependency on lot A represented by the last task of each lot A plan

### TASK-SET-002: Implement language selection
- **Tier**: M
- **Status**: Done
- **Description**: Offer system default, French and English in the settings (DEC-LNG-004).
- **Requirement refs**: RQ-SET-002, RQ-LNG-001
- **ADR refs**: ADR-LNG-001
- **Acceptance Criteria**:
  - Given the settings screen
  - When the user selects French
  - Then the interface switches to French
- **Dependencies**: TASK-SET-001
- **Assignee**: AI
- **Verification**: Retro-documented: commit 794baeb (feat(WP-1): settings screen)
- **Assumptions**: Tier inherited from the legacy work package (M)

### TASK-SET-003: Implement currency selection
- **Tier**: M
- **Status**: Done
- **Description**: Offer EUR, USD, GBP, CHF and CAD with EUR by default (DEC-DAT-013).
- **Requirement refs**: RQ-SET-002
- **ADR refs**: ADR-DAT-004
- **Acceptance Criteria**:
  - Given the settings screen
  - When the user selects a currency
  - Then the selected currency becomes the default currency
- **Dependencies**: TASK-SET-001
- **Assignee**: AI
- **Verification**: Retro-documented: commit 794baeb (feat(WP-1): settings screen)
- **Assumptions**: Tier inherited from the legacy work package (M)

### TASK-SET-004: Implement owner information fields
- **Tier**: M
- **Status**: Done
- **Description**: Add optional full name, postal address, insurer name and policy number fields (DEC-DAT-013).
- **Requirement refs**: RQ-SET-002
- **ADR refs**: ADR-DAT-004
- **Acceptance Criteria**:
  - Given the settings screen
  - When the user enters owner information
  - Then it is stored for use in reports
- **Dependencies**: TASK-SET-001
- **Assignee**: AI
- **Verification**: Retro-documented: commit 794baeb (feat(WP-1): settings screen)
- **Assumptions**: Tier inherited from the legacy work package (M)
