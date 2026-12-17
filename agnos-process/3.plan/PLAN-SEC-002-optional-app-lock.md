# PLAN-SEC-002: Optional device-authentication app lock

## Overview
Delivered v2 optional app lock with device authentication, disabled by default, with the fixes of the v2 independent review (DEC-SEC-001..DEC-SEC-004).
Legacy: WP-8

## References
- **Requirements**: RQ-SEC-005, RQ-SEC-001, RQ-SET-002
- **ADRs**: ADR-SEC-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-SEC-005: Wrap device authentication
- **Tier**: L
- **Status**: Done
- **Description**: Put local_auth behind the DeviceAuthenticator domain interface (DEC-SEC-001).
- **Requirement refs**: RQ-SEC-005
- **ADR refs**: ADR-SEC-001
- **Acceptance Criteria**:
  - Given a device without biometric or credential support
  - When the lock option is evaluated
  - Then the app lock is not offered
- **Dependencies**: TASK-SET-004
- **Assignee**: AI
- **Verification**: Retro-documented: commit 191402f (feat(WP-8): optional app lock with device authentication)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the commit body; dependency on legacy WP-1 (PLAN-SET-001) represented by its last task TASK-SET-004

### TASK-SEC-006: Implement lock state machine
- **Tier**: L
- **Status**: Done
- **Description**: Add the AppLockController requiring authentication at launch and after 60 seconds in background (DEC-SEC-002).
- **Requirement refs**: RQ-SEC-005, RQ-SEC-001
- **ADR refs**: ADR-SEC-001
- **Acceptance Criteria**:
  - Given the app lock enabled
  - When the application returns after more than 60 seconds in background
  - Then authentication is required
- **Dependencies**: TASK-SEC-005
- **Assignee**: AI
- **Verification**: Retro-documented: commit 191402f (feat(WP-8): optional app lock with device authentication)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the commit body

### TASK-SEC-007: Implement lock screen overlay
- **Tier**: L
- **Status**: Done
- **Description**: Add the opaque lock screen overlay hiding content until authentication (DEC-SEC-003).
- **Requirement refs**: RQ-SEC-005
- **ADR refs**: ADR-SEC-001
- **Acceptance Criteria**:
  - Given a locked application
  - When it is displayed
  - Then an opaque lock screen hides the inventory until authentication succeeds
- **Dependencies**: TASK-SEC-006
- **Assignee**: AI
- **Verification**: Retro-documented: commit 191402f (feat(WP-8): optional app lock with device authentication)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the commit body

### TASK-SEC-008: Add app lock setting
- **Tier**: L
- **Status**: Done
- **Description**: Add the settings switch, disabled by default, requiring authentication to enable (DEC-SEC-004).
- **Requirement refs**: RQ-SEC-005, RQ-SET-002
- **ADR refs**: ADR-SEC-001
- **Acceptance Criteria**:
  - Given the settings screen with the lock disabled
  - When the user enables the lock
  - Then a successful authentication is required first
- **Dependencies**: TASK-SEC-006
- **Assignee**: AI
- **Verification**: Retro-documented: commit 191402f (feat(WP-8): optional app lock with device authentication)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the commit body

### TASK-SEC-009: Correct app lock review defects
- **Tier**: M
- **Status**: Done
- **Description**: Keep a locked app locked on settings emission, add a pending state and map local_auth errors to failure.
- **Requirement refs**: RQ-SEC-005
- **ADR refs**: ADR-SEC-001
- **Acceptance Criteria**:
  - Given a locked application
  - When a setting is written
  - Then the application stays locked
- **Dependencies**: TASK-SEC-008
- **Assignee**: AI
- **Verification**: Retro-documented: commit 29df2c7 (fix(review): D1 D2 D3 D4 D5 D6 D7 D8 D10 D11 D12 D13, RQ-DET-002, export error codes)
- **Assumptions**: Task reconstructed from the review fix commit; tier M inferred (changes in existing files)
