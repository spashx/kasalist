# PLAN-NFR-004: Continuous build pipeline

## Overview
The repository holds one GitHub Actions workflow, `.github/workflows/build.yaml` (SonarQube only): it runs
`flutter test --coverage` and the SonarQube scan on pushes to `main` and on pull requests, but it neither runs
`flutter analyze` nor builds the Android and Windows applications of RQ-NFR-001. This plan adds a build workflow
that analyses, tests and builds both platforms on GitHub, and publishes the binaries as workflow artifacts. The
SonarQube workflow is left unchanged.

## References
- **Requirements**: RQ-NFR-001, RQ-NFR-005, RQ-DSN-002
- **ADRs**: ADR-NFR-002

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-NFR-009: Write GitHub build workflow
- **Tier**: M
- **Status**: Done
- **Description**: Add `.github/workflows/flutter-build.yaml`: on push, pull request, version tag and manual start, run `flutter analyze` and `flutter test` with the Flutter version used by the project, then build the release Android APK and the release Windows application and upload them as artifacts.
- **Requirement refs**: RQ-NFR-001
- **ADR refs**: ADR-NFR-002
- **Acceptance Criteria**:
  - Given a push to any branch, a pull request, a `v*` tag or a manual start
  - When the workflow runs
  - Then `flutter analyze` and `flutter test` run first and stop the workflow on failure
  - And an Android APK and a Windows release folder are built and uploaded as artifacts
  - And the workflow file passes a GitHub Actions linter
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: Existing workflow read: `build.yaml` runs `flutter test --coverage` and the SonarQube scan only (push to main, pull requests). New `.github/workflows/flutter-build.yaml`: jobs `analyze-test` (pub get, `flutter analyze`, `flutter test`), then `android` (Temurin 17, `flutter build apk --release`, artifact `flutins-android-apk`) and `windows` (windows-latest, `flutter build windows --release`, artifact `flutins-windows-x64`), Flutter pinned to 3.41.9; triggers push (all branches, `v*` tags), pull_request, workflow_dispatch. YAML parsed (3 jobs); `actionlint` 1.7.12 on both workflows: exit 0, no finding. The same commands ran in this container with Flutter 3.41.9: analyze 0 issue, test 586 passed, release APK built (TASK-NFR-006). GitHub run 50248251724: analyze-test and Android success, Windows failure (MSVC 14.52 error STL1011 in `local_auth_windows`, fixed by TASK-NFR-011). GitHub run 50250277191 (commit e5325da): all three jobs success; artifacts `flutins-android-apk` (37.2 MB zipped) and `flutins-windows-x64` (17.8 MB zipped).
- **Assumptions**: Separate workflow so the SonarQube job and its token stay untouched; Java 17 for the Android Gradle build; release APK keeps the debug signing of `android/app/build.gradle.kts` (no signing secret in the repository); artifacts only, no GitHub Release created.

### TASK-NFR-010: Document continuous build
- **Tier**: S
- **Status**: Done
- **Description**: Describe in the README build section the two workflows and where to download the built binaries.
- **Requirement refs**: RQ-NFR-001
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the README build section
  - When the CI paragraph is added
  - Then it names both workflows, their triggers and the artifacts
- **Dependencies**: TASK-NFR-009
- **Assignee**: AI
- **Verification**: N/A (Tier S)
- **Assumptions**: None

### TASK-NFR-011: Fix Windows build on VS 18
- **Tier**: S
- **Status**: Done
- **Description**: Define `_SILENCE_EXPERIMENTAL_COROUTINE_DEPRECATION_WARNINGS` in the standard settings applied to the Windows plugins, so that `local_auth_windows` builds with Visual Studio 18 (MSVC 14.52) of the `windows-latest` runner.
- **Requirement refs**: RQ-NFR-001
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the GitHub `windows-latest` runner
  - When the Flutter build workflow runs
  - Then the Windows job succeeds and uploads `flutins-windows-x64`
- **Dependencies**: TASK-NFR-009
- **Assignee**: AI
- **Verification**: N/A (Tier S)
- **Assumptions**: None
