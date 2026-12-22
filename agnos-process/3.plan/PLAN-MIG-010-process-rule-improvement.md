# PLAN-MIG-010: Process rule improvement

## Overview
Recursive self-improvement effort of session MIG (agnos-self-improvement), 1 iteration extended to 3 by the
stakeholder (themes 2, 1, 3), at most 6 lines each, added to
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

### TASK-MIG-048: Add line ending preservation rule
- **Tier**: S
- **Status**: Done
- **Description**: Second iteration (stakeholder extension, theme 1): add to project-rules.md a rule keeping the line endings of scripted edits, motivated by 4 verification-caught CRLF losses (METRICS_LOG.md 2026-12-18).
- **Requirement refs**: RQ-MIG-007, RQ-MIG-002
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given project-rules.md
  - When the rule is added
  - Then it states how files are written and how line endings are checked before a commit
  - And the target stays within its 100-line ceiling
- **Dependencies**: TASK-MIG-047
- **Assignee**: AI
- **Verification**: Section "File editing" added (6 lines: blank, heading, blank, 3-line rule). Budget script: `target=agnos-process/project-rules.md ceiling=100 lines=34 left=66` (exit 0). Conflict check: no AGNOS or project rule covers line endings; none found.
- **Assumptions**: None

### TASK-MIG-049: Add failure diagnosis rule
- **Tier**: S
- **Status**: Done
- **Description**: Third iteration (stakeholder extension, theme 3): add to project-rules.md a rule requiring an inspection of the actual state before each fix of a failing check, motivated by 4 Error Recovery Protocol invocations, 3 of them on new smoke tests fixed by guesses (METRICS_LOG.md 2026-12-18).
- **Requirement refs**: RQ-MIG-007, RQ-MIG-004
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given project-rules.md
  - When the rule is added
  - Then it states what to inspect before a fix and when to stop
  - And the target stays within its 100-line ceiling
- **Dependencies**: TASK-MIG-047
- **Assignee**: AI
- **Verification**: Section "Failure diagnosis" added (6 lines: blank, heading, blank, 3-line rule). Budget script: `target=agnos-process/project-rules.md ceiling=100 lines=40 left=60` (exit 0). Conflict check: consistent with the Error Recovery Protocol (read the full error, one targeted fix, then stop); it adds the state inspection before the fix; no conflict found.
- **Assumptions**: None
