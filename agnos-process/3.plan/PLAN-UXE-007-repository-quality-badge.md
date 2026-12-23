# PLAN-UXE-007: Repository quality badge

## Overview
SonarQube Cloud quality gate shown in both READMEs (stakeholder request, session UXE).

## References
- **Requirements**: RQ-WEB-007
- **ADRs**: ADR-NFR-006

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-UXE-016: Add SonarQube badge to READMEs
- **Tier**: S
- **Status**: Done
- **Description**: Show the quality gate badge of the SonarCloud project `spashx_kasalist` under the title of README.md and README.fr.md, linked to the project page.
- **Requirement refs**: RQ-WEB-007
- **ADR refs**: ADR-NFR-006
- **Acceptance Criteria**:
  - Given the repository page on GitHub
  - When either README is displayed
  - Then the quality gate badge is shown and opens the SonarCloud project
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: N/A (Tier S). Badge image not displayed from the session: sonarcloud.io is outside its network allowlist.
- **Assumptions**: Badge `alert_status` (quality gate of the main branch).
