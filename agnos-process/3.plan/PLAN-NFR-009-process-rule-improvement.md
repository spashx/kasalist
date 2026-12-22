# PLAN-NFR-009: Process rule improvement

## Overview
Recursive self-improvement of session YOL (END SESSION step 3): two rules added to the improvement target
agnos-process/project-rules.md, motivated by the session friction counters (METRICS_LOG.md: 1 question,
6 recoveries, 1 re-tiered task, 13 verification-caught discrepancies).

## References
- **Requirements**: RQ-MIG-002, RQ-MIG-003, RQ-MIG-004
- **ADRs**: None

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-NFR-019: Add rendered output review rule
- **Tier**: S
- **Status**: Done
- **Description**: Add the Visual verification section requiring a bilingual worst-case render review of report and screen layout changes.
- **Requirement refs**: RQ-MIG-002, RQ-MIG-003, RQ-MIG-004
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given a task changing a printed report or a screen layout
  - When it is marked Done
  - Then its Verification cites English and French renders made with worst-case data
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: N/A (Tier S)
- **Assumptions**: Stakeholder asked to apply the drafted rules directly (session YOL), as their approval.
