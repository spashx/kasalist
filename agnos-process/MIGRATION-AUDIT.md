# AGNOS conformity audit - agnos-process/ (read-only)

Date: 2026-12-17. Auditor: Process Quality Auditor. Script: /tmp/claude-0/s/709584913652/scratchpad/audit.py (raw: audit.json).

Scope: 16 FTR (100 RQ), 25 ADR (119 DEC), 32 PLAN (119 TASK), MIGRATION-MAP.md, process.idx.md (411 IDs). Definitions in files = 411 = index rows; no duplicate, no title/line-range/file mismatch with the index.

## Summary

| # | Check | Result |
|---|---|---|
| 1 | Template conformity | 1 defect (RQ-NFR-005 NFR with Event-driven EARS type); all headings, field sets, field order, value sets, Gherkin presence, separators, boilerplate conform. Info: every ADR ends with a `Legacy:` line inside `## Diagram`; FTR/PLAN Overviews carry `Legacy:` lines (tolerated extra text). |
| 2 | Title rules (411 titles) | 0 hard violations of word count / article / and-or / modal / conjugated verb / period / TASK verb. Judgment items: 25 "restates TRI TAG", 11 type-word, 3 technology in RQ titles, 1 vague word, 4 multi-concern joins (comma/plus/with), see §2. |
| 3 | EARS | 4 pattern violations (Ubiquitous not "The <system>"), 1 type mismatch (RQ-OBJ-009), 1 keyword outside AGNOS set (WHERE, RQ-SEC-005), 2 lowercase "will" (benign, subordinate clause); 38 compound statements (>1 SHALL) - atomicity, judgment. |
| 4 | DEC statement form | 7 of 119 do not match "The <el> SHALL <use|apply|expose> <mech> for <purpose>"; 0 multi-sentence. |
| 5 | Traceability | All 25 ADR Contexts cite >=1 RQ; all TASK RQ refs exist; 0 dangling IDs in all audited files. 1 plan inconsistency (TASK-MIG-001 cites RQ-MIG-005/007 absent from PLAN-MIG-001 References). Legacy IDs outside Legacy notes: 63 hits, of which 48 are inside quoted commit subjects (allowed) and 15 are not (see §5). |
| 6 | Mermaid | 25/25 ADR OK: each has classDiagram + sequenceDiagram (or more), all inside `## Diagram`. |
| 7 | Fidelity spot-check | 8 RQ + 8 DEC compared: no meaning change. 1 disambiguation (RQ-BCK-004) consistent with code. Details dropped from Statements are kept in Rationale. |
| 8 | Design-system rule | NOT MET: no dedicated design-system RQ/ADR; ADR-NFR-003 + DEC-DOS-004 used as proxy in Dependencies. Recorded only. |

## 1. Template conformity

| File:line | ID | Defect |
|---|---|---|
| 1.requirements/FTR-NFR-001-application-quality-baseline.md:98 | RQ-NFR-005 | NFR EARS Type Event-driven not allowed by NFR template |

Checked: H1/H2 order per type; FTR Owner/Consumers; `---` before both requirement sections; RQ field list and order (Functional 7 fields, NFR 9 fields); Category vs section; EARS Type / Priority / NFR Type value sets; ADR heading order incl. `### DEC` under `## Decision`; Status value form; DEC = exactly Statement+Rationale, no free text; PLAN References + boilerplate line; TASK 10 fields in order; Tier/Status/Assignee value sets; Gherkin Given/When/Then present; filename ID = H1 ID; child trigram = parent trigram. All pass except the row above.

Info (tolerated, not template text): 25/25 ADR files end with a `Legacy: ADR-0NN (D-..)` line placed after the diagrams inside `## Diagram`; FTR and PLAN Overviews contain a `Legacy:` line.

## 2. Title rules

Automated rules with 0 violations over 411 titles: 2-8 words, leading article, " and "/" or ", modal, conjugated verb, final period, TASK base-form verb, figures in FTR/RQ titles.

### 2.1 Findings needing judgment

| File:line | ID | Title | Finding |
|---|---|---|---|
| 2.architecture/ADR-TAG-001-tag-administration-interface.md:1 | ADR-TAG-001 | Tag administration interface | restates TRI TAG |
| 2.architecture/ADR-NFR-002-application-scaffold.md:34 | DEC-NFR-009 | Three-layer clean architecture | vague word clean |
| 2.architecture/ADR-NFR-004-product-scope-baseline-revision.md:63 | DEC-NFR-024 | Explicit out-of-scope feature list | restates type word feature |
| 2.architecture/ADR-TAG-001-tag-administration-interface.md:30 | DEC-TAG-001 | Separate tag mutation notifier | restates TRI TAG |
| 2.architecture/ADR-TAG-001-tag-administration-interface.md:38 | DEC-TAG-003 | Home app bar tag icon | restates TRI TAG |
| 2.architecture/ADR-TAG-001-tag-administration-interface.md:42 | DEC-TAG-004 | Reactive tag list screen | restates TRI TAG |
| 2.architecture/ADR-TAG-001-tag-administration-interface.md:46 | DEC-TAG-005 | Modal tag name dialog | restates TRI TAG |
| 2.architecture/ADR-TAG-001-tag-administration-interface.md:50 | DEC-TAG-006 | Count-aware tag deletion dialog | restates TRI TAG |
| 1.requirements/FTR-MED-001-item-media-handling.md:1 | FTR-MED-001 | Item media handling | vague word handling |
| 3.plan/PLAN-TAG-001-tag-administration-screen.md:1 | PLAN-TAG-001 | Tag administration screen | restates TRI TAG |
| 3.plan/PLAN-TAG-002-tag-name-uniqueness.md:1 | PLAN-TAG-002 | Tag name uniqueness with usage counts | restates TRI TAG |
| 1.requirements/FTR-DAT-001-local-data-persistence.md:23 | RQ-DAT-001 | Local SQLite data storage | technology sqlite |
| 1.requirements/FTR-EXP-001-inventory-export.md:18 | RQ-EXP-001 | PDF report export | technology pdf |
| 1.requirements/FTR-EXP-001-inventory-export.md:31 | RQ-EXP-002 | ZIP archive export to chosen location | technology zip |
| 1.requirements/FTR-MIG-001-agnos-process-conformity.md:30 | RQ-MIG-002 | Feature file conformity | restates type word feature |
| 1.requirements/FTR-MIG-001-agnos-process-conformity.md:42 | RQ-MIG-003 | Decision record conformity | restates type word decision |
| 1.requirements/FTR-MIG-001-agnos-process-conformity.md:54 | RQ-MIG-004 | Plan file conformity | restates type word plan |
| 1.requirements/FTR-TAG-001-item-tagging.md:19 | RQ-TAG-001 | Tag list display | restates TRI TAG |
| 1.requirements/FTR-TAG-001-item-tagging.md:31 | RQ-TAG-002 | Tag lifecycle operations | restates TRI TAG |
| 1.requirements/FTR-TAG-001-item-tagging.md:43 | RQ-TAG-003 | Impact count before tag change | restates TRI TAG |
| 1.requirements/FTR-TAG-001-item-tagging.md:55 | RQ-TAG-004 | Silent tag unlinking on deletion | restates TRI TAG |
| 1.requirements/FTR-TAG-001-item-tagging.md:67 | RQ-TAG-005 | Tag name uniqueness enforcement | restates TRI TAG |
| 1.requirements/FTR-TAG-001-item-tagging.md:79 | RQ-TAG-006 | Tag usage count display | restates TRI TAG |
| 3.plan/PLAN-MIG-001-agnos-artifact-migration.md:17 | TASK-MIG-001 | Write migration feature file | restates type word feature |
| 3.plan/PLAN-MIG-001-agnos-artifact-migration.md:47 | TASK-MIG-003 | Consolidate legacy requirement baseline | restates type word requirement |
| 3.plan/PLAN-MIG-001-agnos-artifact-migration.md:62 | TASK-MIG-004 | Write item-centric feature files | restates type word feature |
| 3.plan/PLAN-MIG-001-agnos-artifact-migration.md:77 | TASK-MIG-005 | Write storage-centric feature files | restates type word feature |
| 3.plan/PLAN-MIG-001-agnos-artifact-migration.md:92 | TASK-MIG-006 | Write cross-cutting feature files | restates type word feature |
| 3.plan/PLAN-MIG-001-agnos-artifact-migration.md:107 | TASK-MIG-007 | Convert first legacy decision records | restates type word decision |
| 3.plan/PLAN-MIG-001-agnos-artifact-migration.md:122 | TASK-MIG-008 | Convert second legacy decision records | restates type word decision |
| 3.plan/PLAN-NFR-003-version-2-release.md:31 | TASK-NFR-004 | Update requirement status table | restates type word requirement |
| 3.plan/PLAN-TAG-001-tag-administration-screen.md:16 | TASK-TAG-001 | Implement tag list screen | restates TRI TAG |
| 3.plan/PLAN-TAG-001-tag-administration-screen.md:31 | TASK-TAG-002 | Implement tag edit dialog | restates TRI TAG |
| 3.plan/PLAN-TAG-001-tag-administration-screen.md:46 | TASK-TAG-003 | Implement tag deletion confirmation | restates TRI TAG |
| 3.plan/PLAN-TAG-002-tag-name-uniqueness.md:16 | TASK-TAG-004 | Enforce unique tag names | restates TRI TAG |
| 3.plan/PLAN-TAG-002-tag-name-uniqueness.md:31 | TASK-TAG-005 | Display tag usage counts | restates TRI TAG |
| 2.architecture/ADR-EXP-001-export-pipeline.md | DEC-EXP-001 | pdf, archive, share_plus packages | three choices joined by commas (split or name the concern) |
| 2.architecture/ADR-MED-001-media-acquisition-interface.md | DEC-MED-001 | image_picker plus file_picker packages | "plus" joins two choices (and-rule evasion) |
| 2.architecture/ADR-NFR-002-application-scaffold.md | DEC-NFR-010 | Android 8.0, Windows 10 minimum targets | comma joins two concerns |
| 3.plan/PLAN-TAG-002-tag-name-uniqueness.md | PLAN-TAG-002 | Tag name uniqueness with usage counts | "with" joins two scopes |
| ADR titles | ADR-DET-001 / ADR-DOS-001 / ADR-ABT-001 | Responsive layout corrections / Insurance dossier dashboard / Application information dialog | name the solution or change, not the topic decided (ex: "Narrow-width layout adaptation", "Dossier completeness presentation", "Application information display") |
| NFR RQ titles | RQ-SEC-001..004, RQ-DAT-001/002 | Transparent device-bound encryption key, Data file storage location, ... | NFR title should name one measurable property of the NFR Type (rule table); these name a mechanism/location |

Notes: "restates TRI TAG" - the trigram TAG coincides with the domain noun "tag"; literal rule violated 25 times (ADR-TAG-001, DEC-TAG-001/003..006, RQ-TAG-001..006, PLAN-TAG-001/002, TASK-TAG-001..005). Options: accept as domain noun (record in project-rules.md) or rephrase ("Label ..."). Type words in MIG titles (feature/decision/plan/requirement) refer to the migrated artifacts, not to the title's own type: likely acceptable. Technology in RQ titles (SQLite, PDF, ZIP) is acceptable only if a stated constraint: RQ-DAT-001 and RQ-EXP-001/002 statements make them constraints. Figures in DEC/PLAN titles (v2, Material 3, 12 dp, 30-day, PBKDF2) are allowed by the rule (FTR/RQ only).

## 3. EARS

| File:line | ID | Type | Finding | Statement (start) |
|---|---|---|---|---|
| 1.requirements/FTR-BCK-001-encrypted-inventory-backup.md:38 | RQ-BCK-002 | Ubiquitous | lowercase modal will | The application SHALL allow the user to restore a backup file after the user has entered its password and confirmed that all current data will be replaced. |
| 1.requirements/FTR-MIG-001-agnos-process-conformity.md:33 | RQ-MIG-002 | Ubiquitous | Ubiquitous should start "The <system>" | Every feature and requirement of `agnos-process/1.requirements/` SHALL be written in a `FTR-<TRI>-<NNN>` file that follows the AGNOS requirement file template,  |
| 1.requirements/FTR-MIG-001-agnos-process-conformity.md:45 | RQ-MIG-003 | Ubiquitous | Ubiquitous should start "The <system>" | Every architecture decision record SHALL be a `ADR-<TRI>-<NNN>` file that follows the AGNOS ADR template, declares each decision as a `### DEC-<TRI>-<NNN>` head |
| 1.requirements/FTR-MIG-001-agnos-process-conformity.md:57 | RQ-MIG-004 | Ubiquitous | Ubiquitous should start "The <system>" | Every delivered or planned work package SHALL be recorded in a `PLAN-<TRI>-<NNN>` file whose tasks are `TASK-<TRI>-<NNN>` entries that follow the AGNOS plan tem |
| 1.requirements/FTR-MIG-001-agnos-process-conformity.md:69 | RQ-MIG-005 | Ubiquitous | Ubiquitous should start "The <system>"; info: 2 SHALL clauses (compound statement) | Every hand-written Dart file of `lib/` and `test/` SHALL cite in comments the RQ IDs and DEC IDs it implements in its header, and every class and function SHALL |
| 1.requirements/FTR-TAG-001-item-tagging.md:46 | RQ-TAG-003 | Event-driven | lowercase modal will | WHEN the user requests the modification or the deletion of a tag, the system SHALL display the number of items that will be affected before applying the change. |
| 1.requirements/FTR-OBJ-001-item-records.md:123 | RQ-OBJ-009 | Event-driven | two WHEN clauses: type should be Complex, or split | WHEN the user taps an item ..., and WHEN the user selects the Edit action ... |
| 1.requirements/FTR-SEC-001-data-protection.md:22 | RQ-SEC-005 | Complex | WHERE (EARS optional-feature) is not one of the AGNOS patterns | WHERE the device supports biometric ... |
| 1.requirements/FTR-NFR-001-application-quality-baseline.md:98 | RQ-NFR-005 | Event-driven | NFR template allows Ubiquitous/State-driven/Unwanted-behavior/Complex only | WHEN the application starts on a database created by a previous schema version ... |

### 3.1 Compound statements (more than one SHALL) - atomicity, judgment

| File:line | ID | Type | SHALL count |
|---|---|---|---|
| 1.requirements/FTR-BCK-001-encrypted-inventory-backup.md:22 | RQ-BCK-001 | Ubiquitous | 2 |
| 1.requirements/FTR-BCK-001-encrypted-inventory-backup.md:52 | RQ-BCK-003 | Unwanted-behavior | 2 |
| 1.requirements/FTR-DOS-001-insurance-dossier-completeness.md:50 | RQ-DOS-003 | Complex | 2 |
| 1.requirements/FTR-DOS-001-insurance-dossier-completeness.md:64 | RQ-DOS-004 | Complex | 2 |
| 1.requirements/FTR-EXP-001-inventory-export.md:34 | RQ-EXP-002 | Complex | 3 |
| 1.requirements/FTR-EXP-001-inventory-export.md:75 | RQ-EXP-005 | Ubiquitous | 2 |
| 1.requirements/FTR-EXP-001-inventory-export.md:88 | RQ-EXP-006 | Event-driven | 2 |
| 1.requirements/FTR-LNG-001-interface-localisation.md:20 | RQ-LNG-001 | Complex | 2 |
| 1.requirements/FTR-MED-001-item-media-handling.md:47 | RQ-MED-003 | Event-driven | 2 |
| 1.requirements/FTR-MED-001-item-media-handling.md:85 | RQ-MED-006 | Complex | 2 |
| 1.requirements/FTR-MED-001-item-media-handling.md:127 | RQ-MED-009 | Complex | 2 |
| 1.requirements/FTR-MED-001-item-media-handling.md:140 | RQ-MED-010 | Ubiquitous | 2 |
| 1.requirements/FTR-MIG-001-agnos-process-conformity.md:69 | RQ-MIG-005 | Ubiquitous | 2 |
| 1.requirements/FTR-NFR-001-application-quality-baseline.md:28 | RQ-NFR-001 | Ubiquitous | 2 |
| 1.requirements/FTR-NFR-001-application-quality-baseline.md:42 | RQ-NFR-002 | Ubiquitous | 2 |
| 1.requirements/FTR-OBJ-001-item-records.md:23 | RQ-OBJ-001 | Ubiquitous | 2 |
| 1.requirements/FTR-OBJ-001-item-records.md:123 | RQ-OBJ-009 | Event-driven | 2 |
| 1.requirements/FTR-OBJ-001-item-records.md:161 | RQ-OBJ-012 | Complex | 4 |
| 1.requirements/FTR-OBJ-001-item-records.md:187 | RQ-OBJ-014 | Complex | 2 |
| 1.requirements/FTR-OBJ-001-item-records.md:225 | RQ-OBJ-017 | Event-driven | 2 |
| 1.requirements/FTR-OBJ-001-item-records.md:238 | RQ-OBJ-018 | Event-driven | 2 |
| 1.requirements/FTR-OBJ-001-item-records.md:251 | RQ-OBJ-019 | Complex | 2 |
| 1.requirements/FTR-SCR-001-inventory-main-screen.md:33 | RQ-SCR-002 | Ubiquitous | 2 |
| 1.requirements/FTR-SCR-001-inventory-main-screen.md:85 | RQ-SCR-006 | Complex | 3 |
| 1.requirements/FTR-SCR-001-inventory-main-screen.md:98 | RQ-SCR-007 | Ubiquitous | 2 |
| 1.requirements/FTR-SCR-001-inventory-main-screen.md:111 | RQ-SCR-008 | Ubiquitous | 2 |
| 1.requirements/FTR-SCR-001-inventory-main-screen.md:149 | RQ-SCR-011 | Complex | 2 |
| 1.requirements/FTR-SEC-001-data-protection.md:50 | RQ-SEC-001 | Complex | 2 |
| 1.requirements/FTR-SEC-001-data-protection.md:69 | RQ-SEC-002 | Complex | 2 |
| 1.requirements/FTR-SEC-001-data-protection.md:88 | RQ-SEC-003 | Complex | 2 |
| 1.requirements/FTR-SEC-001-data-protection.md:106 | RQ-SEC-004 | Complex | 2 |
| 1.requirements/FTR-SEC-001-data-protection.md:22 | RQ-SEC-005 | Complex | 2 |
| 1.requirements/FTR-SEL-001-item-multi-selection.md:33 | RQ-SEL-002 | Complex | 2 |
| 1.requirements/FTR-SEL-001-item-multi-selection.md:57 | RQ-SEL-004 | Event-driven | 2 |
| 1.requirements/FTR-TAG-001-item-tagging.md:70 | RQ-TAG-005 | Unwanted-behavior | 2 |

Most are faithful one-to-one conversions of legacy multi-sentence requirements (two sentences joined with ";"). AGNOS does not forbid compound statements explicitly but asks for testable, specific requirements; splitting would create new RQ IDs and break code traceability, so the recommendation is to keep them unless a requirement is re-opened.

## 4. DEC statement form

| File:line | ID | Finding | Statement (start) |
|---|---|---|---|
| 2.architecture/ADR-DAT-001-encrypted-local-persistence.md:28 | DEC-DAT-004 | not "The <el> SHALL <use|apply|expose> <mech> for <purpose>" | The `main()` function SHALL open the encrypted database before `runApp()` and inject it into the Riverpod `ProviderScope` with `appDatabaseProvider.overrideWithValue(...) |
| 2.architecture/ADR-EXP-001-export-pipeline.md:56 | DEC-EXP-005 | not "The <el> SHALL <use|apply|expose> <mech> for <purpose>" | The selection app bar SHALL expose a PDF export icon (`Icons.picture_as_pdf_outlined`), visible while items are selected, that starts `exportPdf` on the selected ids, rep |
| 2.architecture/ADR-MED-002-media-storage-pipeline.md:25 | DEC-MED-007 | not "The <el> SHALL <use|apply|expose> <mech> for <purpose>" | The application SHALL expose a domain interface `MediaStore` (import, duplicate, read, readThumbnail, exportToTemp, delete, deleteItemFolder, purgeTemp, collectGarbage),  |
| 2.architecture/ADR-NFR-002-application-scaffold.md:43 | DEC-NFR-011 | not "The <el> SHALL <use|apply|expose> <mech> for <purpose>" | The application SHALL use the name "Flutins" and the identifier `com.spashx.flutins` (Android application ID, package identifier; Windows app name `flutins`) as its OS-le |
| 2.architecture/ADR-OBJ-002-item-edit-interface.md:37 | DEC-OBJ-008 | not "The <el> SHALL <use|apply|expose> <mech> for <purpose>" | The router SHALL register a `GoRoute` for `AppRoutes.itemEdit` that extracts the `id` path parameter and builds `ItemFormScreen(itemId: id)`, declared after the literal ` |
| 2.architecture/ADR-TAG-001-tag-administration-interface.md:35 | DEC-TAG-002 | not "The <el> SHALL <use|apply|expose> <mech> for <purpose>" | The router SHALL register a `GoRoute` for `AppRoutes.tagManagement` building `TagManagementScreen`, with no path parameter, for reaching the tag screen (RQ-TAG-001). |
| 2.architecture/ADR-TAG-001-tag-administration-interface.md:39 | DEC-TAG-003 | not "The <el> SHALL <use|apply|expose> <mech> for <purpose>" | The home screen SHALL expose a tag icon button (`Icons.label_outline`) in its default app bar, hidden in selection mode, navigating to the tag screen, as the entry point  |

Verbs used: register (DEC-OBJ-008, DEC-TAG-002), open/inject (DEC-DAT-004), expose without "for <purpose>" (DEC-EXP-005, DEC-MED-007, DEC-TAG-003 uses "as the entry point"), use ... "as its OS-level" without "for" (DEC-NFR-011). Info: many conforming DEC statements pack several parameters (ex DEC-BCK-002, DEC-SCR-005); acceptable as one mechanism with its parameters.

## 5. Traceability

- ADR Context cites >=1 RQ: 25/25.
- TASK Requirement refs: all present, all RQ IDs, all exist; ADR refs hold only ADR IDs.
- Dangling references (any FTR/RQ/ADR/DEC/PLAN/TASK ID, incl. range endpoints `X..NNN`) across FTR, ADR, PLAN, MIGRATION-MAP.md and process.idx.md: 0.

| File:line | ID | Finding |
|---|---|---|
| 3.plan/PLAN-MIG-001-agnos-artifact-migration.md:21 | TASK-MIG-001 | task RQ RQ-MIG-005 not in PLAN References.Requirements |
| 3.plan/PLAN-MIG-001-agnos-artifact-migration.md:21 | TASK-MIG-001 | task RQ RQ-MIG-007 not in PLAN References.Requirements |

### 5.1 Legacy IDs outside a Legacy note

Allowed: inside quoted commit subjects `commit <sha> (feat(WP-n): ...)` - 48 hits in PLAN Verification fields (PLAN-BCK-001, DET-001, DET-002, DOS-001, EXP-003, OBJ-004, SCR-002, SEC-002, SET-001, TAG-002).

Not allowed (no Legacy prefix, not a commit subject):

| File:line | Legacy ID | Line |
|---|---|---|
| 1.requirements/FTR-MIG-001-agnos-process-conformity.md:4 | ADR-001 | Migration of the legacy engineering artifacts of `agnos-process/` (requirement documents, ADR-001..ADR-025 |
| 1.requirements/FTR-MIG-001-agnos-process-conformity.md:4 | ADR-025 | Migration of the legacy engineering artifacts of `agnos-process/` (requirement documents, ADR-001..ADR-025 |
| 1.requirements/FTR-MIG-001-agnos-process-conformity.md:5 | D-01 | with decisions D-01..D-118, PLAN-v2 work packages) and of the source-code traceability comments to the AGNOS |
| 1.requirements/FTR-MIG-001-agnos-process-conformity.md:5 | D-118 | with decisions D-01..D-118, PLAN-v2 work packages) and of the source-code traceability comments to the AGNOS |
| 3.plan/PLAN-BCK-001-encrypted-inventory-backup.md:29 | WP-1 | - **Assumptions**: Tier inherited from the legacy work package (L); task split from the work package title; dependency on WP-1 represented by its last |
| 3.plan/PLAN-MIG-001-agnos-artifact-migration.md:44 | D-15-1 | - **Verification**: MIGRATION-MAP.md: 25 ADR, 119 D (118 + D-15-1, 0 duplicate), 20 FEAT, 31 PLAN rows; loop over the 91 distinct D-NN of lib/ and tes |
| 3.plan/PLAN-MIG-001-agnos-artifact-migration.md:110 | ADR-001 | - **Description**: Convert ADR-001..ADR-013 to AGNOS ADR files with DEC headings, as given by the mapping. |
| 3.plan/PLAN-MIG-001-agnos-artifact-migration.md:110 | ADR-013 | - **Description**: Convert ADR-001..ADR-013 to AGNOS ADR files with DEC headings, as given by the mapping. |
| 3.plan/PLAN-MIG-001-agnos-artifact-migration.md:114 | ADR-001 | - Given the mapping of ADR-001..ADR-013 |
| 3.plan/PLAN-MIG-001-agnos-artifact-migration.md:114 | ADR-013 | - Given the mapping of ADR-001..ADR-013 |
| 3.plan/PLAN-MIG-001-agnos-artifact-migration.md:125 | ADR-014 | - **Description**: Convert ADR-014..ADR-025 to AGNOS ADR files with DEC headings, as given by the mapping. |
| 3.plan/PLAN-MIG-001-agnos-artifact-migration.md:125 | ADR-025 | - **Description**: Convert ADR-014..ADR-025 to AGNOS ADR files with DEC headings, as given by the mapping. |
| 3.plan/PLAN-MIG-001-agnos-artifact-migration.md:129 | ADR-014 | - Given the mapping of ADR-014..ADR-025 |
| 3.plan/PLAN-MIG-001-agnos-artifact-migration.md:129 | ADR-025 | - Given the mapping of ADR-014..ADR-025 |
| 3.plan/PLAN-SEC-002-optional-app-lock.md:29 | WP-1 | - **Assumptions**: Tier inherited from the legacy work package (L); task split from the commit body; dependency on WP-1 represented by its last task |

FTR-MIG-001 and PLAN-MIG-001 describe the migration itself, so citing legacy ranges is semantically needed; fix by prefixing with "legacy" wording (ex "legacy decision records ADR-001..ADR-025") or moving to a `Legacy:` line. PLAN-BCK-001:29 and PLAN-SEC-002:29 ("dependency on WP-1") should name the AGNOS TASK instead (TASK-SET-00x).

## 6. Mermaid

| ADR | Diagram kinds | Result |
|---|---|---|
| ADR-ABT-001 | ['classDiagram', 'sequenceDiagram'] | OK |
| ADR-BCK-001 | ['classDiagram', 'sequenceDiagram'] | OK |
| ADR-DAT-001 | ['classDiagram', 'sequenceDiagram'] | OK |
| ADR-DAT-002 | ['classDiagram', 'sequenceDiagram'] | OK |
| ADR-DAT-003 | ['classDiagram', 'sequenceDiagram'] | OK |
| ADR-DAT-004 | ['classDiagram', 'sequenceDiagram'] | OK |
| ADR-DET-001 | ['classDiagram', 'sequenceDiagram', 'flowchart'] | OK |
| ADR-DOS-001 | ['classDiagram', 'sequenceDiagram'] | OK |
| ADR-EXP-001 | ['classDiagram', 'stateDiagram-v2'] | OK |
| ADR-EXP-002 | ['classDiagram', 'sequenceDiagram'] | OK |
| ADR-EXP-003 | ['classDiagram', 'sequenceDiagram'] | OK |
| ADR-LNG-001 | ['classDiagram', 'sequenceDiagram'] | OK |
| ADR-MED-001 | ['classDiagram', 'sequenceDiagram'] | OK |
| ADR-MED-002 | ['classDiagram', 'sequenceDiagram', 'flowchart'] | OK |
| ADR-NFR-001 | ['classDiagram', 'sequenceDiagram'] | OK |
| ADR-NFR-002 | ['classDiagram', 'sequenceDiagram'] | OK |
| ADR-NFR-003 | ['classDiagram', 'sequenceDiagram'] | OK |
| ADR-NFR-004 | ['classDiagram', 'sequenceDiagram', 'flowchart'] | OK |
| ADR-OBJ-001 | ['classDiagram', 'sequenceDiagram'] | OK |
| ADR-OBJ-002 | ['classDiagram', 'sequenceDiagram'] | OK |
| ADR-SCR-001 | ['classDiagram', 'sequenceDiagram'] | OK |
| ADR-SCR-002 | ['classDiagram', 'sequenceDiagram', 'flowchart'] | OK |
| ADR-SEC-001 | ['classDiagram', 'stateDiagram-v2'] | OK |
| ADR-SEL-001 | ['classDiagram', 'stateDiagram-v2'] | OK |
| ADR-TAG-001 | ['classDiagram', 'stateDiagram-v2'] | OK |

## 7. Fidelity spot-check (legacy vs AGNOS)

Sources: _legacy/1.requirements/top-level-requirements-ai-reviewed.md (RQ), _legacy/2.architecture/ADR-0NN (D-NN).

| ID | Legacy source | Verdict |
|---|---|---|
| RQ-BCK-004 | top-level §RQ-BCK-004 | Ambiguous legacy "items>=1 and no backup, or backup >30 d" resolved as items>=1 AND (no backup OR >30 d). Matches code lib/domain/services/backup_reminder.dart:15-17 and D-95. Clarification, no meaning change. |
| RQ-OBJ-012 | top-level §RQ-OBJ-012 | Same meaning; second sentence recast as IF..THEN. OK |
| RQ-SCR-006 | top-level §RQ-SCR-006 + v3.0 amendment | Amendment merged as WHILE clause. OK |
| RQ-SEC-003 | top-level §RQ-SEC-003 | "at first launch" moved into WHEN trigger. OK |
| RQ-EXP-005 | top-level §RQ-EXP-005 | Subject changed from "the ZIP archive" to "the application"; same constraint. OK |
| RQ-MED-006 | top-level §RQ-MED-006 | Verbatim with WHEN. OK |
| RQ-TAG-003 | top-level §RQ-TAG-003 | Verbatim. OK |
| RQ-DOS-003 | top-level §RQ-DOS-003 | Verbatim, joined. OK |
| RQ-DAT-001 / RQ-NFR-005 / RQ-SEC-005 | top-level | Verbatim (extra checks). OK |
| DEC-BCK-002 | D-92 | Parameters identical; manifest iteration note moved to Rationale; adds "password >= 8 chars entered twice" from RQ-BCK-001 (scope addition, harmless). |
| DEC-BCK-005 | D-95 | Same rule. OK |
| DEC-DAT-009 | D-15-1 | Same; "not in main isolate" covered by Rationale. OK |
| DEC-NFR-023 | D-73 | Same thresholds. OK |
| DEC-EXP-009 | D-55 | Same signature. OK |
| DEC-SEC-002 | D-97 | States list (unlocked/locked/authenticating) not in Statement but in Consequences/diagram. OK |
| DEC-SCR-005 | D-101 | Narrow-width push route moved to Rationale. OK |
| DEC-NFR-016 | D-66 | Same. OK |

## 8. Design-system rule (record only)

No `RQ`/`ADR` dedicated to a design system exists (grep "design system" finds 20 mentions in 10 ADRs, all pointing to ADR-NFR-003 "Visual theme" and DEC-DOS-004 "Sérénité theme tokens" as the de-facto design system). UI RQs list ADR-NFR-003 and DEC-DOS-004 in Dependencies (ex FTR-BCK-001). MANDATORY DESIGN SYSTEM is therefore not met; it is the planned next step (agnos-design-system skill). Theme code lives in lib/core/theme/.

## 9. Proposed fixes

### Mechanical

1. RQ-NFR-005: EARS Type Event-driven -> Complex (or rephrase as State-driven/Ubiquitous) - FTR-NFR-001:98.
2. RQ-OBJ-009: EARS Type Event-driven -> Complex - FTR-OBJ-001:122.
3. PLAN-MIG-001 References.Requirements: add RQ-MIG-005, RQ-MIG-007 (cited by TASK-MIG-001:21), or remove them from TASK-MIG-001.
4. PLAN-BCK-001:29, PLAN-SEC-002:29: replace "WP-1" by the AGNOS TASK ID it maps to.
5. FTR-MIG-001:4-5, PLAN-MIG-001:44,110,114,125,129: prefix legacy ranges with "legacy" or move to a Legacy: line.
6. RQ-MIG-002..005 statements: start with "The AGNOS process artifacts / The source code SHALL ..." (Ubiquitous form).
7. 7 DEC statements: rewrite to "The <el> SHALL <use|apply|expose> <mech> for <purpose>" (DEC-DAT-004, DEC-EXP-005, DEC-MED-007, DEC-NFR-011, DEC-OBJ-008, DEC-TAG-002, DEC-TAG-003).
8. Regenerate process.idx.md with agnos-index after any title change.

### Needs judgment

1. TRI "TAG" vs domain noun "tag" (25 titles): accept via project-rules.md, or rephrase.
2. Multi-concern DEC titles: DEC-EXP-001, DEC-MED-001, DEC-NFR-010 (split DEC or name one mechanism, ex "Third-party export packages").
3. ADR titles naming the solution: ADR-DET-001, ADR-DOS-001 (and borderline ADR-ABT-001, ADR-DAT-001).
4. NFR RQ titles not naming a measurable property: RQ-SEC-001..004, RQ-DAT-001/002.
5. RQ-SEC-005 WHERE keyword: keep (EARS optional feature) or rewrite as WHILE.
6. 38 compound RQ statements: keep (traceability stability) unless re-opened.
7. FTR-MED-001 "Item media handling": "handling" is vague -> "Item media attachments".
8. Design-system RQ/ADR creation (MANDATORY DESIGN SYSTEM) - next step.
