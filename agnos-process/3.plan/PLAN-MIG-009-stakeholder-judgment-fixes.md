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
- **Status**: Not Started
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
