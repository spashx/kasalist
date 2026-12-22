# PLAN-NFR-003: Version 2 release

## Overview
Planned release of the product: README, requirement status, application version, Android APK, integration smoke tests and delivery bundle (DEC-NFR-025). Legacy scope covers all requirements.
Legacy: work package WP-F of the v2 plan (MIGRATION-MAP.md: PLAN-NFR-003).
Retargeted in session MIG (2026-12-17): version 3.0.0+3 was already released (APK and git bundle outside the
repository, in `livraison/`), so this plan delivers the corrective release 3.0.1+4 that carries the migration
work of PLAN-MIG-003 to PLAN-MIG-009 (rejected undecodable photos, localised message, design-system tokens,
traceability). Requirement status is kept in `agnos-process/REQUIREMENT-STATUS.md` (DEC-NFR-025 replaced by the
AGNOS rules, ADR-NFR-004). Integration smoke tests run as full-application widget tests with `flutter test`
(no device in the container).

## References
- **Requirements**: RQ-ABT-001, RQ-BCK-001, RQ-BCK-002, RQ-BCK-003, RQ-BCK-004, RQ-DAT-001, RQ-DAT-002, RQ-DET-001, RQ-DET-002, RQ-DET-003, RQ-DET-004, RQ-DET-005, RQ-DOS-001, RQ-DOS-002, RQ-DOS-003, RQ-DOS-004, RQ-EXP-001, RQ-EXP-002, RQ-EXP-003, RQ-EXP-004, RQ-EXP-005, RQ-EXP-006, RQ-EXP-007, RQ-EXP-008, RQ-LNG-001, RQ-LNG-002, RQ-MED-001, RQ-MED-002, RQ-MED-003, RQ-MED-004, RQ-MED-005, RQ-MED-006, RQ-MED-007, RQ-MED-008, RQ-MED-009, RQ-MED-010, RQ-NFR-001, RQ-NFR-002, RQ-NFR-003, RQ-NFR-004, RQ-NFR-005, RQ-NFR-006, RQ-OBJ-001, RQ-OBJ-002, RQ-OBJ-003, RQ-OBJ-004, RQ-OBJ-005, RQ-OBJ-006, RQ-OBJ-007, RQ-OBJ-008, RQ-OBJ-009, RQ-OBJ-010, RQ-OBJ-011, RQ-OBJ-012, RQ-OBJ-013, RQ-OBJ-014, RQ-OBJ-015, RQ-OBJ-016, RQ-OBJ-017, RQ-OBJ-018, RQ-OBJ-019, RQ-OBJ-020, RQ-SCR-001, RQ-SCR-002, RQ-SCR-003, RQ-SCR-004, RQ-SCR-005, RQ-SCR-006, RQ-SCR-007, RQ-SCR-008, RQ-SCR-009, RQ-SCR-010, RQ-SCR-011, RQ-SCR-012, RQ-SEC-001, RQ-SEC-002, RQ-SEC-003, RQ-SEC-004, RQ-SEC-005, RQ-SEL-001, RQ-SEL-002, RQ-SEL-003, RQ-SEL-004, RQ-SEL-005, RQ-SET-001, RQ-SET-002, RQ-SET-003, RQ-TAG-001, RQ-TAG-002, RQ-TAG-003, RQ-TAG-004, RQ-TAG-005, RQ-TAG-006
- **ADRs**: ADR-NFR-004

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-NFR-003: Update release README
- **Tier**: M
- **Status**: Done
- **Description**: Update the README for the release.
- **Requirement refs**: RQ-NFR-001
- **ADR refs**: ADR-NFR-004
- **Acceptance Criteria**:
  - Given the delivered features
  - When the README is updated
  - Then it describes the released version
- **Dependencies**: TASK-DOS-006
- **Assignee**: AI
- **Verification**: README.md: header table (581 tests, 26 ADRs / 123 decisions, AGNOS process line), new section 0 "Version 3.0.1" (AGNOS artifacts, traceability, design system, behaviour fixes, release), Android SDK note in Build; traceability matrix ADR column in AGNOS IDs (35 rows); history narrative keeps legacy names qualified as "legacy" next to the AGNOS ID (6 occurrences); archived document paths point to `agnos-process/_legacy/`; section 4 (verbatim prompt) unchanged. Figures cross-checked against `process.idx.md` (26 ADR, 123 DEC, 112 RQ, 17 FTR) and the last `flutter test` (581 passed).
- **Assumptions**: History sections kept (versions 3.0, 2.0, process story, reflections) as the record of how the product was built; only identifiers and paths updated there. Tier inherited from the legacy work package (M); task split from the legacy scope 'README, status, version 2.0.0, APK, integration smoke tests, delivery bundle'; requirement refs limited to the platform requirement

### TASK-NFR-004: Update requirement status table
- **Tier**: M
- **Status**: Done
- **Description**: Update the requirement implementation status for the release (DEC-NFR-025).
- **Requirement refs**: RQ-ABT-001, RQ-BCK-001, RQ-BCK-002, RQ-BCK-003, RQ-BCK-004, RQ-DAT-001, RQ-DAT-002, RQ-DET-001, RQ-DET-002, RQ-DET-003, RQ-DET-004, RQ-DET-005, RQ-DOS-001, RQ-DOS-002, RQ-DOS-003, RQ-DOS-004, RQ-EXP-001, RQ-EXP-002, RQ-EXP-003, RQ-EXP-004, RQ-EXP-005, RQ-EXP-006, RQ-EXP-007, RQ-EXP-008, RQ-LNG-001, RQ-LNG-002, RQ-MED-001, RQ-MED-002, RQ-MED-003, RQ-MED-004, RQ-MED-005, RQ-MED-006, RQ-MED-007, RQ-MED-008, RQ-MED-009, RQ-MED-010, RQ-NFR-001, RQ-NFR-002, RQ-NFR-003, RQ-NFR-004, RQ-NFR-005, RQ-NFR-006, RQ-OBJ-001, RQ-OBJ-002, RQ-OBJ-003, RQ-OBJ-004, RQ-OBJ-005, RQ-OBJ-006, RQ-OBJ-007, RQ-OBJ-008, RQ-OBJ-009, RQ-OBJ-010, RQ-OBJ-011, RQ-OBJ-012, RQ-OBJ-013, RQ-OBJ-014, RQ-OBJ-015, RQ-OBJ-016, RQ-OBJ-017, RQ-OBJ-018, RQ-OBJ-019, RQ-OBJ-020, RQ-SCR-001, RQ-SCR-002, RQ-SCR-003, RQ-SCR-004, RQ-SCR-005, RQ-SCR-006, RQ-SCR-007, RQ-SCR-008, RQ-SCR-009, RQ-SCR-010, RQ-SCR-011, RQ-SCR-012, RQ-SEC-001, RQ-SEC-002, RQ-SEC-003, RQ-SEC-004, RQ-SEC-005, RQ-SEL-001, RQ-SEL-002, RQ-SEL-003, RQ-SEL-004, RQ-SEL-005, RQ-SET-001, RQ-SET-002, RQ-SET-003, RQ-TAG-001, RQ-TAG-002, RQ-TAG-003, RQ-TAG-004, RQ-TAG-005, RQ-TAG-006
- **ADR refs**: ADR-NFR-004
- **Acceptance Criteria**:
  - Given every requirement of the baseline
  - When the status is updated
  - Then each requirement shows its delivered status
- **Dependencies**: TASK-DOS-006
- **Assignee**: AI
- **Verification**: `agnos-process/REQUIREMENT-STATUS.md` generated from the index and the RQ citations of `lib/` and `test/` (112 RQs): 101 implemented and tested, 1 implemented as the design-system check test (RQ-DSN-002), 2 implemented with no citing test (RQ-MED-004, RQ-TAG-003), 8 process requirements (MIG). The first run found 8 RQs cited nowhere (fixed by TASK-MIG-046) and 3 RQs covered by tests that did not cite them (RQ-SEL-005, RQ-OBJ-011, RQ-NFR-002: citations added, `home_screen_test.dart` and theme tests 54 passed).
- **Assumptions**: Status file replaces the legacy Appendix B (DEC-NFR-025 superseded by AGNOS rules); a citation proves traceability, not full coverage (inherited references). Tier inherited from the legacy work package (M); task split from the legacy scope 'README, status, version 2.0.0, APK, integration smoke tests, delivery bundle'

### TASK-NFR-005: Set release application version
- **Tier**: M
- **Status**: Done
- **Description**: Set the application version of the release (DEC-NFR-025).
- **Requirement refs**: RQ-NFR-001, RQ-ABT-001
- **ADR refs**: ADR-NFR-004
- **Acceptance Criteria**:
  - Given the release build
  - When the About dialog is opened
  - Then it shows the release version
- **Dependencies**: TASK-DOS-006
- **Assignee**: AI
- **Verification**: `pubspec.yaml` version 3.0.0+3 -> 3.0.1+4. The About entry shows `packageInfo.version+buildNumber` (home_overflow_menu.dart L44-45); the built APK reports versionName='3.0.1', versionCode='4' (`aapt2 dump badging`).
- **Assumptions**: 3.0.1+4 chosen by the agent as a corrective release after the delivered 3.0.0+3 (fixes and refactoring, no new feature); legacy 2.0.0 value of DEC-NFR-025 obsolete. Tier inherited from the legacy work package (M); task split from the legacy scope 'README, status, version 2.0.0, APK, integration smoke tests, delivery bundle'; legacy value 2.0.0 conflicts with version 3.0.0+3 already set by the design v3 commit; value to confirm

### TASK-NFR-006: Build release Android APK
- **Tier**: M
- **Status**: Done
- **Description**: Build the Android APK of the release.
- **Requirement refs**: RQ-NFR-001
- **ADR refs**: ADR-NFR-004
- **Acceptance Criteria**:
  - Given the release source
  - When the APK is built
  - Then it installs and starts on Android
- **Dependencies**: TASK-NFR-005
- **Assignee**: AI
- **Verification**: Android SDK (platform 36, build-tools 36.0.0, NDK/CMake fetched by Gradle) installed outside the project; `flutter build apk --release`: built `app-release.apk` (79.8 MB, SHA-256 71423dd6...01da72) in 278 s, 3 javac warnings (obsolete source/target 8 in a plugin). `aapt2`: com.spashx.flutins, versionName 3.0.1, versionCode 4, minSdk 26, targetSdk 36. `apksigner`: signed with the Android debug certificate (existing release config), same certificate SHA-256 bae146de...b7d048 as the delivered 3.0.0 APK, so it updates it in place. Not verified: install and start on an Android device (no device or emulator in the container). `android/.kotlin/` (Gradle cache) added to `android/.gitignore`.
- **Assumptions**: Debug signing kept as configured (no release keystore in the repository). Tier inherited from the legacy work package (M); task split from the legacy scope 'README, status, version 2.0.0, APK, integration smoke tests, delivery bundle'

### TASK-NFR-007: Write integration smoke tests
- **Tier**: M
- **Status**: Done
- **Description**: Write integration smoke tests over the main user flows.
- **Requirement refs**: RQ-ABT-001, RQ-BCK-001, RQ-BCK-002, RQ-BCK-003, RQ-BCK-004, RQ-DAT-001, RQ-DAT-002, RQ-DET-001, RQ-DET-002, RQ-DET-003, RQ-DET-004, RQ-DET-005, RQ-DOS-001, RQ-DOS-002, RQ-DOS-003, RQ-DOS-004, RQ-EXP-001, RQ-EXP-002, RQ-EXP-003, RQ-EXP-004, RQ-EXP-005, RQ-EXP-006, RQ-EXP-007, RQ-EXP-008, RQ-LNG-001, RQ-LNG-002, RQ-MED-001, RQ-MED-002, RQ-MED-003, RQ-MED-004, RQ-MED-005, RQ-MED-006, RQ-MED-007, RQ-MED-008, RQ-MED-009, RQ-MED-010, RQ-NFR-001, RQ-NFR-002, RQ-NFR-003, RQ-NFR-004, RQ-NFR-005, RQ-NFR-006, RQ-OBJ-001, RQ-OBJ-002, RQ-OBJ-003, RQ-OBJ-004, RQ-OBJ-005, RQ-OBJ-006, RQ-OBJ-007, RQ-OBJ-008, RQ-OBJ-009, RQ-OBJ-010, RQ-OBJ-011, RQ-OBJ-012, RQ-OBJ-013, RQ-OBJ-014, RQ-OBJ-015, RQ-OBJ-016, RQ-OBJ-017, RQ-OBJ-018, RQ-OBJ-019, RQ-OBJ-020, RQ-SCR-001, RQ-SCR-002, RQ-SCR-003, RQ-SCR-004, RQ-SCR-005, RQ-SCR-006, RQ-SCR-007, RQ-SCR-008, RQ-SCR-009, RQ-SCR-010, RQ-SCR-011, RQ-SCR-012, RQ-SEC-001, RQ-SEC-002, RQ-SEC-003, RQ-SEC-004, RQ-SEC-005, RQ-SEL-001, RQ-SEL-002, RQ-SEL-003, RQ-SEL-004, RQ-SEL-005, RQ-SET-001, RQ-SET-002, RQ-SET-003, RQ-TAG-001, RQ-TAG-002, RQ-TAG-003, RQ-TAG-004, RQ-TAG-005, RQ-TAG-006
- **ADR refs**: ADR-NFR-004
- **Acceptance Criteria**:
  - Given the release build
  - When the smoke tests run
  - Then the main flows pass
- **Dependencies**: TASK-DOS-006
- **Assignee**: AI
- **Verification**: `test/smoke/app_smoke_test.dart`: full `FlutinsApp` on an in-memory database, 3 flows: first launch shows the empty inventory; a stored item is listed and opens its detail screen on a narrow window; Settings opens from the home menu. 3 passed after two test-side fixes found while writing (grid built off-screen at 800x600 -> narrow tall surface 600x2000; global `appRouter` kept the previous route -> reset to home in teardown). `flutter analyze`: No issues found. `flutter test`: 581 passed, 0 skipped, 0 failed. Tree-sitter audit: 0 declaration without RQ.
- **Assumptions**: Main flows chosen by the agent (launch, browse and open, settings); widget-level full-app tests instead of `integration_test` (no device or emulator in the container); item creation through the form is covered by the existing item form tests, not repeated here. Tier inherited from the legacy work package (M); task split from the legacy scope 'README, status, version 2.0.0, APK, integration smoke tests, delivery bundle'; flows covered not recorded in legacy documents

### TASK-NFR-008: Assemble delivery bundle
- **Tier**: M
- **Status**: Done
- **Description**: Assemble the delivery bundle of the release.
- **Requirement refs**: RQ-NFR-001
- **ADR refs**: ADR-NFR-004
- **Acceptance Criteria**:
  - Given the APK, README and status
  - When the bundle is assembled
  - Then it holds every release deliverable
- **Dependencies**: TASK-NFR-003, TASK-NFR-004, TASK-NFR-006, TASK-NFR-007
- **Assignee**: AI
- **Verification**: Delivery folder `livraison/` (outside the repository, next to the 3.0.0 delivery): `flutins-v3.0.1-release.apk` (79.8 MB), `flutins-v3.0.1.bundle` (git bundle of all refs, `git bundle verify` OK, feature/MIG at the release commit), `flutins-v3.0.1-README.md`, `flutins-v3.0.1-REQUIREMENT-STATUS.md`, `SHA256SUMS-v3.0.1.txt` (`sha256sum -c`: 4 OK). The bundle and its checksum are refreshed after the last commit of the session.
- **Assumptions**: Bundle content modelled on the 3.0.0 delivery (APK + git bundle) plus README and status; no new screenshots (no device in the container, the 3.0.0 captures stay). Tier inherited from the legacy work package (M); task split from the legacy scope 'README, status, version 2.0.0, APK, integration smoke tests, delivery bundle'; bundle content not recorded in legacy documents
