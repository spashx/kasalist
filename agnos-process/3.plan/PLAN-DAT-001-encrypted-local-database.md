# PLAN-DAT-001: Encrypted local database

## Overview
Delivered v1 data store: local SQLite database through Drift, encrypted with SQLCipher using a device key held in the OS keystore, opened in a defined order at startup (DEC-DAT-001..DEC-DAT-004).
Legacy: ADR-003

## References
- **Requirements**: RQ-DAT-001, RQ-DAT-002, RQ-SEC-001, RQ-TAG-004
- **ADRs**: ADR-DAT-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-DAT-001: Implement encrypted local database
- **Tier**: L
- **Status**: Done
- **Description**: Create the Drift database encrypted by SQLCipher with a generated key stored through flutter_secure_storage (DEC-DAT-001, DEC-DAT-002, DEC-DAT-003, DEC-DAT-004).
- **Requirement refs**: RQ-DAT-001, RQ-DAT-002, RQ-SEC-001, RQ-TAG-004
- **ADR refs**: ADR-DAT-001
- **Acceptance Criteria**:
  - Given a first launch of the application
  - When the database is opened
  - Then all data is stored in a local encrypted SQLite database keyed by an OS-keystore key, with no authentication screen
- **Dependencies**: TASK-NFR-001
- **Assignee**: AI
- **Verification**: Retro-documented: no distinct commit; delivered per legacy implementation status (Appendix B of top-level-requirements-ai-reviewed-implementation-status.md, 2026-03-25); v1 history squashed in commit a4de41a (fix sqlcypher bug)
- **Assumptions**: Granularity reconstructed: no phase list in the legacy decision record and v1 history squashed in commit a4de41a; tier L inferred (new dependencies); dependency inferred from the layer structure
