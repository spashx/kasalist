# PLAN-DOS-001: Insurance dossier dashboard

## Overview
Delivered v3.0 design: dossier domain rules, dashboard header, room cards, photo-first grid and the Sérénité theme with the bundled Manrope typeface (DEC-DOS-001..DEC-DOS-004).
Legacy: WP-10

## References
- **Requirements**: RQ-DOS-001, RQ-DOS-002, RQ-DOS-003, RQ-DOS-004, RQ-SCR-006, RQ-SCR-011, RQ-SCR-012, RQ-NFR-006
- **ADRs**: ADR-DOS-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-DOS-001: Implement dossier domain rules
- **Tier**: L
- **Status**: Done
- **Description**: Add pure functions for justified items, dossier summary, next action, warranty alert and room summaries (DEC-DOS-001).
- **Requirement refs**: RQ-DOS-001, RQ-DOS-003, RQ-DOS-004, RQ-SCR-011
- **ADR refs**: ADR-DOS-001
- **Acceptance Criteria**:
  - Given an item with an invoice document and a purchase price
  - When the dossier rules evaluate it
  - Then it is justified
- **Dependencies**: TASK-DET-010
- **Assignee**: AI
- **Verification**: Retro-documented: commit 3077fdd (feat(design-v3): insurance dossier dashboard, photo grid, Sérénité identity (WP-10))
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-DOS-002: Implement dossier dashboard header
- **Tier**: L
- **Status**: Done
- **Description**: Show greeting, total value, justified count, progress ring, next action and warranty alert as list header (DEC-DOS-002).
- **Requirement refs**: RQ-DOS-002, RQ-DOS-003, RQ-DOS-004, RQ-SCR-006
- **ADR refs**: ADR-DOS-001
- **Acceptance Criteria**:
  - Given no search, filter or selection active
  - When the main screen is displayed
  - Then the dashboard shows the figures, the next action opening the edit screen and the warranty alert opening the detail view
- **Dependencies**: TASK-DOS-001
- **Assignee**: AI
- **Verification**: Retro-documented: commit 3077fdd (feat(design-v3): insurance dossier dashboard, photo grid, Sérénité identity (WP-10))
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-DOS-003: Implement room summary cards
- **Tier**: L
- **Status**: Done
- **Description**: Show one card per room with count, total value and up to three thumbnails, applying the room filter on selection (DEC-DOS-002).
- **Requirement refs**: RQ-SCR-011
- **ADR refs**: ADR-DOS-001
- **Acceptance Criteria**:
  - Given items with rooms and no active search, filter or selection
  - When the user selects a room card
  - Then the room filter is applied
- **Dependencies**: TASK-DOS-001
- **Assignee**: AI
- **Verification**: Retro-documented: commit 3077fdd (feat(design-v3): insurance dossier dashboard, photo grid, Sérénité identity (WP-10))
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-DOS-004: Implement photo-first grid card
- **Tier**: L
- **Status**: Done
- **Description**: Show each grid item as a square photo with overlaid value and warranty indicator, then the name (DEC-DOS-003).
- **Requirement refs**: RQ-SCR-012
- **ADR refs**: ADR-DOS-001
- **Acceptance Criteria**:
  - Given the grid layout
  - When an item with a warranty indicator is displayed
  - Then value and indicator are overlaid on its square photo
- **Dependencies**: TASK-DET-010
- **Assignee**: AI
- **Verification**: Retro-documented: commit 3077fdd (feat(design-v3): insurance dossier dashboard, photo grid, Sérénité identity (WP-10))
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-DOS-005: Apply Sérénité visual theme
- **Tier**: L
- **Status**: Done
- **Description**: Add the sand and sage light and dark palettes with soft rounded cards and contrast tests (DEC-DOS-004).
- **Requirement refs**: RQ-NFR-006
- **ADR refs**: ADR-DOS-001
- **Acceptance Criteria**:
  - Given light or dark mode
  - When any screen is displayed
  - Then it uses the Sérénité palette and every text meets a 4.5:1 contrast ratio
- **Dependencies**: TASK-DET-010
- **Assignee**: AI
- **Verification**: Retro-documented: commit 3077fdd (feat(design-v3): insurance dossier dashboard, photo grid, Sérénité identity (WP-10))
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-DOS-006: Bundle Manrope typeface
- **Tier**: L
- **Status**: Done
- **Description**: Ship the Manrope font files with their licence and use them in the theme (DEC-DOS-004).
- **Requirement refs**: RQ-NFR-006
- **ADR refs**: ADR-DOS-001
- **Acceptance Criteria**:
  - Given a device without network access
  - When the application is displayed
  - Then texts use the bundled Manrope typeface
- **Dependencies**: TASK-DOS-005
- **Assignee**: AI
- **Verification**: Retro-documented: commit 3077fdd (feat(design-v3): insurance dossier dashboard, photo grid, Sérénité identity (WP-10))
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list
