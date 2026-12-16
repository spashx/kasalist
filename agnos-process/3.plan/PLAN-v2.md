<!-- Generated with Claude Code -->

# Implementation Plan -- Version 2.0

> Inputs: `agnos-process/1.requirements/features-v2.md`, requirements v2.0 (section 4), ADR-016..ADR-023.
> Process per task: read -> plan -> implement -> Gherkin tests -> `flutter analyze` (0 error) ->
> `flutter test` (all green) -> review -> commit referencing requirement IDs -> status update.

---

## 1. Environment (Phase 0 -- done)

| Item | Value |
|---|---|
| Flutter | 3.41.5 stable (revision `2c9eb20739`, the revision recorded in `.metadata`), Dart 3.11.3 |
| Android | cmdline-tools, platform-tools, NDK/build-tools installed by Gradle; JDK 21 |
| Baseline | `flutter analyze`: 2 infos, 0 error -- `flutter test`: **140 passed** -- `flutter build apk --debug`: OK |
| Windows build | Not possible on the Linux build host (requires MSVC); to be run on a Windows machine |
| Version control | local git, `main` + one branch per work package, tag per lot |

---

## 2. Work packages

Lots (A-F) group *features* for traceability (`features-v2.md`). Implementation is organised by
**work package (WP)** = one cohesive code area, so that each screen is rewritten once even when
several lots touch it.

| WP | Title | Tier | Lots / Features | Requirements | ADR | Depends on | Status |
|---|---|---|---|---|---|---|---|
| WP-A1 | Domain v2 (Money, enums, Item/MediaAttachment fields, AppSettings, validation codes) | L | A / FEAT-01, 09, 10 | RQ-OBJ-001, RQ-OBJ-019, RQ-MED-010, RQ-SET-003 | 016, 017, 018 | -- | Done |
| WP-A2 | Data v2 (schema v2 + migration, settings repository, mappers) | L | A / FEAT-01 | RQ-NFR-005, RQ-SET-003 | 017 | A1 | Done |
| WP-A3 | Media pipeline (paths, photo processor, cipher, encrypted store, image provider, delete use case) | L | A / FEAT-05, 11 | RQ-MED-005..007, RQ-SEC-003, RQ-SEC-004 | 019 | A1 | Done |
| WP-A4 | Startup sequence (legacy relocation, garbage collection, temp purge) | L | A / FEAT-01, 11 | RQ-SEC-002, RQ-SEC-003, RQ-NFR-005 | 017, 019 | A2, A3 | Done |
| WP-A5 | i18n infrastructure + extraction of all v1 strings (EN/FR) | L | A / FEAT-02 | RQ-LNG-001, RQ-LNG-002 | 018 | A1 | Done |
| WP-A6 | Rewire v1 screens on the new pipeline (form session, thumbnails, PDF/ZIP readers) | M | A / FEAT-05 | RQ-MED-005, RQ-MED-006 | 019 | A3, A5 | Done |
| WP-1 | Settings screen (language, currency, owner) | M | B / FEAT-03 | RQ-SET-001, RQ-SET-002 | 017, 018 | A | Done |
| WP-2 | Tags integrity and usage counts | M | B / FEAT-07 | RQ-TAG-005, RQ-TAG-006 | 022 | A | Done |
| WP-5 | Detail view, photo viewer, document opener, duplicate/delete, router v2 | L | E / FEAT-14 | RQ-OBJ-009, RQ-DET-001..003, RQ-OBJ-016, RQ-OBJ-017, RQ-OBJ-020 | 016, 022 | A | Done |
| WP-6 | Export flow v2 + PDF report v2 + ZIP fixes | L | E, F / FEAT-18, 19 | RQ-EXP-004..008 | 022, 023 | A | Done |
| WP-7 | Encrypted backup / restore + reminder state | L | D / FEAT-12 | RQ-BCK-001..004 | 020 | A, WP-1 | Done |
| WP-8 | Optional app lock | L | D / FEAT-13 | RQ-SEC-005, RQ-SEC-001 | 021 | A, WP-1 | Done |
| WP-3 | Main screen v2 (sort, filters, summary, grid, empty state, selection, master-detail, shortcuts, banner) | L | B, C, E / FEAT-04, 08, 16, 17 | RQ-SCR-002, RQ-SCR-005..009, RQ-SEL-004, RQ-SEL-005, RQ-NFR-003, RQ-NFR-004, RQ-BCK-004, RQ-OBJ-020 | 022 | WP-5, WP-7 | Done |
| WP-4 | Item form v2 (sections, new fields, validation UX, dirty guard, multi-pick, set main, doc types) | L | B, C, E / FEAT-06, 09, 10, 15 | RQ-OBJ-012..015, RQ-OBJ-018, RQ-OBJ-019, RQ-MED-008..010 | 022 | A | Done |
| WP-9 | UI review fixes: detail app bar overflow, wide-window photo cap, content-sized grid cards | M | F / FEAT-20 | RQ-DET-004, RQ-DET-005, RQ-SCR-010 | 024 | WP-3, WP-5 | Done |
| WP-10 | Design v3: dossier domain (justified items, next action, warranty alert, room summaries), dashboard header, room cards, photo grid, Sérénité theme + bundled Manrope | L | G / FEAT-21 | RQ-DOS-001..004, RQ-SCR-011, RQ-SCR-012, RQ-NFR-006 | 025 | WP-9 | Done |
| WP-F | Release: README, status, version 2.0.0, APK, integration smoke tests, delivery bundle | M | F | all | 016 | all | Planned |

---

## 3. Execution waves and agent organisation

```mermaid
gantt
    dateFormat  X
    axisFormat  %s
    section Lot A (orchestrator)
    A1 Domain v2            :a1, 0, 1
    A2 Data v2              :a2, after a1, 1
    A3 Media pipeline       :a3, after a1, 1
    A4 Startup              :a4, after a3, 1
    A5 i18n                 :a5, after a1, 1
    A6 Rewire v1 screens    :a6, after a5, 1
    section Wave 1 (parallel agents)
    WP-1 Settings           :w1, after a6, 1
    WP-2 Tags               :w2, after a6, 1
    WP-5 Detail             :w5, after a6, 1
    WP-6 Export + PDF       :w6, after a6, 1
    section Wave 2 (parallel agents)
    WP-7 Backup             :w7, after w1, 1
    WP-8 App lock           :w8, after w1, 1
    WP-4 Form v2            :w4, after w1, 1
    section Wave 3
    WP-3 Home v2            :w3, after w7, 1
    WP-F Release            :wf, after w3, 1
```

| Role | Model tier | Responsibility |
|---|---|---|
| Orchestrator | highest-capability model | Requirements, ADRs, plan, Lot A (architecture-defining code), merges, final verification |
| Implementer agents | balanced model | One work package each, in an isolated git worktree; code + Gherkin tests + analyze + test |
| Reviewer agent | highest-capability model | Diff review of each work package against its requirements and ADR before merge |
| Utility agents | fast model | Mechanical tasks (string extraction inventory, translation consistency checks) |

Merge rules: ARB files are merged by key union; generated files (`*.g.dart`,
`lib/l10n/generated/*`) are regenerated after each merge, never hand-merged.

---

## 4. Definition of done (per work package)

- [ ] Every new or changed file carries the requirement IDs and the `Generated with Claude Code` header.
- [ ] Every new public function/method has at least one Gherkin-named test.
- [ ] No user-visible literal outside ARB files; no duplicated constant.
- [ ] `flutter analyze`: no error, no warning.
- [ ] `flutter test`: all green, no pre-existing test weakened.
- [ ] Implementation status table updated.
