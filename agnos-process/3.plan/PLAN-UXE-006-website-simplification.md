# PLAN-UXE-006: Website simplification

## Overview
Shorter product website and sample report with real photos (stakeholder requests, session UXE). Supersedes the lists
of PLAN-UXE-005.

## References
- **Requirements**: RQ-WEB-001, RQ-WEB-005, RQ-WEB-006, RQ-WEB-008, RQ-EXP-001, RQ-DSN-001
- **ADRs**: ADR-WEB-001, ADR-DSN-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-UXE-013: Shorten website sections
- **Tier**: M
- **Status**: Done
- **Description**: Reduce the use cases from 11 to 8 without cards, the features from 26 in four cards to 9 in one card, and remove the engineering process section with its unused styles and icons.
- **Requirement refs**: RQ-WEB-001, RQ-WEB-005, RQ-WEB-006, RQ-WEB-008, RQ-DSN-001
- **ADR refs**: ADR-WEB-001, ADR-DSN-001
- **Acceptance Criteria**:
  - Given docs/index.html in English and in French
  - When it is displayed from 360 to 1920 px
  - Then 8 use cases and one card of 9 features are shown without horizontal scroll, and no process section
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: website_use_cases_test.dart rewritten for the new RQ-WEB-008: 2 failed before, 2 passed after, 0 skipped. Playwright at 7 widths in en-US and fr-FR: no overflow, no console error. Heights at 1280 px in English: use cases 923 to 508 px, features 1189 to 669 px.
- **Assumptions**: Use cases left to the READMEs: separation or divorce, second home, second-hand sale. AGNOS stays presented in the READMEs.

### TASK-UXE-014: Regenerate sample report images
- **Tier**: M
- **Status**: Done
- **Description**: Generate the sample report with the PDF service of the application and the CC0 demo photos, replace the three images, and show the item page in front.
- **Requirement refs**: RQ-WEB-001, RQ-EXP-001, RQ-EXP-010, RQ-EXP-013
- **ADR refs**: ADR-WEB-001
- **Acceptance Criteria**:
  - Given the sample report images
  - When the website is displayed
  - Then the item page shows a real photo listed in test_screens/demo/CREDITS.md
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: test_screens/demo_report_test.dart: 1 passed, 13-page PDF; pages 1, 10 and 4 rendered with pdftoppm at 110 dpi (910 x 1287 px) and reviewed.
- **Assumptions**: Fictitious owner and invoices; report kept in French as before.

### TASK-UXE-015: Exclude generated translations from SonarCloud
- **Tier**: S
- **Status**: Done
- **Description**: Add `lib/l10n/generated/**` to `sonar.exclusions` (stakeholder request): these files are generated from the .arb files and hold duplicated code.
- **Requirement refs**: RQ-LNG-001
- **ADR refs**: ADR-NFR-006
- **Acceptance Criteria**:
  - Given sonar-project.properties
  - When SonarCloud analyses the main branch
  - Then no file of lib/l10n/generated is analysed
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: N/A (Tier S)
- **Assumptions**: Excluded from the whole analysis, like the other generated files.
