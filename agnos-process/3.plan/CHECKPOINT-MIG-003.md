# Checkpoint — session MIG (end of PLAN-MIG-003 to PLAN-MIG-008)

Date: 2026-12-17. Branch: feature/MIG (pushed). Tools: tree-sitter (`tree-sitter`, `tree-sitter-language-pack`,
grammar `dart`) and Flutter 3.41.9, both in a scratch folder outside the project.

## Completed
- PLAN-MIG-003 Code conformity with requirements: TASK-MIG-020..023 Done. RQ-BCK-001 amended (app lock setting
  excluded from backup); undecodable user photo imports rejected (`UnsupportedPhotoException`, RQ-MED-007,
  DEC-MED-007 amended); `AppConstants.cardBorderRadius` renamed `photoTileRadius` (tiles are not cards,
  RQ-NFR-006); resolutions recorded in MIGRATION-REQUIREMENTS-REVIEW.md.
- PLAN-MIG-004 Source code traceability: TASK-MIG-024..027 Done (RQ-MIG-005, RQ-MIG-007).
- PLAN-MIG-005 Design system foundation: TASK-MIG-028..029 Done. FTR-DSN-001 (RQ-DSN-001..003) and
  ADR-DSN-001 (DEC-DSN-001..004); DEC-NFR-012..014 superseded by DEC-DOS-004, DEC-NFR-015 kept.
  Task budget lifted by the stakeholder after TASK-MIG-029.
- PLAN-MIG-006 Design system code migration: TASK-MIG-030..036 Done. Tiers coded in
  `lib/core/theme/design_tokens.dart`; every visual constant of `lib/core/`, `lib/main.dart`, `lib/presentation/`
  aliases a token (values unchanged, checked by script); check test `design_system_check_test.dart` green;
  FTR-DSN-001 aligned; 62 UI RQs and 18 UI ADRs cite RQ-DSN-001 / ADR-DSN-001.
- PLAN-MIG-007 Residual migration fixes: TASK-MIG-037..038 Done. Legacy IDs removed from pubspec.yaml,
  analysis_options.yaml, l10n.yaml, build.gradle.kts, app_en.arb; localised rejected-photo message (en, fr).
- PLAN-MIG-008 Unspecified detail specification: TASK-MIG-039..043 Done (RQ-DOS-004, RQ-LNG-002, RQ-SET-002,
  RQ-MED-003 specified from the code; RQ-LNG-002 direct test added).
- Final figures: `flutter analyze` 0 issue; `flutter test` 575 passed, 0 skipped, 0 failed; tree-sitter audit
  0 declaration without RQ, 0 legacy ID in Dart comments.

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
- Off-scale spacing steps `spaceCompact` (6) and `spaceSnug` (10) kept to preserve rendering: stakeholder may
  round them.
- `README.md` still quotes legacy IDs (history narrative): to rewrite with TASK-NFR-003.
- RQ-MED-003 initial directory of the document picker not verifiable in the container (no initialDirectory passed).
- Audit "needs judgment" kept: RQ-SEC-005 WHERE keyword, 38 compound RQ statements.
- PLAN-NFR-003 tasks TASK-NFR-003..008 Not Started.

## Blockers
None.

## Key decisions
Backup excludes the device-specific app lock setting; undecodable photos are rejected; form photo tiles are not
cards; a declaration without RQ inherits its class or header RQs; `test()` calls need no own comment.
