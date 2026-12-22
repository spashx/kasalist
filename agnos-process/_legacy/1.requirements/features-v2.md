# Feature Backlog -- Version 2.0
## Asset Inventory Application for Insurance Justification

> **Version:** 2.0
> **Date:** 2026-12-12
> **Status:** AI-authored -- Stakeholder delegated full autonomy (2026-12-12)
> **Input:** `functional-analysis-v1.fr.md` (functional / UX audit of v1.0, French)

This document is the **feature layer** of the engineering process:
`Feature -> Requirements (EARS) -> ADR -> Plan -> Tasks -> Code + Tests`.
Each feature groups the requirement IDs it introduces or amends in
`top-level-requirements-ai-reviewed.md` (section 4).

---

## 1. Motivation

The v1.0 audit identified three families of problems:

1. **Defects** -- features declared "implemented" that do not work as specified
   (sort not reachable, ZIP export failing on Android, orphan media files,
   form data loss).
2. **Gaps against the business goal** -- an insurer needs the *value* of each
   asset, its location and typed proofs (invoice, warranty); the inventory must
   *survive* the loss of the device (theft, fire), which v1.0 cannot guarantee.
3. **Basic UX** -- no read-only detail view, no photo viewer, no way to open a
   document, English-only UI, long single-page form, no desktop adaptation.

---

## 2. Features

| ID | Feature | Lot | Requirements |
|---|---|---|---|
| FEAT-01 | Data foundation: schema v2 migration, private storage location, settings store | A | RQ-NFR-005, RQ-SEC-002, RQ-SET-003 |
| FEAT-02 | Internationalisation (French / English) | A | RQ-LNG-001, RQ-LNG-002 |
| FEAT-03 | Settings screen | B | RQ-SET-001, RQ-SET-002 |
| FEAT-04 | Reliable sorting | B | RQ-SCR-002 (amended), RQ-SCR-005 |
| FEAT-05 | Media file lifecycle and photo compression | A | RQ-MED-005, RQ-MED-006, RQ-MED-007 |
| FEAT-06 | Reliable item form | B | RQ-OBJ-012, RQ-OBJ-013, RQ-OBJ-014, RQ-OBJ-015 |
| FEAT-07 | Tag integrity | B | RQ-TAG-005, RQ-TAG-006 |
| FEAT-08 | Selection consistency | B | RQ-SEL-004 |
| FEAT-09 | Insurance data model (value, brand, room, condition, warranty, notes) | C | RQ-OBJ-001 (amended), RQ-OBJ-018, RQ-OBJ-019, RQ-OBJ-020 |
| FEAT-10 | Typed proof documents | C | RQ-MED-010 |
| FEAT-11 | Media encryption at rest | A | RQ-SEC-003, RQ-SEC-004 |
| FEAT-12 | Encrypted backup and restore | D | RQ-BCK-001, RQ-BCK-002, RQ-BCK-003, RQ-BCK-004 |
| FEAT-13 | Optional app lock | D | RQ-SEC-001 (amended), RQ-SEC-005 |
| FEAT-14 | Item detail view, photo viewer, document opening | E | RQ-OBJ-009 (amended), RQ-DET-001, RQ-DET-002, RQ-DET-003, RQ-OBJ-016, RQ-OBJ-017 |
| FEAT-15 | Richer media handling | E | RQ-MED-008, RQ-MED-009 |
| FEAT-16 | Main screen v2 (summary, filters, grid, empty state) | E | RQ-SCR-006, RQ-SCR-007, RQ-SCR-008, RQ-SCR-009 |
| FEAT-17 | Desktop adaptation (master-detail, shortcuts, right-click) | E | RQ-NFR-003, RQ-NFR-004, RQ-SEL-005 |
| FEAT-18 | Export flow v2 (format choice, save / share / open, Android fix) | E | RQ-EXP-004, RQ-EXP-005, RQ-EXP-006 |
| FEAT-20 | UI review fixes (detail app bar, wide photo, grid card height) | F | RQ-DET-004, RQ-DET-005, RQ-SCR-010 |
| FEAT-21 | Design v3: dossier dashboard (proof figures, next action, warranty alert, rooms) + photo grid + Sérénité identity | G | RQ-DOS-001..004, RQ-SCR-011, RQ-SCR-012, RQ-NFR-006 |
| FEAT-19 | Insurance-grade PDF report | F | RQ-EXP-007, RQ-EXP-008 |

---

## 3. Lot ordering rationale

| Lot | Content | Why this position |
|---|---|---|
| **A -- Foundations** | FEAT-01, 02, 05, 11 | Every later lot writes new fields or strings and displays media; doing the schema migration, the i18n infrastructure and the new media storage pipeline (compression, lifecycle, encryption) first avoids migrating, translating and rewiring image display twice. |
| **B -- Consolidation** | FEAT-03, 04, 06, 07, 08 | Fix what is declared done but broken before adding features; the settings screen is needed to choose the language. |
| **C -- Business model** | FEAT-09..10 | Gives the app its insurance value; needed by the summary, filters and report. |
| **D -- Durability and access control** | FEAT-12, 13 | Makes the inventory survive device loss; protects access to it. |
| **E -- UX overhaul** | FEAT-14..18 | Built on the final data model and storage pipeline. |
| **F -- Report and delivery** | FEAT-19 | Consumes every new field and setting. |

---

## 4. Explicitly out of scope (v2.0)

| Item | Reason |
|---|---|
| Cloud synchronisation / online backup | Requires an account and a server; contradicts the local-only privacy model. The encrypted backup file (FEAT-12) can be stored by the user on any cloud drive. |
| Undo after deletion | Deletion is already protected by a confirmation dialog; an undo would require soft-delete semantics across DB and encrypted files. |
| Sorting by custom properties | Custom keys are per-item (RQ-OBJ-003), so no common column exists to sort on. |
| Warranty push notifications | Needs background scheduling on two platforms; an in-app indicator (RQ-OBJ-020) covers the need. |
| Multiple currencies per inventory | A single default currency (RQ-SET-002) keeps totals meaningful without exchange rates. |
| iOS / macOS / Linux targets | Not requested (RQ-NFR-001). |
