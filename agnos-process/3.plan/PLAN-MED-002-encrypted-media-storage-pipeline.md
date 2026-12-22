# PLAN-MED-002: Encrypted media storage pipeline

## Overview
Delivered v2 media pipeline: storage paths, photo normalisation, AES-GCM cipher, encrypted media store, encrypted image provider and item deletion use case (DEC-MED-007..DEC-MED-010).
Legacy: WP-A3

## References
- **Requirements**: RQ-MED-005, RQ-MED-006, RQ-MED-007, RQ-SEC-003, RQ-SEC-004, RQ-SEC-002
- **ADRs**: ADR-MED-002

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-MED-003: Implement media storage paths
- **Tier**: L
- **Status**: Done
- **Description**: Add MediaPaths resolving the private media root, the temporary directory and relative keys (DEC-MED-007).
- **Requirement refs**: RQ-SEC-002, RQ-SEC-004
- **ADR refs**: ADR-MED-002
- **Acceptance Criteria**:
  - Given a media storage key
  - When it is resolved
  - Then the file lies under the application-private media root
- **Dependencies**: TASK-OBJ-010
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline); tests: commit 90176e7 (test(lot-A): unit tests for v2 foundations)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-MED-004: Implement photo normalisation processor
- **Tier**: L
- **Status**: Done
- **Description**: Add PhotoProcessor correcting orientation and resizing photos and thumbnails (DEC-MED-007).
- **Requirement refs**: RQ-MED-007
- **ADR refs**: ADR-MED-002
- **Acceptance Criteria**:
  - Given an imported photo
  - When it is stored
  - Then it is a JPEG of quality 85 whose longest edge is at most 2560 pixels, orientation corrected
- **Dependencies**: TASK-OBJ-010
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline); tests: commit 90176e7 (test(lot-A): unit tests for v2 foundations)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-MED-005: Implement media cipher
- **Tier**: L
- **Status**: Done
- **Description**: Add MediaCipher encrypting files with AES-256-GCM under a dedicated keystore key (DEC-MED-007, DEC-MED-008).
- **Requirement refs**: RQ-SEC-003
- **ADR refs**: ADR-MED-002
- **Acceptance Criteria**:
  - Given a media file
  - When it is written
  - Then it is encrypted with AES-256-GCM using a device key held in the OS keystore
- **Dependencies**: TASK-OBJ-010
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline); tests: commit 90176e7 (test(lot-A): unit tests for v2 foundations)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-MED-006: Implement encrypted media store
- **Tier**: L
- **Status**: Done
- **Description**: Add EncryptedMediaStore owning every media byte, with decrypted copies only in the temporary directory (DEC-MED-007, DEC-MED-011).
- **Requirement refs**: RQ-SEC-003, RQ-SEC-004
- **ADR refs**: ADR-MED-002
- **Acceptance Criteria**:
  - Given stored media
  - When a decrypted copy is needed
  - Then it is written only in the dedicated temporary directory
- **Dependencies**: TASK-MED-003, TASK-MED-004, TASK-MED-005
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline); tests: commit 90176e7 (test(lot-A): unit tests for v2 foundations)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-MED-007: Implement encrypted image provider
- **Tier**: L
- **Status**: Done
- **Description**: Add EncryptedMediaImage decoding decrypted bytes for display (DEC-MED-009).
- **Requirement refs**: RQ-SEC-003
- **ADR refs**: ADR-MED-002
- **Acceptance Criteria**:
  - Given an encrypted photo
  - When it is displayed
  - Then it is decrypted in memory without a plaintext file
- **Dependencies**: TASK-MED-006
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list

### TASK-MED-008: Implement item deletion use case
- **Tier**: L
- **Status**: Done
- **Description**: Add DeleteItemsUseCase deleting the item rows then their media folders (DEC-MED-010).
- **Requirement refs**: RQ-MED-005
- **ADR refs**: ADR-MED-002
- **Acceptance Criteria**:
  - Given an item with stored media
  - When it is deleted
  - Then all media files stored for that item are deleted
- **Dependencies**: TASK-MED-006
- **Assignee**: AI
- **Verification**: Retro-documented: commit 0529adc (feat(lot-A): domain v2, schema v2 migration, settings store, encrypted media pipeline); tests: commit 90176e7 (test(lot-A): unit tests for v2 foundations)
- **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package scope list
