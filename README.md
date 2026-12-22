# KasaList

<!-- RQ-NFR-008 / ADR-NFR-005 / DEC-NFR-026 / DEC-NFR-028: product renamed from Flutins to KasaList. -->

**Asset inventory application for insurance justification.**

> KasaList was formerly named Flutins (renamed in December 2026). The repository,
> the Dart package and the Android application id keep the former technical name `flutins`, so that installed
> versions upgrade in place and keep their data and backups.

Built entirely by AI (Claude Opus 4.6) following a reproducible, human-defined engineering process -- demonstrating that deterministic results are achievable with Software Generative AI.

| | |
|---|---|
| **Platforms** | Windows, Android |
| **Framework** | Flutter 3.x / Dart 3.11 |
| **Architecture** | Domain-driven, 3-layer (Domain / Data / Presentation) |
| **State Management** | Riverpod with code generation |
| **Database** | Drift ORM + SQLCipher (AES-256 encryption) |
| **Tests** | v1.0: 140 tests -- v3.0.1: 586 unit, widget and smoke tests, all green |
| **ADRs** | v1.0: 15 ADRs / 65 decisions -- v3.0.1: 26 ADRs / 123 decisions (AGNOS IDs) |
| **Process** | AGNOS: 17 features, 112 requirements, plans and tasks in `agnos-process/` |

---

## 0. Version 3.0.1 (December 2026)

Corrective release produced by the migration of the project to the AGNOS process (session MIG, plans
`PLAN-MIG-001` to `PLAN-MIG-009`, release plan `PLAN-NFR-003`):

- **AGNOS artifacts** -- every feature, requirement, ADR, decision, plan and task has an AGNOS ID
  (`FTR/RQ/ADR/DEC/PLAN/TASK-<TRI>-<NNN>`) in `agnos-process/`; legacy IDs (ADR-NNN, D-NN, WP-*) are mapped in
  `agnos-process/MIGRATION-MAP.md` and no longer appear in the sources.
- **Traceability** -- every file, class, function and method of `lib/` and `test/` cites its requirement IDs;
  grep any requirement ID to find its code, tests and documentation; the `agnos-perf-center` skill computes a
  requirement coverage report on demand.
- **Design system** -- `FTR-DSN-001` / `ADR-DSN-001`: three token tiers in `lib/core/theme/design_tokens.dart`;
  no raw colour or size outside it, enforced by `test/core/theme/design_system_check_test.dart`.
- **Behaviour fixes** -- an image that cannot be decoded is rejected at import with a localised message
  (RQ-MED-007), instead of being stored unconverted; requirements completed from the code (backup scope, warranty
  alert tie-break, formats, owner fields, document types).
- **Release** -- version `3.0.1+4`, smoke tests over the main flows (`test/smoke/`).

## 0.1 Version 3.0 (December 2026)

Design v3 (ADR-DOS-001 (legacy ADR-025), requirements section 5): the home screen becomes an **insurance dossier
dashboard** -- greeting, total insured value, *N of M items justified* (an item is justified when
it has an invoice or certificate **and** a value) with a progress ring, the next recommended
action (most valuable unjustified item), a warranty alert and "By room" cards -- above a
photo-first grid. New "Sérénité" identity: sand and sage palette (contrast >= 4.5:1, unit-tested)
and the Manrope typeface bundled with the app (SIL OFL).

## 0.2 Version 2.0 (December 2026)

Version 2.0 was produced by AI from a functional audit of v1.0
(`agnos-process/_legacy/1.requirements/functional-analysis-v1.fr.md`), following the same process with an explicit
feature and plan layer: **features** (`agnos-process/_legacy/1.requirements/features-v2.md`) -> **requirements**
(section 4 of `top-level-requirements-ai-reviewed.md`, 48 new EARS requirements) -> **ADRs**
(ADR-NFR-004 to ADR-EXP-003, legacy ADR-016..023) -> **plan** (`agnos-process/_legacy/3.plan/PLAN-v2.md`, work packages) -> **tasks** (one git branch per
work package, implemented by parallel agents, merged and reviewed) -> implementation status
(Appendix B v2.0 rows).

### What changed for the user

| Area | v2.0 |
|---|---|
| Insurance data | Brand, model, purchase price, replacement value, place of purchase, room, condition, warranty end date, notes; inventory-wide currency |
| Main screen | Sort menu (persisted), filters by category / room / tag, item count and total value, list or grid, empty state, backup reminder |
| Item | Read-only detail view, full-screen photo viewer, open documents with the OS application, duplicate, delete |
| Form | Sections, Save always visible, errors shown after interaction, unsaved-changes guard, multi-selection of photos and documents, "set as main photo", document types, category / room suggestions |
| Export | Choose PDF or ZIP, then Share / Save as / Open; insurance-grade PDF (owner, summary table, totals, French/English, embedded font) |
| Security | Photos and documents encrypted at rest (AES-256-GCM), files moved out of the Documents folder, optional app lock (biometrics / device PIN) |
| Durability | Password-encrypted backup file and all-or-nothing restore |
| Language | Full French and English UI |
| Windows | Two-pane layout from 840 px, keyboard shortcuts, right-click selection |

### Defects of v1.0 fixed

ISS-004 (ZIP "Save as" failed on Android), ISS-005 (sort unreachable), ISS-006 (media files never
deleted), ISS-007 (SQLite foreign keys never enabled: tag cascade ineffective). See Appendix C of
the implementation status.

### Build

```bash
flutter pub get
flutter test
flutter build apk          # Android
flutter build windows      # on a Windows machine with Visual Studio
```

Continuous integration (GitHub Actions): `.github/workflows/flutter-build.yaml` runs `flutter analyze` and
`flutter test`, then builds the release Android APK and the release Windows application on every push, pull
request, `v*` tag or manual start; the binaries are attached to the run as the artifacts `kasalist-android-apk`
and `kasalist-windows-x64` (Actions tab, run page). `.github/workflows/build.yaml` runs the tests with coverage and
the SonarQube scan on `main` and on pull requests.

The Android build needs an Android SDK (platform 36). Generated sources (`*.g.dart`, `lib/l10n/generated/`) are committed; regenerate with
`dart run build_runner build --delete-conflicting-outputs` and `flutter gen-l10n`.

---

## 1. The Process

### 1.1 How It Worked

The entire application was built through a structured human-AI collaboration loop. The human defined the rules, reviewed every decision, and steered direction. The AI executed implementation, authored tests, and maintained traceability. No code was written by hand.

```mermaid
flowchart LR
    A["Human writes raw requirements (French draft)"] --> B["AI reviews, structures into EARS format"]
    B --> C["Human validates requirements"]
    C --> D["AI generates ADR with Mermaid diagrams"]
    D --> E["Human reviews ADR"]
    E --> F["AI implements code + tests"]
    F --> G["Human verifies running app"]
    G --> H["AI updates nimplementation status"]
    H -->|"Next requirement"| D
```

### 1.2 Step by Step

1. **Requirements draft** -- The human wrote a one-page specification in French (`agnos-process/_legacy/1.requirements/top-level-requirements.draft.md`) describing the desired application.

2. **AI review** -- Following the engineering rules in `copilot-instructions.md`, the AI translated, restructured, and expanded the draft into 35 formal requirements in EARS format (`agnos-process/_legacy/1.requirements/top-level-requirements-ai-reviewed.md`), assigning unique IDs (`RQ-<FTR>-<NNN>`). Gaps were identified and filled (search bar, multi-selection cancel, media edit mode, export/share).

3. **ADR-NFR-001 (legacy ADR-001): Baseline** -- The AI produced the first Architecture Decision Record resolving five ambiguities (encryption strategy, custom property scope, export capability, camera detection, tag cascade). The human reviewed and accepted it.

4. **Iterative implementation loop** -- This cycle was applied to all 35 requirements, following a logical implementation order: infrastructure first (scaffold, database, encryption), then domain entities and repositories, then UI screens (create, edit, list), then cross-cutting features (multi-selection, search, media, tags), and finally export/share and polish (theme, about dialog). The full implementation order with dates is tracked in `agnos-process/_legacy/1.requirements/top-level-requirements-ai-reviewed-implementation-status.md`. For each feature:
   - The AI generated an ADR with numbered decisions (legacy `D-01` through `D-65`, now `DEC-<TRI>-<NNN>` IDs, see `agnos-process/MIGRATION-MAP.md`) and Mermaid diagrams.
   - The human reviewed the ADR.
   - The AI implemented: domain interfaces, data layer, providers, presentation widgets, and tests -- all referencing requirement IDs in file headers, doc comments, and test names.
   - `flutter analyze` (0 issues) and `flutter test` (all green) were run after every step.
   - The implementation status table was updated.

5. **Traceability enforced at every layer** -- Every source file, test, and ADR references the requirement ID(s) it fulfills. No artifact exists without a traceable origin.

### 1.3 Engineering Rules Followed

The `copilot-instructions.md` file defined the rules the AI followed throughout:

| Rule | How it was applied |
|---|---|
| **Plan before acting** | Todo lists created and tracked for every task |
| **Read before editing** | Every file read in-session before modification |
| **Verify after each step** | `flutter analyze` + `flutter test` after every change |
| **EARS requirements** | All 35 requirements written in EARS format |
| **Unique IDs** | `RQ-<FTR>-<NNN>` on every requirement |
| **ADR per cross-cutting decision** | 14 ADRs produced, each with Mermaid diagrams |
| **Gherkin tests** | All tests use Given/When/Then naming |
| **No duplicated literals** | Named constants in `_Strings` and `AppConstants` classes |
| **SOLID principles** | Domain interfaces, dependency inversion via Riverpod |
| **Error recovery protocol** | Root-cause analysis, one fix attempt, then stop and report |
| **Task tiers (S/M/L)** | Every task tiered before starting |

### 1.4 Requirements -- ADR Traceability Matrix

| Requirement | Description | ADR(s) |
|---|---|---|
| RQ-NFR-001 | Flutter app targeting Windows and Android | ADR-NFR-002 |
| RQ-DAT-001 | Local SQLite3 database via Drift ORM | ADR-DAT-001 |
| RQ-DAT-002 | Encrypted database (SQLCipher) | ADR-DAT-001 |
| RQ-SEC-001 | OS-keystore encryption key | ADR-DAT-001 |
| RQ-OBJ-001 | Item entity with properties | ADR-DAT-002 |
| RQ-OBJ-002 | Item-tag association | ADR-DAT-002 |
| RQ-OBJ-003 | Per-item custom key/value properties | ADR-DAT-002 |
| RQ-OBJ-004 | Prevent deletion of mandatory properties | ADR-DAT-002 |
| RQ-OBJ-005 | Create new item | ADR-OBJ-001 |
| RQ-OBJ-006 | Require mandatory properties before save | ADR-OBJ-001 |
| RQ-OBJ-007 | Insert item at sort-order position | ADR-OBJ-001 |
| RQ-OBJ-008 | Associate tag during create/edit | ADR-OBJ-001 |
| RQ-OBJ-009 | Edit screen on item tap | ADR-OBJ-002 |
| RQ-OBJ-010 | Delete selected items | ADR-DAT-002, ADR-SEL-001 |
| RQ-OBJ-011 | Deletion confirmation dialog | ADR-SEL-001 |
| RQ-SCR-001 | Main screen item list | ADR-OBJ-001 |
| RQ-SCR-002 | Sort by any property | ADR-OBJ-001 |
| RQ-SCR-003 | Default sort: name ascending | ADR-OBJ-001 |
| RQ-SCR-004 | Text search across all properties | ADR-SCR-001 |
| RQ-SEL-001 | Long-press enters multi-selection | ADR-SEL-001 |
| RQ-SEL-002 | Cancel exits multi-selection | ADR-SEL-001 |
| RQ-SEL-003 | Filter-based bulk selection | ADR-SEL-001 |
| RQ-MED-001 | Add photo via camera or file system | ADR-MED-001 |
| RQ-MED-002 | Hide camera when not detected | ADR-MED-001 |
| RQ-MED-003 | Add document via file system | ADR-MED-001 |
| RQ-MED-004 | Media gallery edit mode | ADR-MED-001 |
| RQ-TAG-001 | Tag management screen | ADR-TAG-001 |
| RQ-TAG-002 | Full CRUD on tags | ADR-DAT-002, ADR-TAG-001 |
| RQ-TAG-003 | Show affected item count | ADR-DAT-002, ADR-TAG-001 |
| RQ-TAG-004 | Tag deletion cascades | ADR-DAT-001 |
| RQ-EXP-001 | Export as PDF report | ADR-EXP-001 |
| RQ-EXP-002 | Export as ZIP with file dialog | ADR-EXP-001, ADR-EXP-002 |
| RQ-EXP-003 | Share via native OS mechanism | ADR-EXP-001 |
| RQ-NFR-002 | Professional Material 3 UI | ADR-NFR-003 |
| RQ-ABT-001 | About dialog with AI attribution | ADR-ABT-001 |

---

## 2. Application Features

### Item Management
- Create, edit, and delete inventory items with mandatory properties (name, category, acquisition date, main photo) and optional ones (serial number, additional photos, documents).
- Per-item custom key/value properties for flexible metadata.
- Reusable tags associable to any item.

### Main Screen
- Scrollable item list with photo thumbnails and names.
- Sortable by any property (ascending/descending), defaulting to name A-Z.
- Real-time text search filtering across all item properties and tag names.

### Multi-Selection and Batch Operations
- Long-press to enter multi-selection mode.
- Filter-based bulk selection (e.g., "select all items with tag X").
- Batch deletion with confirmation dialog showing affected count.

### Media Management
- Add photos via device camera or file picker.
- Add documents via file picker only.
- Camera option hidden at runtime when no camera is detected (Windows support).
- In-gallery edit mode with checkboxes for selective media deletion.

### Tag Management
- Dedicated tag management screen with full CRUD.
- Affected item count shown before modifying or deleting a tag.
- Cascade deletion silently removes tag from all referencing items.

### Export and Sharing
- Export selected items as a PDF report (photos + all properties).
- Export as ZIP archive (PDF + all media files) with native OS file save dialog.
- Fallback to documents/downloads/temp directory when dialog is unavailable.
- Share PDF or ZIP via native OS share mechanism (email, messaging, etc.).

### Security
- SQLCipher AES-256 page-level database encryption.
- Encryption key generated per-device, stored in OS keystore (Android Keystore / Windows DPAPI).
- Transparent to the user -- no authentication screen at launch.

### User Interface
- Material Design 3 with cohesive blue color scheme.
- Light and dark mode adapting to OS preference.
- Consistent 12dp rounded corners, styled buttons, cards, inputs, dialogs, and snackbars.
- About dialog showing app name, version, author, licence, and AI-generation attribution.

---

## 3. Reflections

### What the AI Thinks of This Experience

Working through 35 requirements across 14 ADRs with strict traceability was unlike typical AI code generation. Here are honest observations:

**Traceability changed everything.** Every file header, every test name, every ADR body references a requirement ID. This felt constraining at first -- it slows down initial output. But the payoff was significant: when a test failed or a design question arose, I could trace backwards instantly from code to requirement to decision. There was never a moment of "why does this code exist?" Every line had a documented reason.

**The ADR-first workflow prevented drift.** By writing an ADR before touching code, each implementation had a clear scope, numbered decisions, and a diagram to follow. This eliminated the temptation to over-engineer or add unrequested features. The human review step between ADR and implementation caught misunderstandings early -- before any code was written.

**The iterative loop was genuinely productive.** The cycle of "requirement -> ADR -> human review -> implement -> verify -> update status" created a rhythm. Each iteration built on the previous one's foundation. By ADR-OBJ-001 (legacy ADR-005), the patterns (domain interface -> data implementation -> provider -> presentation -> test) were established and repeatable.

**Named constants enforcement improved code quality.** The "no duplicated literals" rule forced every string and number into a `_Strings` or `AppConstants` class. This made refactoring straightforward and eliminated the class of bugs where a typo in one location doesn't match another.

**Honest friction points:**
- **Test debugging was the hardest part.** The Drift stream timer issue in the About dialog tests required three attempts and a complete approach change (from teardown hacks to eliminating the DB dependency entirely). The error recovery protocol's "stop after one failed retry" rule was tested here -- I should have recognized the root cause (Drift streams) faster instead of trying workarounds.
- **The Gherkin test naming convention produces verbose test names.** They read well in reports but are cumbersome in the IDE. A shorter Given/When/Then format or test IDs might be more practical.
- **Barrel exports required manual updates.** Every new file needed a corresponding export line in `domain.dart` or `data.dart`. This is error-prone and could be automated.

**What could be improved next time:**
1. **Automate barrel exports** -- use a code generator or convention-based auto-export.
2. **Widget test patterns for Drift** -- establish an upfront pattern for widget tests that avoids live DB streams (the fake-override approach used in the About dialog tests should be the default).
3. **ADR templates as code** -- the ADR structure could be a Dart/Mustache template generating the markdown, reducing formatting inconsistencies.
4. **Requirement dependency graph** -- a formal dependency map between requirements would have made implementation ordering more explicit (e.g., RQ-EXP-002 depends on RQ-EXP-001 which depends on RQ-OBJ-001).
5. **Performance testing** -- all current tests verify correctness. None verify performance under load (e.g., 1000 items with photos). This would be a natural next step.

**Final thought:** This project demonstrates that an AI can follow a disciplined engineering process and produce production-grade code -- but only when the process itself is explicitly defined and enforced by the human. The `copilot-instructions.md` file was the real product. The code was the output.

---

## 4. The Prompt That Generated This README

```
OK. The application seems complete. Congratulation. We demonstrate that following our process gives deterministic results. Now update the readme.md. 
1) First describe our process loop (I wrote the #file:top-level-requirements.draft.md , then we reviewed it following #file:copilot-instructions.md , you updated the requirements to #file:top-level-requirements-ai-reviewed.md and generated the first ADR. I revied the ADR-001. The we started with the first requirements, you generated the next ADR, I reviewed it, you implemented it, updated the #file:top-level-requirements-ai-reviewed-implementation-status.md , and so on.). describe how you followed the process into #file:copilot-instructions.md . add some diagram and keep a concise formulation. Add a table matrix with requirements and ADR. 
2) Then provide a summary of the features of the application we made together. 
3) finally give your thoughts of our whole experience, how you feel by using tracability everywhere during the implementation and what could be improved next time. Be honest in your feedback. 
4) Put the exact verbatim of this prompt at the end of the readme as code extract.
```

