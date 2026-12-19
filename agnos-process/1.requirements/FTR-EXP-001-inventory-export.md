# FTR-EXP-001: Inventory export

## Overview
Export of a selection of items as a PDF report or as a ZIP archive holding the report and the media
files, choice of the format, save location, native sharing and opening of the generated file, and the
content and rendering of the insurance-grade PDF report. Requirements RQ-EXP-001 to RQ-EXP-014, including the export of the displayed items, the professional report
layout, the invoice annexes and the room valuation summary.
Decrypted copies written for export are covered by RQ-SEC-004 (FTR-SEC-001).
Legacy: top-level-requirements-ai-reviewed.md v3.0 §2.8, §4.8; features-v2.md FEAT-18, FEAT-19; top-level-requirements-ai-reviewed-implementation-status.md Appendix B, Appendix C ISS-004; functional-analysis-v1.fr.md §1.7, §3.14, B5, B13, B15

## Stakeholders
- **Owner**: Project stakeholder (product owner)
- **Consumers**: Application user (item owner), insurer or loss adjuster receiving the report, OS share and save services, item selection (FTR-SEL-001), item detail view (FTR-DET-001)

---

## Functional Requirements

### RQ-EXP-001: PDF report export
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL allow the user to export a selection of items as a PDF report including the photos and all properties of each item.
- **Rationale**: The report is the document the user hands to an insurer to justify the possessions.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a selection of two items with photos and properties
  - When the user exports the selection as a PDF report
  - Then a PDF file is generated
  - And it holds the photos and all properties of both items
- **Dependencies**: ADR-NFR-001, ADR-EXP-001, ADR-EXP-003

### RQ-EXP-002: ZIP archive export to chosen location
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL allow the user to export a selection of items as a ZIP archive containing the PDF report and all associated media files, the storage location being chosen by the user through the Save as action offered once the archive is generated (RQ-EXP-006).
- **Rationale**: The insurer needs the original proof files next to the report, stored where the user can find them.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a selection of items with media files
  - When the user exports the selection as a ZIP archive and selects Save as
  - Then the native save dialog asks for the storage location
  - And the archive written there holds the PDF report and every media file of the selection
- **Dependencies**: RQ-EXP-001, RQ-EXP-006, ADR-NFR-001, ADR-EXP-001, ADR-EXP-002

### RQ-EXP-003: Native sharing of export files
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL allow the user to share the generated PDF report or ZIP archive through the native OS share mechanism (email, messaging applications, etc.).
- **Rationale**: The report must reach the insurer through the channels the user already uses.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a generated PDF report or ZIP archive
  - When the user selects Share
  - Then the native OS share sheet opens with that file attached
- **Dependencies**: RQ-EXP-001, RQ-EXP-002, ADR-NFR-001, ADR-NFR-002, ADR-EXP-001

### RQ-EXP-004: Export format choice
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user requests an export, the application SHALL ask the user to choose between a PDF report and a ZIP archive before generating the file.
- **Rationale**: The first version always generated a PDF first and required a new PDF export before each ZIP archive.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a selection of items
  - When the user requests an export
  - Then the application asks to choose between "PDF report" and "ZIP archive"
  - And no file is generated before the user has chosen
- **Dependencies**: RQ-EXP-001, RQ-EXP-002, RQ-NFR-002, RQ-NFR-006, ADR-SCR-002, ADR-NFR-003, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-EXP-005: Archive entry path naming
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL use "/" as path separator in every entry name of the ZIP archive and SHALL never write two entries with the same name into one archive, a repeated name receiving the suffix " (2)", " (3)" and so on before its extension.
- **Rationale**: Platform path separators and identical media file names produced unreadable paths or overwritten entries in the archive.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a selection holding two media files both named "image.jpg"
  - When the ZIP archive is generated on Windows
  - Then no entry name contains "\"
  - And the archive holds two entries with distinct names, one per media file, the second ending with "image (2).jpg"
- **Dependencies**: RQ-EXP-002, ADR-SCR-002, RQ-DSN-001, ADR-DSN-001

### RQ-EXP-006: Post-export action offer
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN an export file has been generated, the application SHALL offer the actions Share, Save as (native save dialog on Windows and Android) and Open, and SHALL exit multi-selection mode.
- **Rationale**: The first version left the selection mode active and showed only a raw file path after export.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the user in multi-selection mode requesting an export
  - When the export file has been generated
  - Then the actions Share, Save as and Open are offered
  - And multi-selection mode is exited
  - When the user selects Save as on Windows or Android
  - Then the native save dialog opens
- **Dependencies**: RQ-EXP-003, RQ-EXP-004, RQ-NFR-002, RQ-NFR-006, ADR-SCR-002, ADR-NFR-003, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-EXP-007: Insurance report content
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL generate a PDF report containing a cover page with the generation date and the owner information (RQ-SET-002); a summary table listing for each item its name, category, room, acquisition date, purchase price and replacement value, with the totals of both amounts; then one section per item with all its properties, its photos and the list of its documents with their types.
- **Rationale**: The first report had no summary, no totals and no owner information, which an insurance claim requires.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given owner information set in the settings and two items with prices, photos and typed documents
  - When the PDF report is generated
  - Then the cover page shows the generation date and the owner information
  - And the summary table lists both items with name, category, room, acquisition date, purchase price and replacement value, with the totals of both amounts
  - And each item has a section with all its properties, its photos and its documents listed with their types
- **Dependencies**: RQ-EXP-001, RQ-SET-002, RQ-MED-010, ADR-NFR-004, ADR-EXP-003

### RQ-EXP-008: Localised self-contained report rendering
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL produce the PDF report in the active language, with an embedded Unicode font, and with photos downscaled so that their longest edge does not exceed 1600 pixels.
- **Rationale**: The first report was English-only, used a non-embedded font that risked unrendered characters such as "€", and carried full-size photos.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the active language set to French and an item whose photo is 2560 pixels wide
  - When the PDF report is generated
  - Then the report labels are in French
  - And the PDF embeds a Unicode font that renders "€" and "œ"
  - And the longest edge of the embedded photo is at most 1600 pixels
- **Dependencies**: RQ-EXP-001, RQ-LNG-001, ADR-EXP-003

---

### RQ-EXP-009: Displayed items export
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user requests the export of the displayed items from the main screen, the application SHALL start the export flow (RQ-EXP-004) with all the items currently displayed after search and filters, without requiring multi-selection mode.
- **Rationale**: Exporting a filtered view required entering selection mode and selecting all (UX proposal 12, session YOL).
- **Priority**: Should
- **Acceptance Criteria**:
  - Given ten items and the room filter "Kitchen" displaying three of them
  - When the user requests the export of the displayed items
  - Then the export flow starts with exactly these three items
  - Given no displayed item
  - When the main screen is shown
  - Then the export of the displayed items is unavailable
- **Dependencies**: RQ-EXP-004, RQ-SCR-004, RQ-SCR-007, RQ-SCR-013, RQ-SEL-004, RQ-NFR-002, RQ-NFR-006, RQ-DSN-001, ADR-DSN-001

---

### RQ-EXP-010: Professional report layout
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL lay out the PDF report with a cover page, a table of contents, a running header holding the report title and the owner name on every page after the cover, a footer holding the page number out of the total page count, and the palette and typeface of the visual identity (RQ-NFR-006).
- **Rationale**: The stakeholder asked for an extremely professional report to hand to an insurer (session YOL).
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a report of three items generated with the owner "Camille Durand"
  - When the PDF is generated
  - Then page 1 is a cover page and a table of contents lists the sections with their page numbers
  - And every page after the cover shows the report title and "Camille Durand" in its header and "Page n / N" in its footer
  - And the headings use the visual identity typeface and accent colour
- **Dependencies**: RQ-EXP-001, RQ-EXP-007, RQ-EXP-008, RQ-NFR-006, RQ-SET-002, RQ-DSN-001, ADR-DSN-001

---

### RQ-EXP-011: Invoice annexes
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the PDF report includes items with documents of type invoice (RQ-MED-010), the application SHALL append every such invoice at the end of the report as a numbered annex (A1, A2, ...), each annex opening with the annex number, the item name and the document name, followed by every page of a PDF invoice or by the image of an image invoice.
- **Rationale**: The insurer needs the proofs of purchase inside the report, not only their file names (session YOL).
- **Priority**: Must
- **Acceptance Criteria**:
  - Given item "Laptop" with the two-page invoice "invoice.pdf" and item "Bike" with the image invoice "receipt.jpg"
  - When the PDF report is generated
  - Then the report ends with annex A1 holding the two pages of "invoice.pdf" under a heading naming "Laptop"
  - And annex A2 holding the image of "receipt.jpg" under a heading naming "Bike"
  - And documents of another type are not appended
- **Dependencies**: RQ-EXP-001, RQ-EXP-007, RQ-MED-003, RQ-MED-010, RQ-SEC-004

---

### RQ-EXP-012: Annex cross-references
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL reference each annex of the PDF report (RQ-EXP-011) by its number and its first page number in the document list of the item page and in the table of contents.
- **Rationale**: A reader of the item page must find its proof without browsing the annexes.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given item "Laptop" whose invoice is annex A1 starting on page 9
  - When the PDF report is generated
  - Then the document list of the "Laptop" page shows "invoice.pdf - Annex A1, page 9"
  - And the table of contents lists annex A1 with page 9
- **Dependencies**: RQ-EXP-010, RQ-EXP-011

---

### RQ-EXP-013: Room valuation summary
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the PDF report is generated, the application SHALL insert after the item pages and before the annexes a table grouping the items by room, items without room being grouped last under "No room", listing each item with its declared value (replacement value, else purchase price), a subtotal per room and the grand total of the report.
- **Rationale**: The insurer assesses the cover room by room (session YOL).
- **Priority**: Must
- **Acceptance Criteria**:
  - Given "Laptop" (Office, replacement value 1650 EUR), "Desk" (Office, purchase price 300 EUR), "Sofa" (Living room, purchase price 1240 EUR) and "Bike" without room (replacement value 2299 EUR)
  - When the PDF report is generated
  - Then the room summary lists Office with Laptop 1650 EUR, Desk 300 EUR and a subtotal of 1950 EUR, Living room with Sofa 1240 EUR and a subtotal of 1240 EUR, then No room with Bike 2299 EUR and a subtotal of 2299 EUR
  - And the grand total is 5489 EUR
  - And the room summary is placed after the last item page and before annex A1
- **Dependencies**: RQ-EXP-007, RQ-EXP-010, RQ-OBJ-019, RQ-SCR-006, RQ-LNG-002

---

### RQ-EXP-014: Unreadable invoice annex
- **Category**: Functional
- **EARS Type**: Unwanted-behavior
- **Statement**: IF an invoice cannot be read or rendered while the PDF report is generated, THEN the application SHALL still produce the report and SHALL state in the corresponding annex that the document could not be included.
- **Rationale**: One damaged file must not prevent the user from sending the report.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given item "Laptop" whose invoice file is corrupted
  - When the PDF report is generated
  - Then the report is produced
  - And annex A1 names "Laptop" and states that the document could not be included
- **Dependencies**: RQ-EXP-011, RQ-EXP-008

---

## Non-Functional Requirements

None
