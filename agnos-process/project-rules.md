# KasaList project rules

Project-specific rules added to the AGNOS process. This file is the improvement target of the project.

## Title rules

- **Domain noun "tag"**: the word "tag" is the domain noun of the item tagging feature and MAY appear in the
  titles of TAG artifacts, although it coincides with the trigram TAG (stakeholder decision of 2026-12-17,
  CHECKPOINT-MIG-001; MIGRATION-AUDIT.md section 2.1; TASK-MIG-018).
- **Artifact-type words in MIG titles**: in MIG artifacts, the words "feature", "requirement", "decision" and
  "plan" MAY name the migrated artifacts that the title is about (ex: "Feature file conformity"); they never
  name the title's own artifact type (TASK-MIG-018).
- **Technology in RQ titles**: a technology name (SQLite, PDF, ZIP) MAY appear in a RQ title only when the RQ
  statement makes it a stated constraint (TASK-MIG-018).

## Code reading

- **Tree-sitter for structural code reading**: to locate the files, classes, functions and their doc comments
  in `lib/` and `test/` (traceability audits, code reviews), the agent SHALL parse the Dart sources with
  tree-sitter (Python packages `tree-sitter` and `tree-sitter-language-pack`, grammar `dart`, installed in a
  scratch virtual environment, never in the project) rather than infer the structure from text search
  (user decision of 2026-12-17, session MIG). Text search stays allowed for locating an ID or a literal.

## Verification of claims

- **Code claims need evidence**: a fact about the code (value, call, default, user setting, file location)
  written into an `agnos-process/` artifact SHALL rest on a tool output of the current session, cited in the task's
  `Verification`; an unconfirmed fact is written "not verified" (session MIG, PLAN-MIG-010).

## Visual verification

- **Rendered output review**: a task that changes a printed report or a screen layout SHALL, before Done, render
  it in English and French with worst-case data (longest names, dates and amounts of each locale), review the
  images, and cite the rendered files in its `Verification` (session YOL: 13 verification-caught discrepancies,
  mostly layout defects only visible on renders).

## File editing

- **Line endings kept**: a scripted edit SHALL write files in binary mode (or with `newline=''`) so that a CRLF file
  stays CRLF, and before each commit the agent SHALL compare the carriage-return count of every edited file with
  its last committed version (session MIG: 2 files lost CRLF, PLAN-MIG-010).

## Failure diagnosis

- **Inspect before fixing**: when a compile, lint or test check fails, the agent SHALL read the actual state (full
  error, widget tree dump, printed values) before each fix and SHALL NOT apply a guessed fix; a second failure of
  the same check stops the work as the Error Recovery Protocol orders (session MIG: 3 guessed fixes, PLAN-MIG-010).

## Delegated autonomy

- **Delegated delivery**: WHEN the stakeholder explicitly delegates a whole delivery to the agent, that request
  SHALL stand as the DoR approval of every task in its scope, the session MAY exceed 10 tasks provided a checkpoint
  is written for each further 10, one commit MAY group the tasks delivered by one agent (message citing every task
  ID), and the session report SHALL list each rule relaxed this way (session YOL).

## Publication language

- **English on GitHub by default**: everything published on GitHub (commit messages, branch names, pull request
  titles and descriptions, issues, comments, release notes, repository description, documentation) SHALL be
  written in English, unless the stakeholder asks for another language. The intentional French versions stay:
  `README.fr.md`, the French content of the website and the French localisation of the application (stakeholder
  decision of 2026-12-23, session UXE).
