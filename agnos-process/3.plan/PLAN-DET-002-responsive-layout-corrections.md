# PLAN-DET-002: Responsive layout corrections

## Overview
Delivered v2.1 corrections found by the visual review: detail app bar overflow, wide-window photo cap and content-sized grid cards (DEC-DET-001..DEC-DET-003).
Legacy: WP-9

## References
- **Requirements**: RQ-DET-004, RQ-DET-005, RQ-SCR-010
- **ADRs**: ADR-DET-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-DET-008: Collapse detail actions on narrow bars
- **Tier**: M
- **Status**: Done
- **Description**: Show only Edit below 600 logical pixels and group the other actions in an overflow menu (DEC-DET-001).
- **Requirement refs**: RQ-DET-004
- **ADR refs**: ADR-DET-001
- **Acceptance Criteria**:
  - Given a detail app bar narrower than 600 logical pixels
  - When the detail view is displayed
  - Then only Edit is shown, Duplicate, Export and Delete are in an overflow menu, and the name fits on two lines
- **Dependencies**: TASK-DET-007, TASK-SCR-011
- **Assignee**: AI
- **Verification**: Retro-documented: commit 2fd46b5 (fix(ui): WP-9 UI review fixes -- detail app bar overflow, wide-window photo cap, content-sized grid rows)
- **Assumptions**: Tier inherited from the legacy work package (M); task split from the work package title

### TASK-DET-009: Cap detail photo height
- **Tier**: M
- **Status**: Done
- **Description**: Limit the main detail photo to 40 % of the window height, at most 360 logical pixels (DEC-DET-002).
- **Requirement refs**: RQ-DET-005
- **ADR refs**: ADR-DET-001
- **Acceptance Criteria**:
  - Given a 800 px high window
  - When the detail view is displayed
  - Then the main photo is at most 40 % of the window height and 360 logical pixels, centred with its aspect ratio
- **Dependencies**: TASK-DET-007
- **Assignee**: AI
- **Verification**: Retro-documented: commit 2fd46b5 (fix(ui): WP-9 UI review fixes -- detail app bar overflow, wide-window photo cap, content-sized grid rows)
- **Assumptions**: Tier inherited from the legacy work package (M); task split from the work package title

### TASK-DET-010: Size grid rows to content
- **Tier**: M
- **Status**: Done
- **Description**: Replace the fixed-extent grid by per-row content-sized rows (DEC-DET-003).
- **Requirement refs**: RQ-SCR-010
- **ADR refs**: ADR-DET-001
- **Acceptance Criteria**:
  - Given grid cards with and without warranty badge
  - When the grid is displayed
  - Then no empty space is reserved below the last line of a card
- **Dependencies**: TASK-SCR-005
- **Assignee**: AI
- **Verification**: Retro-documented: commit 2fd46b5 (fix(ui): WP-9 UI review fixes -- detail app bar overflow, wide-window photo cap, content-sized grid rows)
- **Assumptions**: Tier inherited from the legacy work package (M); task split from the work package title
