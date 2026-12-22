# PLAN-MIG-005: Design system foundation

## Overview
Fifth migration plan of FTR-MIG-001: introduction of the design system required by MANDATORY DESIGN SYSTEM
(open point of CHECKPOINT-MIG-002 and CHECKPOINT-MIG-003). The design system is instantiated from the
`agnos-design-system` template and describes the existing "Sérénité" identity (RQ-NFR-006, DEC-DOS-004) as
three token tiers; its ADR settles the ADR-NFR-003 vs ADR-DOS-001 theme conflict by the precedence order of
RQ-MIG-008 (v3 > v2). Documentation only in this session: the code migration to the three tiers is handed
off to the next session (see Handoff).

## References
- **Requirements**: RQ-MIG-008, RQ-NFR-002, RQ-NFR-006, RQ-DSN-001, RQ-DSN-002, RQ-DSN-003
- **ADRs**: ADR-DSN-001, ADR-DOS-001 (DEC-DOS-004), ADR-NFR-003

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-MIG-028: Write design system feature file
- **Tier**: M
- **Status**: Done
- **Description**: Instantiate the design-system template as FTR-DSN-001 with its requirements, filled from the token source `lib/core/theme/app_theme.dart` and the visual constants found in `lib/`.
- **Requirement refs**: RQ-DSN-001, RQ-DSN-002, RQ-DSN-003, RQ-NFR-006
- **ADR refs**: ADR-DOS-001 (DEC-DOS-004)
- **Acceptance Criteria**:
  - Given the template and the current token source
  - When FTR-DSN-001 is written
  - Then no `[...]` placeholder remains and every global value matches `app_theme.dart`
  - And each RQ-DSN statement is in EARS format with Gherkin criteria
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: FTR-DSN-001 written with RQ-DSN-001..003 (EARS: Ubiquitous, Unwanted-behavior, Ubiquitous; Gherkin criteria). Placeholder grep `[...]`: 0. Script check: 16 palette rows match the 16 `AppPalette` constants of `app_theme.dart`, 0 mismatch. Cited RQ IDs all exist in the index (0 unknown); ring owner corrected from RQ-DOS-001 to RQ-DOS-002 after title check. `agnos-index` exit 0. Tests: N/A, documentation only (0 run, 0 skipped).
- **Assumptions**: Trigram DSN chosen (free, design system); global token names (sand.100, sage.600...) and spacing/radius/stroke/icon scales inferred from the values found in `lib/`; off-scale 10 and icon scale ranges left to settle at migration; Material 3 state layers taken as the state rules (current behaviour).

### TASK-MIG-029: Write design system decision record
- **Tier**: L
- **Status**: Done
- **Description**: Write ADR-DSN-001 (token tiers, token module, verification test) and mark DEC-NFR-012..014 of ADR-NFR-003 superseded by DEC-DOS-004 under RQ-MIG-008, DEC-NFR-015 kept.
- **Requirement refs**: RQ-DSN-001, RQ-DSN-002, RQ-DSN-003, RQ-MIG-008, RQ-NFR-002, RQ-NFR-006
- **ADR refs**: ADR-DSN-001, ADR-DOS-001, ADR-NFR-003
- **Acceptance Criteria**:
  - Given FTR-DSN-001
  - When ADR-DSN-001 is written
  - Then it follows the ADR template with DEC-DSN IDs and at least two Mermaid diagrams
  - And DEC-NFR-012, DEC-NFR-013 and DEC-NFR-014 read "Superseded by DEC-DOS-004"; DEC-NFR-015 stays in force
- **Dependencies**: TASK-MIG-028
- **Assignee**: AI
- **Verification**: ADR-DSN-001 written: sections Status..Diagram of the ADR template, DEC-DSN-001..004 as `###` headings, 3 Mermaid diagrams (class, sequence, flowchart). ADR-NFR-003: `grep -c 'Superseded by DEC-DOS-004'` = 3 (DEC-NFR-012..014). Theme mode claim checked by grep: no `ThemeMode` in `lib/`, `darkTheme` set at `lib/main.dart:99`, default `themeMode` = system; wording of ADR-DSN-001 and FTR-DSN-001 §2.1 corrected accordingly. `agnos-index` exit 0. Tests: N/A, documentation only (0 run, 0 skipped).
- **Assumptions**: Acceptance criterion corrected before closure: whole-ADR supersession would retire DEC-NFR-015, still in force; check test chosen as a `RegExp` scan (no new dependency) rather than an analyzer plugin.

## Handoff (next session)
Planned, not started, to be detailed in a new plan: (1) restructure `lib/core/theme/` into global, semantic
and component tiers (DEC-DSN-001..002); (2) move the about 91 local visual constants and the 19 raw visual
literals of `lib/` found on 2026-12-17 into tokens; (3) add the raw-literal check test (RQ-DSN-002,
DEC-DSN-003); (4) add design-system IDs to the dependencies of UI requirements and ADRs.
