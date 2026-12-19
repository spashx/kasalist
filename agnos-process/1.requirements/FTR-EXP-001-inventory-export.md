# FTR-EXP-001: Inventory export

## Overview
Export of a selection of items as a PDF report or as a ZIP archive holding the report and the media
files, choice of the format, save location, native sharing and opening of the generated file, and the
content and rendering of the insurance-grade PDF report. Requirements RQ-EXP-001 to RQ-EXP-009, including the export of the displayed items.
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

## Non-Functional Requirements

None
