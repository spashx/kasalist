# PLAN-MIG-002: Specification alignment

## Overview
Second migration plan of FTR-MIG-001: alignment of the migrated requirements and decision records with the
stakeholder precedence order recorded in CHECKPOINT-MIG-001 (v3 requirements > v2 requirements > current code >
v1 requirements), application of the MIGRATION-AUDIT.md fixes and record of the resolved contradictions of
MIGRATION-REQUIREMENTS-REVIEW.md. Documentation only: no code change; code defects are left to PLAN-MIG-003.

## References
- **Requirements**: RQ-MIG-002, RQ-MIG-003, RQ-MIG-008
- **ADRs**: None

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-MIG-011: Write specification precedence requirement
- **Tier**: M
- **Status**: Done
- **Description**: Add RQ-MIG-008, the precedence order between requirement versions and code, to FTR-MIG-001.
- **Requirement refs**: RQ-MIG-008
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the stakeholder decisions of CHECKPOINT-MIG-001
  - When FTR-MIG-001 is edited and the index regenerated
  - Then RQ-MIG-008 is indexed once with all template fields
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: `agnos-index`: 422 entries, 75 documents, exit 0 (no duplicate); `RQ-MIG-008|90-109` indexed once; all 8 template fields present. Tests: N/A, documentation only (0 run, 0 skipped).
- **Assumptions**: RQ-MIG-008 placed under Functional; EARS Event-driven (trigger = contradiction); RQ-NFR-004 exception kept inside the statement

### TASK-MIG-012: Align item-centric requirements
- **Tier**: M
- **Status**: Done
- **Description**: Amend the OBJ, SCR, SEL, TAG, DET and DOS requirements flagged in MIGRATION-REQUIREMENTS-REVIEW.md per RQ-MIG-008.
- **Requirement refs**: RQ-MIG-002, RQ-MIG-008
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given a contradiction listed for these trigrams in MIGRATION-REQUIREMENTS-REVIEW.md
  - When the requirement is amended
  - Then its wording follows the precedence of RQ-MIG-008 and no listed contradiction remains open
- **Dependencies**: TASK-MIG-011
- **Assignee**: AI
- **Verification**: Amended (code re-read this session): RQ-SCR-001 list+grid, row content per item_list_tile.dart/item_display.dart; RQ-SCR-004 searched fields per item_search_filter.dart; RQ-SCR-010 content per RQ-SCR-012 (v3); RQ-SEL-003 all/tag/category/room among displayed items per filter_select_sheet.dart (v2 RQ-SEL-004). Kept, no change needed: RQ-OBJ-001/003/009 (v2 wording already retained), RQ-DOS-003 (v3 edit screen overrides RQ-OBJ-009), RQ-DOS-004/RQ-OBJ-020 (no conflict), RQ-OBJ-007/RQ-TAG-004/RQ-DET-002 (status notes only). `agnos-index`: 422 entries, exit 0. Tests: N/A, documentation only (0 run, 0 skipped).
- **Assumptions**: RQ-SCR-001 list row content taken from the code (code > v1); RQ-DOS-002 first-name derivation, RQ-OBJ-004 testability, gaps without contradiction left to TASK-MIG-015 / TASK-MIG-017; ADR-SEL-001 "tap -> EditScreen" left to TASK-MIG-016

### TASK-MIG-013: Align cross-cutting requirements
- **Tier**: M
- **Status**: Done
- **Description**: Amend the DAT, SEC, BCK, MED, EXP, NFR, ABT, LNG and SET requirements flagged in MIGRATION-REQUIREMENTS-REVIEW.md per RQ-MIG-008.
- **Requirement refs**: RQ-MIG-002, RQ-MIG-008
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given a contradiction listed for these trigrams in MIGRATION-REQUIREMENTS-REVIEW.md
  - When the requirement is amended
  - Then its wording follows the precedence of RQ-MIG-008 and no listed contradiction remains open
- **Dependencies**: TASK-MIG-011
- **Assignee**: AI
- **Verification**: Amended (code re-read this session): RQ-EXP-002 location via Save as of RQ-EXP-006, fallback removed (save_location_service_impl.dart has none); RQ-DAT-001 records in SQLite, media files outside (app_database.dart holds settings table); RQ-ABT-001 package identifier removed (home_overflow_menu.dart); RQ-NFR-004 any physical keyboard (home_screen.dart CallbackShortcuts, no platform check). Kept: RQ-MED-003, RQ-SEC-001, RQ-SEC-005, RQ-BCK-004, RQ-EXP-001 (latest wording already retained); RQ-BCK-001, RQ-MED-007 (v2 kept, code defects for PLAN-MIG-003); RQ-NFR-002 vs RQ-NFR-006 (decision-level, TASK-MIG-016). LNG, SET: no contradiction listed. `agnos-index`: 422 entries, exit 0. Tests: N/A, documentation only (0 run, 0 skipped).
- **Assumptions**: RQ-NFR-006 "card radius 20-24" vs `AppConstants.cardBorderRadius = 8` on form photo tiles: tiles read as non-card, recorded for confirmation in PLAN-MIG-003; RQ-EXP-002 EARS type changed to Ubiquitous after the WHEN/IF clauses were removed

### TASK-MIG-014: Write requirements for uncovered behaviors
- **Tier**: M
- **Status**: Done
- **Description**: Write new RQs, from the code, for the coded behaviors that no requirement covers.
- **Requirement refs**: RQ-MIG-002, RQ-MIG-008
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given a coded behavior listed without requirement in MIGRATION-REQUIREMENTS-REVIEW.md
  - When the new RQ is written
  - Then it is indexed once, states the coded behavior and cites the source file
- **Dependencies**: TASK-MIG-012, TASK-MIG-013
- **Assignee**: AI
- **Verification**: 8 RQs written from code re-read this session: RQ-MED-011 (startup_maintenance.dart), RQ-MED-012 (photo_processor.dart 320 px / q80), RQ-BCK-005 (backup_reminder_card.dart), RQ-BCK-006 (restore_recovery.dart), RQ-SEC-006 (settings_screen.dart), RQ-SEC-007 (app_lock_controller.dart, lock_screen.dart), RQ-SET-004 (money.dart), RQ-DET-006 (home_screen.dart). `agnos-index`: 430 entries, exit 0, each indexed once. Tests: N/A, documentation only (0 run, 0 skipped).
- **Assumptions**: Behaviors taken from the review gaps (ADR-only decisions D-88, D-91, D-94, D-95, D-97, D-99, D-67, D-101 and thumbnail spec); RQ-MED-006 title already uses "Unreferenced media file cleanup", so the new startup RQ is titled "Orphan media removal at startup"

### TASK-MIG-015: Write requirements for coded parameters
- **Tier**: M
- **Status**: Done
- **Description**: Write or amend RQs to state the parameters left unspecified by the requirements and fixed in the code.
- **Requirement refs**: RQ-MIG-002, RQ-MIG-008
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given a parameter listed as unspecified in MIGRATION-REQUIREMENTS-REVIEW.md
  - When the RQ is written or amended
  - Then it states the value read from the code and cites the source file
- **Dependencies**: TASK-MIG-014
- **Assignee**: AI
- **Verification**: Amended from code re-read this session: RQ-SCR-011 room card order (dossier.dart sort), RQ-OBJ-018 12 predefined categories (enum_labels.dart, app_en.arb), RQ-OBJ-019 12 integer digits (money.dart), RQ-EXP-005 " (n)" suffix (zip_export_service_impl.dart), RQ-DOS-002 first word of owner name (dossier_header.dart). `agnos-index` exit 0. Tests: N/A, documentation only (0 run, 0 skipped).
- **Assumptions**: Left open (no deterministic code value): RQ-DOS-004 tie-break (first item in iteration order), RQ-LNG-002 exact formats (intl defaults), RQ-SET-002 field lengths (none coded), RQ-MED-003 file types (any); PBKDF2 parameters kept in ADR-BCK-001 only

### TASK-MIG-016: Align decision records
- **Tier**: L
- **Status**: Done
- **Description**: Update the ADR and DEC entries whose cited requirements were amended or created by TASK-MIG-012..015.
- **Requirement refs**: RQ-MIG-003, RQ-MIG-008
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given an RQ amended or created in this plan
  - When the ADRs citing it are reviewed
  - Then no DEC contradicts it and the index has no duplicate
- **Dependencies**: TASK-MIG-015
- **Assignee**: AI
- **Verification**: Re-tiered M -> L (DEC amendment rule), approved under the user's autonomy grant. Amended: DEC-ABT-002 (version only) and ADR-ABT-001 context (RQ-ABT-001); DEC-SCR-011 any physical keyboard (RQ-NFR-004); ADR-SCR-001 context (RQ-SCR-004 fields). RQ citations added to ADR-MED-002 (RQ-MED-011/012), ADR-BCK-001 (RQ-BCK-005/006), ADR-SEC-001 (RQ-SEC-006/007), ADR-NFR-004 (RQ-SET-004), ADR-SCR-002 (RQ-DET-006). grep of ADRs for "package identifier", "on Windows", "documents folder", "all item properties": remaining hits are historical context or superseded ADR-EXP-002. `agnos-index` exit 0, no duplicate. Tests: N/A, documentation only (0 run, 0 skipped).
- **Assumptions**: ADR-SEL-001 "tap opened the edit screen" is v1 history in Context, kept; its DEC-SEL-001 ("navigates otherwise") is consistent with RQ-OBJ-009. ADR-NFR-003 vs ADR-DOS-001 theme conflict left to TASK-MIG-017/018 (audit item)

### TASK-MIG-017: Apply mechanical audit fixes
- **Tier**: L
- **Status**: Done
- **Description**: Apply the "Mechanical" fixes of MIGRATION-AUDIT.md section 9.
- **Requirement refs**: RQ-MIG-002, RQ-MIG-003
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the mechanical fix list of MIGRATION-AUDIT.md
  - When each fix is applied
  - Then each listed finding is resolved and the index has no duplicate
- **Dependencies**: TASK-MIG-016
- **Assignee**: AI
- **Verification**: Re-tiered M -> L (7 DEC statements amended), approved under the user's autonomy grant. Audit §9 Mechanical: 1 RQ-NFR-005 Complex (WHILE+WHEN); 2 RQ-OBJ-009 Complex; 3 PLAN-MIG-001 refs + RQ-MIG-005/007; 4 PLAN-BCK-001/PLAN-SEC-002 WP-1 -> PLAN-SET-001/TASK-SET-004; 5 "legacy" prefix in FTR-MIG-001 and PLAN-MIG-001 (grep of unprefixed ADR-0nn/D-nn in PLAN-MIG-001: 0 hit); 6 RQ-MIG-002..005 Ubiquitous "The AGNOS process artifacts / The source code SHALL"; 7 DEC-DAT-004, DEC-EXP-005, DEC-MED-007, DEC-NFR-011, DEC-OBJ-008, DEC-TAG-002, DEC-TAG-003 rewritten to use/apply/expose ... for <purpose>; 8 `agnos-index` exit 0. Tests: N/A, documentation only (0 run, 0 skipped).
- **Assumptions**: Statement meaning of each DEC kept unchanged, only the verb and purpose form changed

### TASK-MIG-018: Rename flagged artifact titles
- **Tier**: M
- **Status**: Done
- **Description**: Rename the titles flagged in MIGRATION-AUDIT.md as recommended and record "tag" as a domain noun in agnos-process/project-rules.md.
- **Requirement refs**: RQ-MIG-002, RQ-MIG-003
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the title findings of MIGRATION-AUDIT.md section 2.1
  - When the titles are renamed
  - Then each renamed title meets MANDATORY TITLE FORMAT and project-rules.md records the "tag" decision
- **Dependencies**: TASK-MIG-017
- **Assignee**: AI
- **Verification**: 16 titles renamed (FTR-MED-001, ADR-ABT-001, ADR-DET-001, ADR-DOS-001, DEC-EXP-001, DEC-MED-001, DEC-NFR-009/010/024, PLAN-TAG-002, RQ-SEC-001..004, RQ-DAT-001/002), 5 files renamed to match (git mv), MIGRATION-MAP.md ADR titles updated; project-rules.md records "tag", MIG type words and technology-constraint rules. Each new title checked: 2-8 words, noun phrase, no and/or, no modal. `agnos-index` exit 0. Tests: N/A, documentation only (0 run, 0 skipped).
- **Assumptions**: MIG type-word and SQLite/PDF/ZIP findings accepted as rules (audit notes "likely acceptable") rather than renamed; RQ-DAT-001 renamed anyway as an NFR title; PLAN-DET-002 and PLAN-DOS-001 titles kept (not flagged); TASK-MIG-016 renamed nothing

### TASK-MIG-019: Record contradiction resolutions
- **Tier**: M
- **Status**: Done
- **Description**: Mark each contradiction of MIGRATION-REQUIREMENTS-REVIEW.md with its resolution and the task that applied it.
- **Requirement refs**: RQ-MIG-008
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the contradictions of MIGRATION-REQUIREMENTS-REVIEW.md
  - When the review is updated
  - Then each contradiction cites its resolution and its TASK ID
- **Dependencies**: TASK-MIG-012, TASK-MIG-013
- **Assignee**: AI
- **Verification**: Re-tiered S -> M (table > 5 lines). MIGRATION-REQUIREMENTS-REVIEW.md "Resolutions" section: 20 contradiction rows, each with its resolution and TASK ID; open points listed. Tests: N/A, documentation only (0 run, 0 skipped).
- **Assumptions**: Resolutions appended as one section rather than editing each legacy row, to keep the TASK-MIG-003 record intact
