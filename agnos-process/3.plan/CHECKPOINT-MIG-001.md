# Checkpoint — session MIG (end of PLAN-MIG-001)

Date: 2026-12-17. Branch: feature/MIG (pushed).

## Completed
TASK-MIG-001..010 (PLAN-MIG-001, all Done): FTR-MIG-001 + RQ-MIG-001..007; MIGRATION-MAP.md; 15 domain FTR files
(93 legacy RQ kept, IDs unchanged); MIGRATION-REQUIREMENTS-REVIEW.md; 25 ADR / 119 DEC; 31 rebuilt PLAN / 109 TASK;
legacy documents archived in agnos-process/_legacy/. Index: 411 entries, 0 duplicate.

## Open
- Audit findings (agnos-process/MIGRATION-AUDIT.md): mechanical fixes (EARS types RQ-NFR-005/RQ-OBJ-009, RQ-MIG-002..005
  wording, 7 DEC statements, PLAN-MIG-001 references, WP-1 refs, legacy ranges) and title decisions (TAG noun, DEC-EXP-001,
  DEC-MED-001, DEC-NFR-010, ADR-DET-001, ADR-DOS-001, RQ-SEC-001..004, RQ-DAT-001/002, FTR-MED-001, RQ-SEC-005 WHERE).
- RQ-MIG-005 / RQ-MIG-007: source-code traceability (D-NN and ADR-0NN -> DEC via MIGRATION-MAP; RQ in every file header,
  class and function doc comment, private functions included — user decision) — next plan PLAN-MIG-002.
- Design system (user request, MANDATORY DESIGN SYSTEM): dedicated RQ + ADR + token source from lib/core/theme/app_theme.dart
  and the scattered layout constants, via agnos-design-system.

## Blockers
None. Stakeholder decisions pending: contradictions listed in MIGRATION-REQUIREMENTS-REVIEW.md.

## Key decisions
RQ IDs unchanged; ADR/DEC trigram = dominant RQ domain; one FTR per trigram; legacy archived not deleted; English artifacts.

## Stakeholder decisions (2026-12-17) — reference order for the next plans
1. Precedence: **v3 requirements > v2 requirements > current code > v1 requirements.**
   - v2/v3 requirement vs code: the CODE is aligned (code defect, tested fix). Known cases: RQ-BCK-001 (back up all
     settings incl. app lock), RQ-MED-007 (always store JPEG).
   - code vs v1 requirement: the REQUIREMENT is amended to the code. Known cases: RQ-SCR-004 (searched fields as coded),
     RQ-ABT-001 (no package identifier), RQ-DAT-001 (media files outside SQLite, per v2 RQ-SEC-002).
   - v1 vs v2/v3: v2/v3 wording wins (RQ-SCR-001 list+grid, RQ-SEL-003 vs SEL-004, RQ-SEC-001, RQ-EXP-002 vs EXP-006,
     RQ-OBJ-009 detail view; v3 RQ-DOS-003, RQ-SCR-012, RQ-DOS-004, RQ-NFR-006 override v2).
2. Exception: RQ-NFR-004 is widened to any physical keyboard (code kept).
3. Behaviors coded without requirement and unspecified parameters: new RQs written from the code.
4. Audit title decisions: "tag" accepted as domain noun (record in project-rules.md); other flagged titles renamed as recommended.
5. Work continues in a NEW session (10-task limit reached).

## Proposed next plans (present for approval at next session start)
- PLAN-MIG-002 Specification alignment: RQ-MIG-008; align item-centric RQs; align storage/cross-cutting RQs; new RQs for
  coded behaviors; RQs for code-fixed parameters; align ADR/DEC; mechanical audit fixes + titles; record resolutions.
- PLAN-MIG-003 Code conformity (tests=true): fix RQ-BCK-001, RQ-MED-007 and any other v2/v3 defect found.
- PLAN-MIG-004 Source traceability (RQ-MIG-005/007): D-NN/ADR-0NN -> DEC; RQ in every file, class and function.
- Design system (user request): dedicated RQ + ADR + token source via agnos-design-system.
