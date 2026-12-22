# PLAN-MIG-007: Residual migration fixes

## Overview
Open points of CHECKPOINT-MIG-003 that need no stakeholder decision: legacy identifiers left outside the Dart
sources (README, build and localisation files), and the rejected-photo message that shows a raw exception name
(TASK-MIG-021). Points that need a stakeholder decision (unspecified RQ details, off-scale spacing steps, legacy
IDs in test descriptions) are not in this plan.

## References
- **Requirements**: RQ-MIG-001, RQ-MIG-005, RQ-MED-007, RQ-MED-006, RQ-LNG-001
- **ADRs**: ADR-MED-002 (DEC-MED-007), ADR-LNG-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-MIG-037: Replace legacy references outside sources
- **Tier**: M
- **Status**: Done
- **Description**: Replace the legacy IDs (ADR-NNN, D-NN, WP-*) of `pubspec.yaml`, `analysis_options.yaml`, `l10n.yaml`, `android/app/build.gradle.kts` and `lib/l10n/app_en.arb` by their AGNOS IDs from MIGRATION-MAP.md, and regenerate the localisation code.
- **Requirement refs**: RQ-MIG-001, RQ-MIG-005
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given those files
  - When the legacy references are replaced
  - Then no legacy ID remains in them
  - And `flutter pub get`, `flutter analyze` and `flutter test` give the same results as before
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: 39 legacy IDs replaced in 5 files, 0 unmapped; grep of legacy patterns in them: 0. `flutter gen-l10n` regenerated `app_localizations.dart` (7 doc comments). `flutter pub get`: Got dependencies, `pubspec.lock` unchanged. `flutter analyze`: No issues found. `flutter test`: 570 passed before and after, 0 skipped, 0 failed. Line-ending check on every file changed since session start: CRLF lost by text-mode rewrites in `build.gradle.kts` (this task) and `app_constants.dart` (TASK-MIG-031) restored; diff of `app_constants.dart` vs session start back to 13+/9-.
- **Assumptions**: README excluded: its history narrative quotes legacy names on purpose and its rewrite belongs to TASK-NFR-003 (Update release README).

### TASK-MIG-038: Localise rejected photo message
- **Tier**: M
- **Status**: Done
- **Description**: Show a localised "not a readable image" message, in English and French, when a photo import is rejected with `UnsupportedPhotoException`, instead of the exception name.
- **Requirement refs**: RQ-MED-007, RQ-MED-006, RQ-LNG-001
- **ADR refs**: ADR-MED-002 (DEC-MED-007), ADR-LNG-001
- **Acceptance Criteria**:
  - Given an import rejected with `UnsupportedPhotoException`
  - When the item form reports it in English
  - Then the message says the file is not a readable image and does not contain the exception name
  - Given the French locale
  - When the same import is rejected
  - Then the French message is shown
  - Given any other import failure
  - When it is reported
  - Then the former generic failure message is kept
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: Test-first: `import_guard_test.dart` red (2 failed: English and French unsupported-photo messages; generic case already green). After the `itemFormPhotoUnsupported` key (en, fr), `flutter gen-l10n` and the `on UnsupportedPhotoException` branch: 3/3 green, exception name absent. `flutter analyze`: No issues found. `flutter test`: 572 passed (570 + 2), 0 skipped, 0 failed. Tree-sitter audit: 1146 declarations, 0 without RQ, 0 legacy.
- **Assumptions**: Wording chosen by the agent: "This file is not a readable image." / "Ce fichier n'est pas une image lisible."; in a multi-photo add, the remaining photos are still not imported after a rejection (unchanged).
