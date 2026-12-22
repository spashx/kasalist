<!-- Generated with Claude Code -->

# ADR-016: Requirements Baseline v2.0 -- Scope, Ambiguity Resolution and Process Adjustments (RQ-OBJ-001, RQ-SCR-002, RQ-SCR-006, RQ-OBJ-017, RQ-OBJ-019, RQ-SET-002, RQ-DET-003)

## Status

Accepted (2026-12-12 -- stakeholder delegated full autonomy for v2.0)

---

## Context

Version 2.0 of the requirements (`agnos-process/1.requirements/top-level-requirements-ai-reviewed.md`, section 4,
and the feature layer `agnos-process/1.requirements/features-v2.md`) was derived from a functional audit of
v1.0 (`agnos-process/1.requirements/functional-analysis-v1.fr.md`). Like ADR-001 for v1.0, several
requirements leave room for interpretation that must be closed before design:

1. What "value" of an item is totalled (RQ-SCR-006) and how money is represented (RQ-OBJ-019).
2. Whether each item may carry its own currency (RQ-SET-002).
3. Where items lacking the sorted property go (RQ-SCR-002 amendment).
4. What a duplicate copies, in particular media files (RQ-OBJ-017).
5. How a document is opened on each platform (RQ-DET-003).
6. Two engineering rules of `.github/copilot-instructions.md` cannot be applied literally in
   this session (see Decision D-72 and D-73).

Two v1.0 defects were also confirmed by reading third-party sources and are captured here so
that later ADRs can reference them:

| ID | Defect | Evidence |
|---|---|---|
| ISS-004 | ZIP "Save as" always fails on Android | `file_picker 8.3.7` `saveFile()` throws `ArgumentError` on Android/iOS when `bytes` is null (`lib/src/file_picker_io.dart`); `SaveLocationServiceImpl` never passes bytes. |
| ISS-005 | Sort control unreachable | `ItemListNotifier.setSort()` has no caller in `lib/`; the sort is also reset on every stream emission (`const SortOption currentSort` in `build()`). |
| ISS-006 | Media files never deleted | No `File.delete` call exists in `lib/`. |

---

## Decision

| ID | Decision | Rationale |
|---|---|---|
| D-66 | **Money is stored as an integer number of minor units (cents)** in a domain value object `Money`. Parsing accepts `,` or `.` as decimal separator, at most 2 decimals, no sign. | Avoids floating-point rounding in totals; integer columns are trivially sortable in SQLite. |
| D-67 | **A single inventory-wide currency** (setting, default EUR). Amounts carry no currency code. Changing the setting relabels amounts, it does not convert them. | Totals stay meaningful without exchange rates; matches the typical single-household use. |
| D-68 | **Item value = replacement value ?? purchase price ?? 0** for totals (RQ-SCR-006) and the report (RQ-EXP-007). | The insurer reimburses the replacement value when known; purchase price is the documented fallback. |
| D-69 | **Items lacking the sort key are always placed last**, whatever the direction; ties are broken by name ascending. | Prevents empty values from flooding the top of a descending list. |
| D-70 | **Duplicate copies media files** (each file is re-encrypted under the new item's folder) and resets the serial number. | A serial number identifies one physical object; photos are usually still relevant for a twin object. |
| D-71 | **Document opening:** Android uses the `open_filex` plugin (content URI through a FileProvider); Windows launches `explorer.exe <path>` through `dart:io` `Process.start` (no new dependency). The opened file is a decrypted temporary copy (RQ-SEC-004). | `open_filex` supports Android/iOS only; Windows shell association is reached reliably through Explorer. |
| D-72 | **Model identifier header.** The project rule "include the exact model name and version in every generated file" is replaced, for v2.0 artifacts, by the neutral header `Generated with Claude Code`. The exact model used is reported in the delivery report outside the repository. | The AI tool used for v2.0 is not allowed to write model identifiers into repository artifacts. Pre-existing headers are left untouched. |
| D-73 | **Error-recovery protocol.** The rules file contains two thresholds ("one attempt then stop" and "after 3 failures stop"). v2.0 applies: one targeted fix per failure; a second, different root-cause analysis is allowed; after the third failure on the same check the work stops and is reported. | The two rules conflict; the stricter wording is kept for guessing, the explicit "3 failures" threshold for stopping. |
| D-74 | **Out-of-scope list** of `features-v2.md` section 4 is part of this baseline (no cloud sync, no undo, no custom-property sort, no notifications, no multi-currency). | Keeps v2.0 finite and testable. |
| D-75 | **Version and traceability.** App version becomes `2.0.0+2`. Requirement status is tracked in `agnos-process/1.requirements/top-level-requirements-ai-reviewed-implementation-status.md` (Appendix B, v2.0 rows). Task planning lives in `agnos-process/3.plan/`. | Mirrors the v1.0 process and adds the explicit plan layer requested by the stakeholder. |

---

## Consequences

- **Easier:** totals, sorting and the report share one definition of value (D-68) and one
  integer representation (D-66); no currency conversion logic is needed (D-67).
- **Harder:** a user who owns assets bought in several currencies must convert them manually.
- **Constrained:** every later ADR of v2.0 starts its decision numbering at D-76.
- **Process:** every v2.0 file carries the `Generated with Claude Code` header instead of the
  model identifier (D-72).

---

## Diagram

```mermaid
flowchart LR
    A["functional-analysis-v1.fr.md<br/>(audit)"] --> B["features-v2.md<br/>FEAT-01..19"]
    B --> C["Requirements v2.0<br/>section 4 + amendments"]
    C --> D["ADR-016 baseline<br/>D-66..D-75"]
    D --> E["ADR-017..023<br/>design per feature"]
    E --> F["agnos-process/3.plan/<br/>lots A..F, tasks S/M/L"]
    F --> G["Code + Gherkin tests"]
    G --> H["Implementation status<br/>Appendix B"]
    H -->|"next task"| F
```
