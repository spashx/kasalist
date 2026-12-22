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

### TASK-NFR-020: Add delegated delivery rule
- **Tier**: S
- **Status**: Done
- **Description**: Add the Delegated autonomy section stating which AGNOS rules a stakeholder delegation of a whole delivery relaxes (DoR approval, 10-task limit, commit per task) and how the relaxation is reported.
- **Requirement refs**: RQ-MIG-002, RQ-MIG-003, RQ-MIG-004
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given a stakeholder delegating a whole delivery
  - When the agent plans, commits and reports
  - Then the delegation stands as DoR approval, checkpoints cover each further 10 tasks, grouped commits cite every task ID, and the session report lists the relaxed rules
- **Dependencies**: TASK-NFR-019
- **Assignee**: AI
- **Verification**: N/A (Tier S)
- **Assumptions**: Stakeholder asked to apply the drafted rules directly (session YOL), as their approval; the rule deliberately relaxes three base AGNOS rules (conflict reported to the stakeholder before the change).
