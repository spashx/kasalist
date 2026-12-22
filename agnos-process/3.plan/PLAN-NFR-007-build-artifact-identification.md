# PLAN-NFR-007: Build artifact identification

## Overview
Alignment of the GitHub builds with the code, requested by the stakeholder in session YOL after an installed APK could
not be told apart from older builds: version bump, artifacts named with version and commit, APK verification in the
continuous integration and commit shown in the About dialog.

## References
- **Requirements**: RQ-NFR-009, RQ-ABT-001
- **ADRs**: ADR-NFR-002, ADR-WEB-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-NFR-017: Identify build artifacts by version and commit
- **Tier**: M
- **Status**: Done
- **Description**: Bump the version to 3.1.0+5, pass the commit to the build, name the CI artifacts with version and commit, verify the APK label and version in the CI, and show the commit in the About dialog.
- **Requirement refs**: RQ-NFR-009, RQ-ABT-001
- **ADR refs**: ADR-NFR-002, ADR-WEB-001
- **Acceptance Criteria**:
  - Given a push to main
  - When the workflow completes
  - Then the artifacts are named kasalist-<platform>-3.1.0+5-<commit>, the APK check passes and the About dialog of that APK shows "3.1.0+5 (<commit>)"
- **Dependencies**: TASK-NFR-016
- **Assignee**: AI
- **Verification**: 3 BuildInfo tests failing before the code (missing file), then passing; `flutter analyze` No issues found; `flutter test` 825 passed, 0 skipped, 0 failed; local `flutter build apk --release --dart-define=APP_COMMIT=<sha>` then the CI verification script: application-label 'KasaList', versionName 3.1.0, versionCode 5, negative label check fails as expected; workflow YAML parsed with Python yaml. GitHub run: pending at commit time.
- **Assumptions**: Version bumped to 3.1.0+5 (minor: new features since 3.0.1); signing key left unchanged (stakeholder: key irrelevant); release job matches artifacts by name prefix.
