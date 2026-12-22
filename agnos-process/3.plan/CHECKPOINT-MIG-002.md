# Checkpoint — session MIG (end of PLAN-MIG-002)

Date: 2026-12-17. Branch: feature/MIG (pushed).

## Completed
PLAN-MIG-002 Specification alignment: TASK-MIG-011..019 Done (RQ-MIG-008 precedence; item-centric and
cross-cutting RQs aligned; 8 RQs written from code; coded parameters stated; ADR/DEC aligned; audit mechanical
fixes; 16 titles renamed; project-rules.md created; resolutions recorded in MIGRATION-REQUIREMENTS-REVIEW.md).
Index: 430 entries, 0 duplicate.

## Open
- PLAN-MIG-003 Code conformity (tests=true): RQ-BCK-001 (back up appLockEnabled), RQ-MED-007 (always JPEG),
  confirm RQ-NFR-006 radius of form photo tiles (`AppConstants.cardBorderRadius = 8`).
- PLAN-MIG-004 Source traceability (RQ-MIG-005, RQ-MIG-007): use tree-sitter (project-rules.md, Code reading).
- Design system (MANDATORY DESIGN SYSTEM): RQ + ADR + tokens via agnos-design-system; settles the
  ADR-NFR-003 vs ADR-DOS-001 theme conflict.
- Unspecified points: RQ-DOS-004 tie-break, RQ-LNG-002 formats, RQ-SET-002 field lengths, RQ-MED-003 file types.
- Audit "needs judgment" kept: RQ-SEC-005 WHERE keyword, 38 compound RQ statements.

## Blockers
None.

## Key decisions
Precedence v3 > v2 > code > v1 (RQ-MIG-008); "tag", MIG type words and constraint technologies accepted in
titles (project-rules.md); tree-sitter mandatory for structural code reading.
