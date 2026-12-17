# PLAN-MIG-003: Code conformity with requirements

## Overview
Third migration plan of FTR-MIG-001: resolution of the code defects left open by PLAN-MIG-002 in
MIGRATION-REQUIREMENTS-REVIEW.md (RQ-BCK-001, RQ-MED-007, RQ-NFR-006), following the stakeholder answers of
session MIG (2026-12-17): the backup requirement is amended to exclude the device-specific app lock setting,
undecodable photo imports are rejected, and the form photo tiles are not cards (their radius constant is
renamed). Code is located with tree-sitter (project-rules.md, Code reading).

## References
- **Requirements**: RQ-MIG-007, RQ-MIG-008, RQ-BCK-001, RQ-MED-007, RQ-NFR-006
- **ADRs**: ADR-MED-002 (DEC-MED-007), ADR-BCK-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-MIG-020: Amend backup settings scope
- **Tier**: S
- **Status**: Done
- **Description**: Amend RQ-BCK-001 so that the backup contains every setting except the device-specific app lock setting, as coded and decided in ADR-BCK-001.
- **Requirement refs**: RQ-BCK-001, RQ-MIG-008
- **ADR refs**: ADR-BCK-001
- **Acceptance Criteria**:
  - Given RQ-BCK-001 and the backup code that excludes `appLockEnabled`
  - When the requirement is amended
  - Then its statement and acceptance criteria exclude the app lock setting from the backup
  - And they match the rationale of ADR-BCK-001
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: N/A (Tier S)
- **Assumptions**: None

### TASK-MIG-021: Reject undecodable photo imports
- **Tier**: L
- **Status**: Done
- **Description**: Make the media store reject a user photo import whose bytes cannot be decoded, instead of storing the original bytes, and amend RQ-MED-007 and the rationale of DEC-MED-007 accordingly.
- **Requirement refs**: RQ-MED-007, RQ-MED-001
- **ADR refs**: ADR-MED-002 (DEC-MED-007)
- **Acceptance Criteria**:
  - Given a file picked as a photo whose bytes cannot be decoded as an image
  - When the user imports it
  - Then no media file is stored and the import raises an unsupported-photo error
  - And the item form shows the import failure message
  - Given a decodable photo
  - When the user imports it
  - Then it is stored as a JPEG, as before
  - Given a legacy or restored photo (no recompression)
  - When it is imported
  - Then its bytes are kept unchanged, as before
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: Tests written first, red: `UnsupportedPhotoException` not found (compile error). Then green: `encrypted_media_store_test.dart` rejects undecodable photo via importBytes and importFile, item folder absent; importVerbatim and importLegacyFile keep bytes; `import_guard_test.dart` shows "Could not add the file"; decodable-photo JPEG tests unchanged and passing. `flutter analyze`: No issues found. `flutter test`: 546 passed, 0 skipped, 0 failed (Flutter 3.41.9 in scratchpad). RQ-MED-007 criteria and DEC-MED-007 rationale amended.
- **Assumptions**: Rejection reuses the generic `itemFormImportFailed` snackbar (no new localized text); in a multi-photo add, photos after a rejected one are not imported; the old test "undecodable photo kept as is" was replaced because the expected behavior changed (stakeholder answer).

### TASK-MIG-022: Rename photo tile radius constant
- **Tier**: S
- **Status**: Done
- **Description**: Rename `AppConstants.cardBorderRadius` (8) to a photo tile radius constant with a rationale note stating that form photo tiles are not cards under RQ-NFR-006.
- **Requirement refs**: RQ-NFR-006
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the form photo tiles using `AppConstants.cardBorderRadius`
  - When the constant is renamed
  - Then no constant named as a card radius holds a value outside 20 to 24
  - And the photo tiles keep their 8 logical pixel radius
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: N/A (Tier S)
- **Assumptions**: None

### TASK-MIG-023: Record code conformity resolutions
- **Tier**: S
- **Status**: Not Started
- **Description**: Update the RQ-BCK-001, RQ-MED-007 and RQ-NFR-006 rows of the resolution table of MIGRATION-REQUIREMENTS-REVIEW.md with the outcome of this plan.
- **Requirement refs**: RQ-MIG-008, RQ-BCK-001, RQ-MED-007, RQ-NFR-006
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the three rows marked "for PLAN-MIG-003"
  - When the resolutions are recorded
  - Then each row states the stakeholder answer and the task that applied it
- **Dependencies**: TASK-MIG-020, TASK-MIG-021, TASK-MIG-022
- **Assignee**: AI
- **Verification**: N/A (Tier S)
- **Assumptions**: None
