# FTR-MIG-001: AGNOS process conformity

## Overview
Migration of the legacy engineering artifacts of `agnos-process/` (requirement documents, legacy ADR-001..ADR-025
with legacy decisions D-01..D-118, PLAN-v2 work packages) and of the source-code traceability comments to the AGNOS
standard: FTR, RQ, ADR, DEC, PLAN and TASK identifiers in the `<TYPE>-<TRI>-<NNN>` format, AGNOS templates,
and function-level traceability in `lib/` and `test/`. Requirement IDs `RQ-<TRI>-<NNN>` already conform and
are kept unchanged. The functional behavior of the application is out of scope.

## Stakeholders
- **Owner**: Project stakeholder (session MIG)
- **Consumers**: Developers and AI agents working on the project, `agnos-index`, `agnos-perf-center`

---

## Functional Requirements

### RQ-MIG-001: Legacy identifier mapping
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The repository SHALL provide, in `agnos-process/MIGRATION-MAP.md`, a table that maps every legacy artifact identifier (FEAT-NN, ADR-NNN, D-NN, WP-*) to its AGNOS identifier.
- **Rationale**: Keeps the history of legacy references readable and drives the mechanical replacement in source code.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the legacy ADR files ADR-001..ADR-025
  - When a reader looks up any decision D-NN cited in `lib/` or `test/`
  - Then `MIGRATION-MAP.md` gives exactly one DEC-<TRI>-<NNN> for it
- **Dependencies**: None

### RQ-MIG-002: Feature file conformity
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The AGNOS process artifacts SHALL hold every feature and requirement of `agnos-process/1.requirements/` in a `FTR-<TRI>-<NNN>` file that follows the AGNOS requirement file template, with EARS statements and Gherkin acceptance criteria.
- **Rationale**: Gives one consolidated, testable and indexable requirement baseline in place of five overlapping documents.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the regenerated `process.idx.md`
  - When every RQ ID cited in `lib/` or `test/` is searched in it
  - Then each one is defined once, in a FTR file, with all template fields
- **Dependencies**: RQ-MIG-001

### RQ-MIG-003: Decision record conformity
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The AGNOS process artifacts SHALL hold every architecture decision record in a `ADR-<TRI>-<NNN>` file that follows the AGNOS ADR template, declares each decision as a `### DEC-<TRI>-<NNN>` heading and holds at least one static and one dynamic Mermaid diagram.
- **Rationale**: Makes each decision individually referenceable from plans, tasks and code.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the converted ADR files
  - When the index is regenerated
  - Then every DEC of `MIGRATION-MAP.md` is indexed once and every ADR holds at least two Mermaid diagrams
- **Dependencies**: RQ-MIG-001

### RQ-MIG-004: Plan file conformity
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The AGNOS process artifacts SHALL record every delivered or planned work package in a `PLAN-<TRI>-<NNN>` file whose tasks are `TASK-<TRI>-<NNN>` entries that follow the AGNOS plan template.
- **Rationale**: Restores the RQ -> ADR -> PLAN -> TASK chain for the existing code base.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the legacy work packages of PLAN-v2 and the git history
  - When the plans are rebuilt
  - Then every legacy work package maps to one PLAN and each delivered task cites its commit
- **Dependencies**: RQ-MIG-001, RQ-MIG-002, RQ-MIG-003

### RQ-MIG-005: Source code traceability
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The source code SHALL cite in comments, for every hand-written Dart file of `lib/` and `test/`, the RQ IDs and DEC IDs the file implements in its header and the RQ IDs of each of its classes and functions in their doc comments.
- **Rationale**: Lets a user grep any requirement ID and find all related code, as required by MANDATORY TRACEABILITY.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the Dart files of `lib/` and `test/`, generated files excluded
  - When the traceability audit runs
  - Then no file, class or function lacks a RQ reference and no legacy `ADR-NNN` or `D-NN` reference remains
- **Dependencies**: RQ-MIG-001, RQ-MIG-002, RQ-MIG-003

### RQ-MIG-006: Legacy document archive
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN a legacy document has been converted, the repository SHALL keep it unchanged under `agnos-process/_legacy/`.
- **Rationale**: Preserves the original wording for audit without polluting the AGNOS folders.
- **Priority**: Should
- **Acceptance Criteria**:
  - Given a converted legacy document
  - When the migration is complete
  - Then the document is found under `agnos-process/_legacy/` and no longer under `1.requirements/`, `2.architecture/` or `3.plan/`
- **Dependencies**: RQ-MIG-002, RQ-MIG-003, RQ-MIG-004

### RQ-MIG-008: Specification precedence order
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN two sources of the specification contradict each other, the migrated requirement baseline SHALL follow the precedence order v3 requirements > v2 requirements > current code > v1 requirements, except RQ-NFR-004, which is widened to any physical keyboard.
- **Rationale**: Records the stakeholder decision of 2026-12-17 (CHECKPOINT-MIG-001) that settles the contradictions of MIGRATION-REQUIREMENTS-REVIEW.md.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a v2 or v3 requirement contradicted by the code
  - When the contradiction is resolved
  - Then the requirement is kept and the code defect is recorded for a code conformity task
  - Given a v1 requirement contradicted by the code
  - When the contradiction is resolved
  - Then the requirement is amended to state the coded behavior
  - Given a v1 requirement contradicted by a v2 or v3 requirement
  - When the contradiction is resolved
  - Then the v2 or v3 wording replaces the v1 wording
- **Dependencies**: RQ-MIG-002

---

## Non-Functional Requirements

### RQ-MIG-007: Application behavior preservation
- **Category**: Non-Functional
- **NFR Type**: Maintainability
- **EARS Type**: Ubiquitous
- **Statement**: The migration SHALL leave the executable code unchanged, with 0 `flutter analyze` error and 100 % of the tests passing before and after.
- **Metric**: 0 analyzer error; failed tests = 0; test count unchanged
- **Measurement Method**: `flutter analyze` and `flutter test` run before and after each code task
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the test suite result before a code traceability task
  - When the task is done
  - Then `flutter analyze` reports 0 error and `flutter test` reports the same number of passing tests
- **Dependencies**: RQ-MIG-005
