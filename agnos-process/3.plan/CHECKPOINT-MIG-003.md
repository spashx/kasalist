# Checkpoint — session MIG (end of PLAN-MIG-003 and PLAN-MIG-004)

Date: 2026-12-17. Branch: feature/MIG (pushed). Tools: tree-sitter (`tree-sitter`, `tree-sitter-language-pack`,
grammar `dart`) and Flutter 3.41.9, both in a scratch folder outside the project.

## Completed
- PLAN-MIG-003 Code conformity with requirements: TASK-MIG-020..023 Done. RQ-BCK-001 amended (app lock setting
  excluded from backup); undecodable user photo imports rejected (`UnsupportedPhotoException`, RQ-MED-007,
  DEC-MED-007 amended); `AppConstants.cardBorderRadius` renamed `photoTileRadius` (tiles are not cards,
  RQ-NFR-006); resolutions recorded in MIGRATION-REQUIREMENTS-REVIEW.md.
- PLAN-MIG-004 Source code traceability: TASK-MIG-024..027 Done (RQ-MIG-005, RQ-MIG-007).

## Traceability audit (tree-sitter, `lib/` and `test/`, generated files excluded)

| Measure | Before | After |
|---|---|---|
| Files | 227 | 227 |
| Files without RQ in header | 0 | 0 |
| Declarations (class, function, method) | 1135 | 1135 |
| Declarations without RQ in the comment above | 809 | 0 |
| Legacy IDs in comments (ADR-NNN, D-NN, WP-*) | 401 distinct per file, 620 occurrences | 0 |
| Files whose code differs, comments excluded | - | 0 |
| `flutter analyze` issues | 0 | 0 |
| `flutter test` passed / skipped / failed | 546 / 0 / 0 | 546 / 0 / 0 |

## Open
- 31 string literals (test descriptions) still hold legacy IDs: left unchanged (RQ-MIG-007).
- Inherited references are coarse: a member inherits all RQs of its class or file header (stakeholder choice);
  a finer per-declaration pass remains possible.
- Design system (MANDATORY DESIGN SYSTEM): RQ + ADR + tokens via agnos-design-system; settles the
  ADR-NFR-003 vs ADR-DOS-001 theme conflict.
- Unspecified points: RQ-DOS-004 tie-break, RQ-LNG-002 formats, RQ-SET-002 field lengths, RQ-MED-003 file types.
- Audit "needs judgment" kept: RQ-SEC-005 WHERE keyword, 38 compound RQ statements.
- Rejected photo message shows the raw exception name inside the localized import failure text.
- PLAN-NFR-003 tasks TASK-NFR-003..008 Not Started.

## Blockers
None.

## Key decisions
Backup excludes the device-specific app lock setting; undecodable photos are rejected; form photo tiles are not
cards; a declaration without RQ inherits its class or header RQs; `test()` calls need no own comment.
