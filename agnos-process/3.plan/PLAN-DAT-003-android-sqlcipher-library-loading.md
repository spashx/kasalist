# PLAN-DAT-003: Android SQLCipher library loading

## Overview
Delivered fix of the Android startup crash: bundled SQLCipher native library and library override run in the database background isolate (DEC-DAT-009).
Legacy: ADR-015

## References
- **Requirements**: RQ-DAT-002, RQ-NFR-001
- **ADRs**: ADR-DAT-003, ADR-DAT-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-DAT-003: Load SQLCipher library in isolate
- **Tier**: M
- **Status**: Done
- **Description**: Pin sqlcipher_flutter_libs to a version bundling the native library and pass the library override as the isolateSetup callback, with a full-path fallback (DEC-DAT-009).
- **Requirement refs**: RQ-DAT-002, RQ-NFR-001
- **ADR refs**: ADR-DAT-003, ADR-DAT-001
- **Acceptance Criteria**:
  - Given the application installed on Android
  - When it starts and opens the database
  - Then the encrypted database opens through SQLCipher without a library loading crash
- **Dependencies**: TASK-DAT-001
- **Assignee**: AI
- **Verification**: Retro-documented: commit a4de41a (fix sqlcypher bug)
- **Assumptions**: Commit a4de41a also holds the whole squashed v1 baseline; its subject and date (2026-04-01) match this fix; tier M inferred (dependency version change, one function, one test file)
