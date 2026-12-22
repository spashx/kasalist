# PLAN-MIG-009: Stakeholder judgment fixes

## Overview
Application of the stakeholder answers of session MIG (2026-12-17) on the points left "to judge": replace the
legacy IDs still held by test descriptions (string literals of `test/`), and convert the EARS keyword WHERE of
RQ-SEC-005, absent from the AGNOS template, into WHILE. Kept as decided: off-scale spacing steps 6 and 10
(FTR-DSN-001), the 38 compound RQ statements.

## References
- **Requirements**: RQ-MIG-001, RQ-MIG-002, RQ-MIG-005, RQ-SEC-005
- **ADRs**: ADR-SEC-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-MIG-044: Replace legacy references in test names
- **Tier**: M
- **Status**: Done
- **Description**: Replace the legacy IDs held by test descriptions in `test/` by their AGNOS IDs from MIGRATION-MAP.md.
- **Requirement refs**: RQ-MIG-005, RQ-MIG-001
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the Dart files of `lib/` and `test/`
  - When the legacy IDs of string literals are replaced
  - Then no legacy ID remains anywhere in them
  - And `flutter test` reports the same passing count
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: 32 legacy IDs replaced in 21 test files (binary rewrite, line endings kept), 0 unmapped; grep of legacy patterns over the Dart files of `lib/` and `test/`: 0. `flutter analyze`: No issues found. `flutter test`: 575 passed, 0 skipped, 0 failed (same count).
- **Assumptions**: None

### TASK-MIG-045: Convert app lock optional-feature clause
- **Tier**: S
- **Status**: Done
- **Description**: Rewrite the WHERE clause of RQ-SEC-005 as a WHILE state clause on device authentication support.
- **Requirement refs**: RQ-SEC-005, RQ-MIG-002
- **ADR refs**: ADR-SEC-001
- **Acceptance Criteria**:
  - Given RQ-SEC-005
  - When the clause is converted
  - Then the statement uses only AGNOS EARS keywords and keeps the same behaviour
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: N/A (Tier S)
- **Assumptions**: None

### TASK-MIG-046: Cite code-derived requirements in sources
- **Tier**: M
- **Status**: Done
- **Description**: Cite the eight requirements written from the code in TASK-MIG-014 (RQ-BCK-005, RQ-BCK-006, RQ-DET-006, RQ-MED-011, RQ-MED-012, RQ-SEC-006, RQ-SEC-007, RQ-SET-004), found cited nowhere in `lib/` and `test/`, in the code and tests that implement them, and add the missing tests of RQ-BCK-005 and RQ-SET-004.
- **Requirement refs**: RQ-MIG-005, RQ-BCK-005, RQ-BCK-006, RQ-DET-006, RQ-MED-011, RQ-MED-012, RQ-SEC-006, RQ-SEC-007, RQ-SET-004
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given each of the eight requirements
  - When `lib/` and `test/` are searched for its ID
  - Then it is found in the implementing code and in at least one test
  - And the reminder dismissal and the currency relabelling are covered by passing tests
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: Found by the status computation of TASK-NFR-004 (8 RQs cited in no Dart file). Implementing declarations located with tree-sitter from the files named in each RQ rationale; IDs added to 11 `lib/` files (headers and the specific doc comments) and 7 existing test files; grep per RQ: each found in lib (1-2 files) and test (1-2 files). New tests: `backup_reminder_card_test.dart` (2) and RQ-SET-004 case in `app_formatters_test.dart` (1), green at first run as they document existing behaviour. `flutter analyze`: No issues found. `flutter test`: 578 passed, 0 skipped, 0 failed. Tree-sitter audit: 232 files, 1150 declarations, 0 without RQ, 0 legacy. CRLF unchanged on every edited file.
- **Assumptions**: A new application start is modelled by a fresh ProviderContainer (the dismissal provider is in memory only); currency relabelling tested at the formatter level, where the amount is rendered.
