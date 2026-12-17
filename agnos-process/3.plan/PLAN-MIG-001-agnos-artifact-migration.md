# PLAN-MIG-001: AGNOS artifact migration

## Overview
First migration plan of FTR-MIG-001: conversion of the legacy requirement documents, ADRs and plan of
`agnos-process/` to AGNOS artifacts. Source-code traceability (RQ-MIG-005, RQ-MIG-007) is delivered by a
following plan, to respect the 10-task batch limit.

## References
- **Requirements**: RQ-MIG-001, RQ-MIG-002, RQ-MIG-003, RQ-MIG-004, RQ-MIG-005, RQ-MIG-006, RQ-MIG-007
- **ADRs**: None

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-MIG-001: Write migration feature file
- **Tier**: M
- **Status**: Done
- **Description**: Write FTR-MIG-001 with the migration requirements and this plan file.
- **Requirement refs**: RQ-MIG-001, RQ-MIG-002, RQ-MIG-003, RQ-MIG-004, RQ-MIG-005, RQ-MIG-006, RQ-MIG-007
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the approved migration scope
  - When the files are written and the index regenerated
  - Then FTR-MIG-001, RQ-MIG-001..007, PLAN-MIG-001 and TASK-MIG-001..010 are indexed without duplicate
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: `agnos-index`: 112 entries, 33 documents, exit 0 (no duplicate); FTR-MIG-001, RQ-MIG-001..007, PLAN-MIG-001, TASK-MIG-001..010 indexed
- **Assumptions**: Requirement IDs RQ-<TRI>-<NNN> already conform and are kept; one FTR per functional trigram (user answer 1)

### TASK-MIG-002: Build legacy identifier mapping
- **Tier**: M
- **Status**: Done
- **Description**: Write `agnos-process/MIGRATION-MAP.md` mapping FEAT-NN, ADR-NNN, D-NN and WP-* to FTR, ADR, DEC and PLAN identifiers.
- **Requirement refs**: RQ-MIG-001
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the D-NN references found in `lib/` and `test/`
  - When each one is looked up in the mapping
  - Then exactly one DEC-<TRI>-<NNN> is found
- **Dependencies**: TASK-MIG-001
- **Assignee**: AI
- **Verification**: MIGRATION-MAP.md: 25 legacy ADR, 119 legacy D (118 + D-15-1, 0 duplicate), 20 legacy FEAT, 31 PLAN rows; loop over the 91 distinct legacy D-NN of lib/ and test/: 0 BAD (each matches exactly one row)
- **Assumptions**: ADR trigram = dominant RQ trigram of the ADR; DEC trigram = its ADR trigram; one PLAN per implemented v1 ADR (v1 had no plan file)

### TASK-MIG-003: Consolidate legacy requirement baseline
- **Tier**: M
- **Status**: Done
- **Description**: Merge the five legacy requirement documents into one requirement inventory per trigram and list their contradictions.
- **Requirement refs**: RQ-MIG-002
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the five legacy requirement documents
  - When the inventory is produced
  - Then every RQ ID cited in code appears once with its latest wording and every contradiction is listed
- **Dependencies**: TASK-MIG-002
- **Assignee**: AI
- **Verification**: MIGRATION-REQUIREMENTS-REVIEW.md: 93 RQ rows (1 per legacy RQ of top-level-requirements-ai-reviewed.md); loop over the 93 legacy RQ headings: 0 MISSING in FTR files; contradictions and gaps listed per RQ, none resolved
- **Assumptions**: Latest wording = top-level-requirements-ai-reviewed.md v3.0 with [v2.0]/[v3.0] amendments merged; review produced per trigram group by 3 analysts then merged

### TASK-MIG-004: Write item-centric feature files
- **Tier**: M
- **Status**: Done
- **Description**: Write the FTR files of trigrams OBJ, SCR, SEL, TAG, DET and DOS.
- **Requirement refs**: RQ-MIG-002
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the consolidated inventory
  - When the FTR files are written
  - Then every RQ of these trigrams follows the AGNOS template with EARS and Gherkin
- **Dependencies**: TASK-MIG-003
- **Assignee**: AI
- **Verification**: 6 FTR files: OBJ 20 RQ, SCR 12, SEL 5, TAG 6, DET 5, DOS 4; each RQ has EARS Type, Priority, Dependencies, Given/When/Then; RQ of these trigrams cited in lib/ and test/: 0 MISSING; 0 duplicate between FTR files
- **Assumptions**: Priority Must (no legacy priority); Gherkin derived from statements; UI RQ depend on RQ-NFR-002, RQ-NFR-006, ADR-NFR-003, DEC-DOS-004 (no dedicated design-system RQ/ADR yet)

### TASK-MIG-005: Write storage-centric feature files
- **Tier**: M
- **Status**: Done
- **Description**: Write the FTR files of trigrams MED, EXP, BCK, SEC and DAT.
- **Requirement refs**: RQ-MIG-002
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the consolidated inventory
  - When the FTR files are written
  - Then every RQ of these trigrams follows the AGNOS template with EARS and Gherkin
- **Dependencies**: TASK-MIG-003
- **Assignee**: AI
- **Verification**: 5 FTR files: MED 10 RQ, EXP 8, BCK 4, SEC 5, DAT 2; each RQ has EARS Type, Priority, Dependencies, Given/When/Then; RQ of these trigrams cited in lib/ and test/: 0 MISSING
- **Assumptions**: Priority Must (no legacy priority); Gherkin derived from statements; RQ-DAT-001 NFR Type Portability chosen; combined legacy behaviors kept as Complex EARS to preserve IDs

### TASK-MIG-006: Write cross-cutting feature files
- **Tier**: M
- **Status**: Done
- **Description**: Write the FTR files of trigrams SET, LNG, ABT and NFR.
- **Requirement refs**: RQ-MIG-002
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the consolidated inventory
  - When the FTR files are written
  - Then every RQ of these trigrams follows the AGNOS template with EARS and Gherkin
- **Dependencies**: TASK-MIG-003
- **Assignee**: AI
- **Verification**: 4 FTR files (SET 3 RQ, LNG 2, ABT 1, NFR 6); each RQ has EARS Type, Priority, Dependencies, Given/When/Then; loop over RQ-SET/LNG/ABT/NFR cited in lib/ and test/: 0 MISSING; index duplicates only legacy-vs-FTR (removed by TASK-MIG-010); 0 test generated (documentation only)
- **Assumptions**: Priority Must where legacy gives none (12 RQ); Gherkin derived from statements (no legacy criteria); RQ-NFR-001/002 have no legacy threshold, stated as such; review in TASK-MIG-003 report

### TASK-MIG-007: Convert first legacy decision records
- **Tier**: M
- **Status**: Done
- **Description**: Convert legacy ADR-001..ADR-013 to AGNOS ADR files with DEC headings, as given by the mapping.
- **Requirement refs**: RQ-MIG-003
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the mapping of legacy ADR-001..ADR-013
  - When the ADR files are converted
  - Then each follows the AGNOS ADR template with its DEC headings and two Mermaid diagrams
- **Dependencies**: TASK-MIG-002
- **Assignee**: AI
- **Verification**: 13 ADR files; each has the 6 template sections, 1 Statement per DEC, 1 classDiagram + 1 sequence/state diagram; all 119 MIGRATION-MAP DEC defined exactly once across the 25 ADR files (0 mismatch)
- **Assumptions**: ADR-EXP-002 Superseded by ADR-SCR-002 (code evidence); ADR-NFR-003 kept Accepted, DEC-NFR-012..014 superseded by DEC-DOS-004 in Consequences; Proposed legacy status set Accepted when implemented

### TASK-MIG-008: Convert second legacy decision records
- **Tier**: M
- **Status**: Done
- **Description**: Convert legacy ADR-014..ADR-025 to AGNOS ADR files with DEC headings, as given by the mapping.
- **Requirement refs**: RQ-MIG-003
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the mapping of legacy ADR-014..ADR-025
  - When the ADR files are converted
  - Then each follows the AGNOS ADR template with its DEC headings and two Mermaid diagrams
- **Dependencies**: TASK-MIG-002
- **Assignee**: AI
- **Verification**: 12 ADR files; each has the 6 template sections, 1 Statement per DEC, >=2 Mermaid (1 classDiagram + 1 sequence/state); 57 DEC of legacy ADR-014..025 rows each defined once (0 mismatch); MIGRATION-MAP titles aligned for 4 renamed ADR
- **Assumptions**: Legacy Proposed status set Accepted when implemented in code; superseded decisions recorded in Consequences; Mermaid syntax checked by reading, not rendered

### TASK-MIG-009: Rebuild delivered work plans
- **Tier**: M
- **Status**: Done
- **Description**: Rebuild PLAN and TASK files from PLAN-v2 work packages, legacy ADR phases and git history.
- **Requirement refs**: RQ-MIG-004
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given PLAN-v2 and the git log
  - When the plan files are written
  - Then every legacy work package maps to one PLAN and each Done task cites its commit
- **Dependencies**: TASK-MIG-002
- **Assignee**: AI
- **Verification**: 31 PLAN files, 1 per MIGRATION-MAP PLAN row (0 NOFILE); 109 tasks (103 Done, 6 Not Started for release v2), 0 TASK duplicate; all 10 template fields present on 119/119 tasks; legacy IDs only in Legacy notes or quoted commit subjects
- **Assumptions**: v1 history squashed in commit a4de41a: 17 v1 tasks retro-documented from legacy status; tiers inferred where legacy gives none; commit 29df2c7 spread over 7 plans; commit 79b3b4a and test_screens harness have no PLAN (reported)

### TASK-MIG-010: Archive legacy process documents
- **Tier**: S
- **Status**: Done
- **Description**: Move the converted legacy documents to `agnos-process/_legacy/` and regenerate the index.
- **Requirement refs**: RQ-MIG-006
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the converted legacy documents
  - When they are moved
  - Then they are only under `agnos-process/_legacy/` and the index has no duplicate
- **Dependencies**: TASK-MIG-004, TASK-MIG-005, TASK-MIG-006, TASK-MIG-007, TASK-MIG-008, TASK-MIG-009
- **Assignee**: AI
- **Verification**: N/A (Tier S)
- **Assumptions**: Folder readme files kept in place; _legacy/ mirrors the 1/2/3 sub-folders
