# PLAN-WEB-001: Product presentation website

## Overview
Single-page product website under docs/ for GitHub Pages, built on the application design tokens, with download
links served by GitHub releases published by the continuous integration (session YOL).

## References
- **Requirements**: RQ-WEB-001, RQ-WEB-002, RQ-WEB-003, RQ-WEB-004, RQ-WEB-005, RQ-WEB-006
- **ADRs**: ADR-WEB-001, ADR-DSN-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-WEB-001: Build product presentation page
- **Tier**: L
- **Status**: Not Started
- **Description**: Create docs/index.html with its stylesheet, tokens, fonts, screenshots and report image, bilingual, responsive and accessible.
- **Requirement refs**: RQ-WEB-001, RQ-WEB-002, RQ-WEB-004, RQ-WEB-005, RQ-WEB-006
- **ADR refs**: ADR-WEB-001
- **Acceptance Criteria**:
  - Given docs/index.html opened offline at 360 to 1920 px wide in French or English
  - When it is displayed
  - Then it presents the purpose, all features, screenshots, the report and download links without horizontal scroll, with contrast >= 4.5:1
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: Pending
- **Assumptions**: Pending

### TASK-WEB-002: Publish release assets from tags
- **Tier**: S
- **Status**: Not Started
- **Description**: Add a job to the build workflow that creates a GitHub release with the Android APK and the Windows zip when a v* tag is pushed.
- **Requirement refs**: RQ-WEB-003
- **ADR refs**: ADR-WEB-001
- **Acceptance Criteria**:
  - Given a pushed v* tag
  - When the workflow runs
  - Then a GitHub release holds the APK and the Windows zip
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: Pending
- **Assumptions**: Pending
