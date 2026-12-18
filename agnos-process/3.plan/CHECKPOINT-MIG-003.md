# Checkpoint — session MIG (end of PLAN-MIG-003 to PLAN-MIG-011, PLAN-NFR-003 and PLAN-NFR-004)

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
- PLAN-MIG-009 Stakeholder judgment fixes: TASK-MIG-044..046 Done (legacy IDs out of test names; RQ-SEC-005 WHERE
  -> WHILE; 8 code-derived RQs now cited in code and tests, 2 tests added).
- PLAN-NFR-003 retargeted to release 3.0.1+4: TASK-NFR-003..008 Done (README, REQUIREMENT-STATUS.md, version,
  release APK debug-signed with the 3.0.0 certificate, 3 full-app smoke tests, delivery in `livraison/`).
- PLAN-MIG-010 Process rule improvement: TASK-MIG-047..049 Done; project-rules.md gains "Verification of claims",
  "File editing" (line endings) and "Failure diagnosis" (40 of 100 lines).
- PLAN-MIG-011 Missing requirement tests: TASK-MIG-050..052 Done; RQ-MED-004 aligned with the coded per-media
  deletion (DEC-MED-006 already superseded by DEC-SCR-010) and tested; RQ-TAG-003 impact counts tested.
- PLAN-NFR-004 Continuous build pipeline: TASK-NFR-009..011 Done; `.github/workflows/flutter-build.yaml` analyses,
  tests and builds the Android APK and the Windows application on GitHub (run 50250277191 green, artifacts
  `flutins-android-apk`, `flutins-windows-x64`); Windows plugins build with Visual Studio 18 after a CMake define.
- Final figures: `flutter analyze` 0 issue; `flutter test` 586 passed, 0 skipped, 0 failed; tree-sitter audit
  0 declaration without RQ, 0 legacy ID in Dart files; 103 of 103 product RQs cited by code and tests.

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
- Release APK 3.0.1 not installed on a device (no device in the container).
- Watch: the Windows build silences MSVC STL1011 for `local_auth_windows`; update the plugin when a version without
  `<experimental/coroutine>` is available.
- Kept by stakeholder decision (2026-12-18), not open: coarse inherited RQ references, debug-signed release APK,
  off-scale spacing steps 6 and 10, 38 compound RQ statements.
- RQ-MED-003 initial directory of the document picker not verifiable in the container (no initialDirectory passed).

## Blockers
None.

## Key decisions
Backup excludes the device-specific app lock setting; undecodable photos are rejected; form photo tiles are not
cards; a declaration without RQ inherits its class or header RQs; `test()` calls need no own comment.
