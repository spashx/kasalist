# PLAN-UXE-008: Main build release publication

## Overview
GitHub release made from the binaries of the main build, with a permanent Android signature (stakeholder request of
2026-12-23, session UXE). Replaces the release job of TASK-WEB-002.

## References
- **Requirements**: RQ-WEB-002, RQ-WEB-003, RQ-SGN-001, RQ-SGN-002, RQ-SGN-003, RQ-NFR-009
- **ADRs**: ADR-WEB-002, ADR-WEB-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-UXE-017: Add release publication workflow
- **Tier**: L
- **Status**: Done
- **Description**: Add `release.yaml` and its scripts (selection of the main build, signature, checks, draft then publication, rehearsal on pull requests), remove the tag-triggered release job, and write the owner's procedure `RELEASING.md`.
- **Requirement refs**: RQ-WEB-003, RQ-SGN-001, RQ-SGN-002, RQ-SGN-003, RQ-NFR-009
- **ADR refs**: ADR-WEB-002
- **Acceptance Criteria**:
  - Given a main build and the permanent key
  - When the release scripts run
  - Then the APK carries the expected certificate and identity, and the release folder holds the APK, the Windows zip and SHA256SUMS.txt
  - And given a missing setting, another certificate or an existing version, when they run, then they fail and publish nothing
  - And given the workflows, when they are read, then only the publish job, run by hand on main, has the secrets and the write permission
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: release_workflow_test.dart: 9 failed before, 9 passed after, 0 skipped; 5 mutations of the workflows and scripts each detected. One pattern of the test was corrected after the first run: it rejected `-storepass:env`, the safe form of keytool. Scripts run on the development machine with build-tools 36 and a synthetic APK of the same identity: 51 checks, 0 failed (5 missing settings, other certificate, wrong password, bad base64, wrong version, code, id and label, v2 and v3 valid, entries and CRC unchanged, no key file left, publication and its failures against a stub of `gh`, build selection against the real repository). Key command of RELEASING.md run and its key accepted. actionlint 1.7.7 on release.yaml and shellcheck 0.10.0 on the scripts: 0 finding. flutter analyze: no issue; flutter test: 856 passed, 0 skipped. Not verified: the workflow on GitHub runners, the real APK of the main build (download blocked on the development machine), the real publication and the update on a device (RQ-SGN-001).
- **Assumptions**: The current version 3.1.0+5 can be the first release. iOS left out (cancelled by the stakeholder on 2026-12-23).

### TASK-UXE-018: Link release guide from READMEs
- **Tier**: S
- **Status**: Done
- **Description**: Link RELEASING.md from the continuous integration section of README.md and README.fr.md.
- **Requirement refs**: RQ-WEB-007, RQ-WEB-003
- **ADR refs**: ADR-WEB-002
- **Acceptance Criteria**:
  - Given either README
  - When its continuous integration section is read
  - Then it links to RELEASING.md
- **Dependencies**: TASK-UXE-017
- **Assignee**: AI
- **Verification**: N/A (Tier S)
- **Assumptions**: None
