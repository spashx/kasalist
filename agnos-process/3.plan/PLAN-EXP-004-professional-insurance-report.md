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
- **Status**: Done
- **Description**: Restyle the PDF report (cover, table of contents, running header and footer, identity palette and typeface) and add the room valuation summary before the annexes.
- **Requirement refs**: RQ-EXP-010, RQ-EXP-013
- **ADR refs**: ADR-EXP-004
- **Acceptance Criteria**:
  - Given a report of several items in several rooms
  - When the PDF is generated
  - Then it has a cover, a table of contents, running headers and footers, and a room summary with subtotals and a grand total after the item pages
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: `pdf_export_service_impl_test.dart` (14 passed): pages 2..11 carry header "Inventaire des biens Camille Durand" and footer "Page n / 11", no "Page 1 / 11" (cover without footer); page 2 lists Récapitulatif 3, Fiches des biens 4, Laptop 4, Sofa 6, Valorisation par pièce 7; page 7 lists Bureau, Salon, Sans pièce with subtotals and "Total général $5,189.00"; `/FontFile2` + `Manrope` embedded; `/Outlines` present. `room_valuation_test.dart` 3 passed (RQ-EXP-013 example: 1950/1240/2299, grand total 5489). `report_style_test.dart` 3 passed (palette = `SemanticColors.light`, type scale = report tokens). `design_system_check_test.dart` 8 passed with the report files in scope. Visual check: demo French report, 16 A4 pages rendered with pdftoppm and reviewed. `flutter analyze`: No issues found; `flutter test`: 789 passed, 0 skipped, 0 failed.
- **Assumptions**: Rooms are ordered by first appearance in the exported list (the RQ-EXP-013 example lists Office before Living room). Item sheets that do not fit one page continue on the next page. The new report type-scale globals (`fontSize8`..`fontSize30`) were added as the lead asked; FTR-DSN-001 §9 asks the stakeholder to approve new global tokens. Roboto stays as glyph fallback (DEC-EXP-017).

### TASK-EXP-011: Append invoice annexes
- **Tier**: L
- **Status**: Done
- **Description**: Append the invoices of the reported items as numbered annexes (PDF pages rasterised, images embedded), cross-referenced from item pages and the table of contents, with a placeholder for unreadable files.
- **Requirement refs**: RQ-EXP-011, RQ-EXP-012, RQ-EXP-014
- **ADR refs**: ADR-EXP-004
- **Acceptance Criteria**:
  - Given items with a PDF invoice, an image invoice and a corrupted invoice
  - When the PDF is generated
  - Then annexes A1..A3 follow the room summary, item pages cite "Annex An, page p", and the corrupted one states it could not be included
- **Dependencies**: TASK-EXP-010
- **Assignee**: AI
- **Verification**: `pdf_export_service_impl_test.dart`: annex A1 (2-page PDF) on pages 8-9 with "Annexe A1", "Laptop", "Page 1 sur 2 du document"; A2 (JPEG) on page 10 naming Bike; A3 (corrupted) on page 11 naming Sofa with "Ce document n'a pas pu être inclus dans le rapport."; sheet lines "invoice.pdf - Annexe A1, page 8", "receipt.jpg - Annexe A2, page 10", "invoice.pdf - Annexe A3, page 11"; manual not annexed; table of contents "Annexe A1 : invoice.pdf (Laptop) 8" .. "(Sofa) 11". `report_annexes_test.dart` 4 passed (numbering, 1600 px rendering, document closed, renderer cache cleaned once, damaged PDF / undecodable / missing file give empty annexes). `report_texts_builder_test.dart` 2 passed ("invoice.pdf - Annex A1, page 9" in English). `flutter test`: 789 passed, 0 skipped, 0 failed.
- **Assumptions**: A file is rendered as PDF when it starts with `%PDF`, otherwise decoded as an image. The rasteriser cleanup runs once per report, only when a PDF was opened. pdfx rendering on a device (Android, Windows) was not run here: tests use a fake rasteriser and the visual check used pdftoppm.

### TASK-EXP-012: Fit summary table header
- **Tier**: M
- **Status**: Done
- **Description**: Give the summary table short column labels (room, acquisition, replacement) and column widths sized to their content, so that headers and usual item names hold on one line in English and French.
- **Requirement refs**: RQ-EXP-007, RQ-EXP-010
- **ADR refs**: ADR-EXP-004
- **Acceptance Criteria**:
  - Given a report in English or French
  - When the summary table is rendered
  - Then its header shows the short labels "Room", "Acquired", "Purchase price", "Replacement" (fr: "Pièce", "Acquis le", "Prix d'achat", "Remplacement") on one line each
  - And the dates and an item name of up to about 25 characters hold on one line
- **Dependencies**: TASK-EXP-010
- **Assignee**: AI
- **Verification**: 2 new tests (summary short labels in PDF text; en/fr labels from l10n) failing before the change, then passing; `flutter analyze` No issues found; `flutter test` 791 passed, 0 skipped, 0 failed; visual check of the summary page rendered with pdftoppm in English and French: headers and dates on one line, a 29-character French name wraps.
- **Assumptions**: Column shares derived from Manrope widths measured with Pillow at 9 pt plus cell padding; "Replacement" / "Remplacement" used as short label, the cover and room valuation notes defining the declared value; full labels kept on the item sheets.
