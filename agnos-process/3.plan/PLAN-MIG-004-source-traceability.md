# PLAN-MIG-004: Source code traceability

## Overview
Fourth migration plan of FTR-MIG-001: comment-only traceability of the hand-written Dart files of `lib/` and
`test/` (generated `*.g.dart` and `l10n/generated/` excluded). Baseline tree-sitter audit of session MIG
(2026-12-17): 227 files, every header cites a RQ; 809 of 1135 classes, functions and methods lack a RQ in the
comment just above them; 98 distinct legacy IDs (ADR-NNN, D-NN, WP-*, FEAT-NN) in 202 files, all mapped in
MIGRATION-MAP.md. Stakeholder answers: a declaration without RQ inherits the RQs of its enclosing class
comment, else of its file header; `test()` calls need no comment of their own (header, `main()` and test
descriptions suffice). Code is read and edited through tree-sitter comment nodes (project-rules.md, Code
reading); executable code is left unchanged (RQ-MIG-007).

## References
- **Requirements**: RQ-MIG-001, RQ-MIG-005, RQ-MIG-007
- **ADRs**: None

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-MIG-024: Replace legacy references in comments
- **Tier**: M
- **Status**: Done
- **Description**: Replace, inside the comment nodes of the hand-written Dart files of `lib/` and `test/`, every legacy ID (ADR-NNN, D-NN, WP-*, FEAT-NN) by its AGNOS ID from MIGRATION-MAP.md.
- **Requirement refs**: RQ-MIG-005, RQ-MIG-001, RQ-MIG-007
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the comment nodes of the Dart files of `lib/` and `test/`
  - When the legacy references are replaced
  - Then the tree-sitter audit finds no legacy ID in any comment
  - And the token stream of every file, comments excluded, is identical before and after
  - And `flutter analyze` reports 0 issue and `flutter test` the same passing count (546)
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: Tree-sitter replacement in comment nodes only: 620 references replaced in 202 files, map of 182 legacy IDs, 0 unmapped. Audit after: legacy_refs=0, legacy_files=0. Fingerprint (leaf tokens, comments excluded) compared on 227 files: 0 differing. `flutter analyze`: No issues found. `flutter test`: 546 passed, 0 skipped, 0 failed.
- **Assumptions**: Legacy IDs in 31 string literals (test descriptions) left unchanged, since RQ-MIG-005 targets comments and RQ-MIG-007 forbids executable changes; a legacy ID maps to the first AGNOS ID of its MIGRATION-MAP.md row; two legacy IDs mapping to the same AGNOS ID may now repeat it on one line.

### TASK-MIG-025: Add inherited references in lib
- **Tier**: M
- **Status**: Done
- **Description**: Give every class, function and method of `lib/` lacking a RQ in the comment just above it the RQs of its enclosing class comment, else of its file header.
- **Requirement refs**: RQ-MIG-005, RQ-MIG-007
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the declarations of `lib/` reported without RQ by the tree-sitter audit
  - When the inherited references are added
  - Then the audit reports 0 declaration without RQ in `lib/`
  - And the token stream of every file, comments excluded, is identical before and after
  - And `flutter analyze` reports 0 issue and `flutter test` the same passing count
- **Dependencies**: TASK-MIG-024
- **Assignee**: AI
- **Verification**: Tree-sitter insertion: 575 comment lines in 126 files of `lib/`, 0 skipped (matches the 575 missing of the audit). Audit after: `lib/` missing=0 in core, data, domain, main.dart, presentation. Fingerprint (comments excluded) on 227 files: 0 differing. `flutter analyze`: No issues found. `flutter test`: 546 passed, 0 skipped, 0 failed. Placement checked by diff on photos_section.dart (above `@override`).
- **Assumptions**: Inserted line is `///` when a doc comment precedes, `//` otherwise; header RQ lists are wrapped at 80 columns; a top-level class without RQ takes all header RQs, so a grep may return members unrelated to the RQ (accepted trade-off of the inheritance rule).

### TASK-MIG-026: Add inherited references in test
- **Tier**: M
- **Status**: Done
- **Description**: Apply the inheritance rule of TASK-MIG-025 to the classes, functions and methods of `test/`, `main()` included.
- **Requirement refs**: RQ-MIG-005, RQ-MIG-007
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the declarations of `test/` reported without RQ by the tree-sitter audit
  - When the inherited references are added
  - Then the audit reports 0 declaration without RQ in `test/`
  - And the token stream of every file, comments excluded, is identical before and after
  - And `flutter analyze` reports 0 issue and `flutter test` the same passing count
- **Dependencies**: TASK-MIG-024
- **Assignee**: AI
- **Verification**: Tree-sitter insertion: 234 comment lines in 71 files of `test/`, 0 skipped. Audit after: 1135 declarations, missing=0, legacy_refs=0 in `lib/` and `test/` (includes the 2 TASK-MIG-021 gaps: `UnsupportedPhotoException.toString`, `import_guard_test.dart` main). Fingerprint (comments excluded) on 227 files: 0 differing. `flutter analyze`: No issues found. `flutter test`: 546 passed, 0 skipped, 0 failed.
- **Assumptions**: Same insertion rule as TASK-MIG-025; `test()` calls left without comment (stakeholder answer).

### TASK-MIG-027: Record source traceability audit
- **Tier**: S
- **Status**: Not Started
- **Description**: Record the final audit figures and the open points of PLAN-MIG-004 in a session checkpoint.
- **Requirement refs**: RQ-MIG-005
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the final tree-sitter audit
  - When the checkpoint is written
  - Then it states the figures before and after and the remaining open points
- **Dependencies**: TASK-MIG-025, TASK-MIG-026
- **Assignee**: AI
- **Verification**: N/A (Tier S)
- **Assumptions**: None
