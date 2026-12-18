# PLAN-MIG-010: Process rule improvement

## Overview
Recursive self-improvement effort of session MIG (agnos-self-improvement), 1 iteration, at most 6 lines added to
the improvement target `agnos-process/project-rules.md`. Theme chosen by the stakeholder: verify a claim about the
code before writing it into a process artifact. Motivation: METRICS_LOG.md row 2026-12-18 MIG, 7
verification-caught discrepancies (among them an assumed user theme-mode setting and a whole-ADR supersession that
would have retired a decision still in force).

## References
- **Requirements**: RQ-MIG-002, RQ-MIG-003, RQ-MIG-004
- **ADRs**: None

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-MIG-047: Add code claim verification rule
- **Tier**: S
- **Status**: Done
- **Description**: Add to project-rules.md a rule requiring a tool output of the current session for every fact about the code written into an agnos-process/ artifact.
- **Requirement refs**: RQ-MIG-002, RQ-MIG-003, RQ-MIG-004
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given project-rules.md
  - When the rule is added
  - Then it states the evidence required, where it is cited and how an unverifiable fact is written
  - And the target stays within its 100-line ceiling
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: Section "Verification of claims" added to project-rules.md (6 lines: blank, heading, blank, 3-line rule; first draft of 7 lines compressed). Budget script after edit: `target=agnos-process/project-rules.md ceiling=100 lines=28 left=72` (exit 0). Conflict check: complements AGNOS rule 6 (Verification from tool output) and keeps inferences in `Assumptions`; no conflict found.
- **Assumptions**: Effort sized by the agent at 1 iteration of at most 6 lines (one theme chosen by the stakeholder).
