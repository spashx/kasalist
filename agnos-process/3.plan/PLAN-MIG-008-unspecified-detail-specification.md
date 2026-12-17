# PLAN-MIG-008: Unspecified detail specification

## Overview
The four details left unspecified by PLAN-MIG-002 (CHECKPOINT-MIG-002, MIGRATION-REQUIREMENTS-REVIEW.md) are
stated from the code, as rule 3 of RQ-MIG-008 orders when no requirement document decides (v3 > v2 > code > v1):
RQ-DOS-004 tie-break, RQ-LNG-002 exact formats, RQ-SET-002 field lengths, RQ-MED-003 accepted file types.
Code read with tree-sitter (project-rules.md, Code reading). No production code change.

## References
- **Requirements**: RQ-MIG-008, RQ-DOS-004, RQ-LNG-002, RQ-SET-002, RQ-MED-003
- **ADRs**: ADR-DOS-001, ADR-LNG-001 (DEC-LNG-004), ADR-MED-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-MIG-039: Specify warranty alert tie-break
- **Tier**: M
- **Status**: Done
- **Description**: State in RQ-DOS-004 that, between items equally close to today, the alert names the one listed first in the active sort order (`nextWarrantyAlert` keeps the first strict minimum), with a test.
- **Requirement refs**: RQ-DOS-004, RQ-SCR-005, RQ-MIG-008
- **ADR refs**: ADR-DOS-001
- **Acceptance Criteria**:
  - Given two items whose warranty ends are equally distant from today, one before and one after
  - When the warranty alert is computed on the items in the active sort order
  - Then it names the item listed first
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: Code read: `nextWarrantyAlert` (dossier.dart L109-123) keeps the first strict minimum of `end.difference(now).abs()`; items come from `itemListNotifierProvider`, sorted by the active `SortOption` (item_list_provider.dart L50). New test (both orders) passes at once, as expected for documented existing behaviour: `dossier_test.dart` 16 passed. RQ-DOS-004 statement, a Gherkin scenario and the RQ-SCR-005 dependency added.
- **Assumptions**: None

### TASK-MIG-040: Specify locale value formats
- **Tier**: M
- **Status**: Done
- **Description**: State in RQ-LNG-002 the coded formats (medium date, date with 24-hour time, amount with the locale currency symbol and 2 decimals, input amount with the locale decimal separator) and add the direct test the review found missing.
- **Requirement refs**: RQ-LNG-002, RQ-MIG-008
- **ADR refs**: ADR-LNG-001 (DEC-LNG-004)
- **Acceptance Criteria**:
  - Given 2026-12-12 14:05 and 1234.50 EUR
  - When formatted in French and in English
  - Then the date is "12 déc. 2026" / "Dec 12, 2026", the date-time adds "14:05", the amount uses the French or English separators and symbol position with 2 decimals
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: Formats read in `app_formatters.dart` (`DateFormat.yMMMd`, `.add_Hm()`, `NumberFormat.currency` with `simpleCurrency` symbol and 2 decimals, `moneyInput` decimal separator); actual intl output probed in a throw-away test (fr uses U+202F grouping and U+00A0 before the symbol). New `test/core/formatting/app_formatters_test.dart`: 2 passed. RQ-LNG-002 statement and one Gherkin scenario added. `flutter analyze`: No issues found. `flutter test`: 575 passed, 0 skipped, 0 failed.
- **Assumptions**: The statement names CLDR patterns rather than literal strings so that other languages added later stay covered; the scenario gives the fr/en literals.

### TASK-MIG-041: Specify owner field lengths
- **Tier**: S
- **Status**: Not Started
- **Description**: State in RQ-SET-002 that the owner fields have no length limit, that blank text is stored as not provided, and that the postal address field shows up to 4 lines.
- **Requirement refs**: RQ-SET-002, RQ-MIG-008
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given RQ-SET-002
  - When the owner field rules are added
  - Then they match `settings_controller.dart` (trim, blank = null) and `settings_screen.dart` (no maxLength, 4 address lines)
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: N/A (Tier S)
- **Assumptions**: None

### TASK-MIG-042: Specify accepted document types
- **Tier**: S
- **Status**: Not Started
- **Description**: State in RQ-MED-003 that any file type is accepted and that several files may be selected at once, as `pickDocuments` does.
- **Requirement refs**: RQ-MED-003, RQ-MIG-008
- **ADR refs**: ADR-MED-001
- **Acceptance Criteria**:
  - Given RQ-MED-003
  - When the accepted types are added
  - Then they match `FilePicker.platform.pickFiles(allowMultiple: true)` with the default any-type filter
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: N/A (Tier S)
- **Assumptions**: None

### TASK-MIG-043: Record detail specification outcome
- **Tier**: S
- **Status**: Not Started
- **Description**: Record in MIGRATION-REQUIREMENTS-REVIEW.md that the four details are specified, and note the unverified initial directory of the document picker.
- **Requirement refs**: RQ-MIG-008
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the "Still open" sentence of the review
  - When the outcome is recorded
  - Then it names TASK-MIG-039..042 and the document picker directory point
- **Dependencies**: TASK-MIG-039, TASK-MIG-040, TASK-MIG-041, TASK-MIG-042
- **Assignee**: AI
- **Verification**: N/A (Tier S)
- **Assumptions**: None
