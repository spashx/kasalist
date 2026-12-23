# PLAN-UXE-003: KasaList public addresses

## Overview
Alignment of the repository, website and SonarCloud addresses with the product name KasaList (session UXE).
The renaming on GitHub and SonarCloud is done by the repository owner; this plan covers the repository files.

## References
- **Requirements**: RQ-NFR-008, RQ-WEB-001, RQ-WEB-002, RQ-WEB-007, RQ-SGN-001, RQ-SGN-002, RQ-SGN-003
- **ADRs**: ADR-NFR-005, ADR-NFR-006

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-UXE-006: Replace former public addresses
- **Tier**: L
- **Status**: Done
- **Description**: Point the READMEs, the website and the SonarCloud settings to the kasalist addresses and guard them with a test (DEC-NFR-030).
- **Requirement refs**: RQ-NFR-008, RQ-WEB-001, RQ-WEB-002, RQ-WEB-007
- **ADR refs**: ADR-NFR-005, ADR-NFR-006
- **Acceptance Criteria**:
  - Given README.md, README.fr.md and docs/index.html
  - When their links are read
  - Then they use github.com/spashx/kasalist and spashx.github.io/kasalist, never the former address
  - Given sonar-project.properties and .vscode/settings.json
  - When the project key is read
  - Then it is spashx_kasalist
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: flutter test test/core/constants/product_identity_test.dart: 4 new tests failed before the change, then 13 passed, 0 skipped, stored-data identifiers included. flutter analyze: no issue. The new addresses cannot be opened before the owner renames the repository: not verified.
- **Assumptions**: Task approved by the stakeholder ("oui" to the renaming pull request towards spashx/kasalist). Website language key `flutins.site.language` kept (DEC-NFR-028).

### TASK-UXE-007: Record Android signing requirements
- **Tier**: M
- **Status**: Done
- **Description**: Write FTR-SGN-001 so that the permanent signing key, postponed after the renaming, is not lost. No implementation.
- **Requirement refs**: RQ-SGN-001, RQ-SGN-002, RQ-SGN-003
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given agnos-process/1.requirements
  - When FTR-SGN-001 is read
  - Then it holds the requirements, the places to change and the not started state
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: agnos-index lists FTR-SGN-001 and RQ-SGN-001 to RQ-SGN-003. Documentation only, no test run.
- **Assumptions**: Requested by the stakeholder; trigram SGN chosen (unused before); implementation expected before the first release.
