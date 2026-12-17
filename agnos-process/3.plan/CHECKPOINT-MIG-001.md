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
