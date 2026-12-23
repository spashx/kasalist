# PLAN-UXE-009: KasaList launcher icon

## Overview
KasaList logo in place of the default Flutter icon on Android and Windows (stakeholder request, session UXE).

## References
- **Requirements**: RQ-NFR-011, RQ-NFR-006, RQ-DSN-001
- **ADRs**: ADR-DSN-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-UXE-019: Replace default application icons
- **Tier**: M
- **Status**: Done
- **Description**: Replace the Flutter icon by the logo of docs/assets/img/favicon.svg: Android adaptive icon with a monochrome layer, five Android images and the Windows icon.
- **Requirement refs**: RQ-NFR-011, RQ-NFR-006, RQ-DSN-001
- **ADR refs**: ADR-DSN-001
- **Acceptance Criteria**:
  - Given the icon files of Android and Windows
  - When they are read
  - Then each one shows the KasaList logo on the colour `colourSage600`
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: launcher_icon_test.dart: 7 failed with the former icons, 7 passed after, 0 skipped. Icons reviewed as images: adaptive icon in a circle and in a rounded square, Windows icon from 16 to 256 px. Not verified on a device.
- **Assumptions**: Splash screen unchanged (it shows no logo). The icon holds the token value itself, since platform resources cannot read Dart; the test compares both.
