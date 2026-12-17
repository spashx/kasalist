# PLAN-LNG-001: Bilingual interface localisation

## Overview
Delivered v2 French/English localisation infrastructure, extraction of every v1 string, locale resolution and locale-aware formatting (DEC-LNG-001..DEC-LNG-004).
Legacy: WP-A5

## References
- **Requirements**: RQ-LNG-001, RQ-LNG-002, RQ-OBJ-006
- **ADRs**: ADR-LNG-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-LNG-001: Set up ARB localisation
- **Tier**: L
- **Status**: Done
- **Description**: Configure gen-l10n with English template and French ARB files (DEC-LNG-001).
- **Requirement refs**: RQ-LNG-001
- **ADR refs**: ADR-LNG-001
- **Acceptance Criteria**:
  - Given the language set to French or English
  - When any screen is displayed
  - Then all its texts are in that language
- **Dependencies**: TASK-OBJ-010
- **Assignee**: AI
- **Verification**: Retro-documented: commit 96d0847 (feat(lot-A): French/English localization infrastructure and v1 string extraction)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the commit body

### TASK-LNG-002: Extract v1 interface strings
- **Tier**: L
- **Status**: Done
- **Description**: Replace every v1 _Strings class by ARB keys with ICU plurals (DEC-LNG-002).
- **Requirement refs**: RQ-LNG-001
- **ADR refs**: ADR-LNG-001
- **Acceptance Criteria**:
  - Given a v1 screen
  - When it is rendered
  - Then no user-visible literal remains outside the ARB files
- **Dependencies**: TASK-LNG-001
- **Assignee**: AI
- **Verification**: Retro-documented: commit 96d0847 (feat(lot-A): French/English localization infrastructure and v1 string extraction)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the commit body

### TASK-LNG-003: Resolve locale from settings
- **Tier**: L
- **Status**: Done
- **Description**: Use the language setting, falling back to the OS language when French or English, English otherwise (DEC-LNG-004).
- **Requirement refs**: RQ-LNG-001
- **ADR refs**: ADR-LNG-001
- **Acceptance Criteria**:
  - Given the language setting is system default
  - When the OS language is neither French nor English
  - Then the interface is in English
- **Dependencies**: TASK-LNG-001
- **Assignee**: AI
- **Verification**: Retro-documented: commit 96d0847 (feat(lot-A): French/English localization infrastructure and v1 string extraction)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the commit body

### TASK-LNG-004: Translate validation error codes
- **Tier**: L
- **Status**: Done
- **Description**: Map domain validation codes to localized messages (DEC-LNG-003).
- **Requirement refs**: RQ-LNG-001, RQ-OBJ-006
- **ADR refs**: ADR-LNG-001
- **Acceptance Criteria**:
  - Given a validation error code
  - When it is displayed
  - Then the message is shown in the active language
- **Dependencies**: TASK-LNG-001, TASK-OBJ-009
- **Assignee**: AI
- **Verification**: Retro-documented: commit 96d0847 (feat(lot-A): French/English localization infrastructure and v1 string extraction)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the commit body

### TASK-LNG-005: Implement locale-aware formatters
- **Tier**: L
- **Status**: Done
- **Description**: Add date and amount formatters and enumeration labels following the active language (DEC-LNG-004).
- **Requirement refs**: RQ-LNG-002
- **ADR refs**: ADR-LNG-001
- **Acceptance Criteria**:
  - Given a date and a monetary amount
  - When they are displayed in French then in English
  - Then each is formatted per the active language
- **Dependencies**: TASK-LNG-003
- **Assignee**: AI
- **Verification**: Retro-documented: commit 706e6ac (feat(lot-A): shared v2 contracts (routes, document opener, formatters, enum labels, watchItem))
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the commit body; commit 706e6ac is shared with TASK-DET-001 and TASK-DET-003 (routes, document opener)
