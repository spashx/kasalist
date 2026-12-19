# PLAN-EXP-004: Professional insurance report

## Overview
Redesign of the PDF insurance report requested by the stakeholder in session YOL: professional layout with cover,
table of contents, running header and footer in the visual identity, room valuation summary, and invoices appended
as cross-referenced annexes.

## References
- **Requirements**: RQ-EXP-010, RQ-EXP-011, RQ-EXP-012, RQ-EXP-013, RQ-EXP-014
- **ADRs**: ADR-EXP-004, ADR-EXP-003, ADR-DSN-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-EXP-010: Redesign insurance report layout
- **Tier**: L
- **Status**: Not Started
- **Description**: Restyle the PDF report (cover, table of contents, running header and footer, identity palette and typeface) and add the room valuation summary before the annexes.
- **Requirement refs**: RQ-EXP-010, RQ-EXP-013
- **ADR refs**: ADR-EXP-004
- **Acceptance Criteria**:
  - Given a report of several items in several rooms
  - When the PDF is generated
  - Then it has a cover, a table of contents, running headers and footers, and a room summary with subtotals and a grand total after the item pages
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: Pending
- **Assumptions**: Pending

### TASK-EXP-011: Append invoice annexes
- **Tier**: L
- **Status**: Not Started
- **Description**: Append the invoices of the reported items as numbered annexes (PDF pages rasterised, images embedded), cross-referenced from item pages and the table of contents, with a placeholder for unreadable files.
- **Requirement refs**: RQ-EXP-011, RQ-EXP-012, RQ-EXP-014
- **ADR refs**: ADR-EXP-004
- **Acceptance Criteria**:
  - Given items with a PDF invoice, an image invoice and a corrupted invoice
  - When the PDF is generated
  - Then annexes A1..A3 follow the room summary, item pages cite "Annex An, page p", and the corrupted one states it could not be included
- **Dependencies**: TASK-EXP-010
- **Assignee**: AI
- **Verification**: Pending
- **Assumptions**: Pending
