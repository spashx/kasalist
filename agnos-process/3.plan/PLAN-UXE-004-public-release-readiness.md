# PLAN-UXE-004: Public repository readiness

## Overview
Corrections required before the repository becomes public (session UXE): licence of Google ML Kit, rights of the demo
photos, and inaccurate mentions found by the audit of 2026-12-23.

## References
- **Requirements**: RQ-NFR-008, RQ-NFR-010, RQ-NFR-001, RQ-WEB-001, RQ-WEB-007
- **ADRs**: ADR-NFR-005, ADR-NFR-006, ADR-WEB-001, ADR-DSN-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-UXE-008: Add ML Kit licence permission
- **Tier**: M
- **Status**: Done
- **Description**: Grant the GPL section 7 permission for Google ML Kit and name the library in the READMEs and on the website. The LICENSE file stays verbatim.
- **Requirement refs**: RQ-NFR-010, RQ-WEB-001, RQ-WEB-007
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given LICENSE-EXCEPTION.md, README.md, README.fr.md and docs/index.html
  - When they are read
  - Then the permission is granted and Google ML Kit is named
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: license_exception_test.dart failed on the former tree, then the whole test/core/constants folder passed (20 passed, 0 skipped). ML Kit Terms of Service read from the library POM (name and URL only); their content was not read (host blocked).
- **Assumptions**: Wording adapted from the FSF sample notice for GPLv3 section 7; no legal review.

### TASK-UXE-009: Replace demo product photos
- **Tier**: M
- **Status**: Done
- **Description**: Replace the product photos of unproven rights by 20 CC0 images of the Smithsonian Open Access collections, rewrite the demo catalogue and regenerate the captures, the website images and the sharing image.
- **Requirement refs**: RQ-WEB-001, RQ-WEB-007, RQ-NFR-002
- **ADR refs**: ADR-WEB-001, ADR-DSN-001
- **Acceptance Criteria**:
  - Given the demo catalogue
  - When the captures are generated
  - Then they show only photos listed in test_screens/demo/CREDITS.md with the usage CC0
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: usage.access "CC0" checked on the media record of each of the 20 images; 5 captures and 6 website images regenerated and reviewed (og-image, screen-list, grid, detail, form, desktop). The 5 capture tests write their image then report the known debugDisableShadows harness assertion.
- **Assumptions**: Former photos stay in the git history (stakeholder decision of 2026-12-23).

### TASK-UXE-010: Correct inaccurate public mentions
- **Tier**: S
- **Status**: Done
- **Description**: Replace "All rights reserved" in the Windows resource by the GPL v3 mention, state 150+ requirements on the website, limit the SonarQube workflow to read permission, and record English as the publication language in the project rules.
- **Requirement refs**: RQ-NFR-001, RQ-WEB-001
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given Runner.rc, docs/index.html and build.yaml
  - When they are read
  - Then they hold the corrected mentions
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: N/A (Tier S)
- **Assumptions**: None

### TASK-UXE-011: Restore SonarCloud project key
- **Tier**: L
- **Status**: Done
- **Description**: Put back the key `spashx_flutins`, which SonarCloud does not let the owner change, and amend DEC-NFR-030. Replaces the SonarCloud part of TASK-UXE-006.
- **Requirement refs**: RQ-NFR-008
- **ADR refs**: ADR-NFR-005, ADR-NFR-006
- **Acceptance Criteria**:
  - Given sonar-project.properties and .vscode/settings.json
  - When the project key is read
  - Then it is spashx_flutins
- **Dependencies**: TASK-UXE-006
- **Assignee**: AI
- **Verification**: product_identity_test.dart: the SonarCloud test failed before the change, then 13 passed, 0 skipped. The scan itself still needs a valid SONAR_TOKEN: not verified.
- **Assumptions**: Key kept rather than a new SonarCloud project, to keep the analysis history.
