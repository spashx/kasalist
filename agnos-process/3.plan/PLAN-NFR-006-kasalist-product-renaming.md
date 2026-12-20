# PLAN-NFR-006: KasaList product renaming

## Overview
Renaming of the product from "Flutins" to "KasaList", chosen by the stakeholder in session YOL: every user-visible
name changes, technical identifiers stay so that installed versions upgrade without data loss.

## References
- **Requirements**: RQ-NFR-008
- **ADRs**: ADR-NFR-005, ADR-DSN-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-NFR-016: Rename product to KasaList
- **Tier**: L
- **Status**: Not Started
- **Description**: Replace the user-visible name "Flutins" by "KasaList" in the application, the report, the export file names, the Windows and Android resources, the website and the README, keeping technical identifiers and data compatibility.
- **Requirement refs**: RQ-NFR-008
- **ADR refs**: ADR-NFR-005
- **Acceptance Criteria**:
  - Given the application, the report, the website and the README
  - When their user-visible texts are searched for "Flutins"
  - Then none is found and "KasaList" is shown instead
  - And the persistence, backup and restore tests pass unchanged
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: Pending
- **Assumptions**: Pending
