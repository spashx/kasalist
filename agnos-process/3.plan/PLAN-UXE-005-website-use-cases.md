# PLAN-UXE-005: Website use cases

## Overview
Use case section and shorter feature list on the product website (session UXE).

## References
- **Requirements**: RQ-WEB-001, RQ-WEB-005, RQ-WEB-006, RQ-WEB-008, RQ-DSN-001
- **ADRs**: ADR-WEB-001, ADR-DSN-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-UXE-012: Present use cases with compact features
- **Tier**: M
- **Status**: Done
- **Description**: Add the 11 use cases of the READMEs to the website and reduce the 26 features to one line each in four cards.
- **Requirement refs**: RQ-WEB-001, RQ-WEB-005, RQ-WEB-006, RQ-WEB-008, RQ-DSN-001
- **ADR refs**: ADR-WEB-001, ADR-DSN-001
- **Acceptance Criteria**:
  - Given docs/index.html in English and in French
  - When it is displayed from 360 to 1920 px
  - Then the 11 use cases and the 26 features are shown without horizontal scroll
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: website_use_cases_test.dart: 2 failed before, 2 passed after, 0 skipped. Playwright at 360, 600, 768, 960, 1024, 1280 and 1920 px in en-US and fr-FR: no overflow, no console error; renders reviewed at 360 and 1280 px. Feature section height in English: 3340 to about 1190 px at 1280 px, 5710 to about 2345 px at 360 px.
- **Assumptions**: Detailed keyboard shortcut keys removed from the website; the desktop menu starts at 1024 px instead of 960 px, since a sixth entry was added.
