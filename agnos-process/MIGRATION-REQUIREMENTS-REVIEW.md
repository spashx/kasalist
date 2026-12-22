# AGNOS requirement migration review

TASK-MIG-003 deliverable (RQ-MIG-002): per-RQ source, legacy implementation status, amendments, contradictions and gaps found while consolidating the five legacy requirement documents into the FTR files. Contradictions are recorded, not resolved: the FTR files keep the latest reviewed wording (`top-level-requirements-ai-reviewed.md` v3.0). Open points need a stakeholder decision.


Sources: TLR = top-level-requirements-ai-reviewed.md v3.0 (wording retained); DRAFT = top-level-requirements.draft.md (FR);
STATUS = top-level-requirements-ai-reviewed-implementation-status.md; FEAT = features-v2.md; FA = functional-analysis-v1.fr.md (FR audit of v1).

Gaps common to every RQ below (not repeated per row):
- G1 Priority: no legacy document gives any priority -> **Must** assigned to all 52 RQs.
- G2 Acceptance criteria: no legacy document gives any -> all Gherkin criteria derived strictly from the statement (example data invented for illustration only).
- G3 Rationale: none in legacy -> one sentence derived from FA defects (B*) / FA section 3-4 gaps / FEAT motivation / TLR section 5 source note.
- G4 Legacy decision IDs in statements: RQ-DOS-002 cites "D-68" -> rewritten DEC-NFR-018 (MIGRATION-MAP).
- G5 Design system: UI RQs depend on RQ-NFR-002, RQ-NFR-006, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004 (token source lib/core/theme/app_theme.dart: AppPalette, AppShape). No colour/radius/spacing literal appears in any OBJ/SCR/SEL/TAG/DET/DOS statement.

## OBJ

| ID | Source used | Status (STATUS) | Amendments v1 -> v2/v3 | Contradictions | Gaps |
|---|---|---|---|---|---|
| RQ-OBJ-001 | TLR 2.1 + [v2.0] | v1 "Implemented and tested (data layer)"; v2 amended: Implemented and tested (ADR-017) | v2.0: nine optional insurance properties added | DRAFT 2.1: "facture d'achat" listed both as property and inside documents (TLR log #1 removed the duplicate). DRAFT: "les propriétés énumérées sont des entrées prédéfinies de la collection des propriétés" vs TLR log #18 / FA B16: implemented as typed fields | "Purchase invoice" is not identifiable as such (FA 3.4) until RQ-MED-010 document types -- link not stated in RQ |
| RQ-OBJ-002 | TLR 2.1 | Implemented and tested (data layer); v2 note: UI complete since v1.1 | None | None | None |
| RQ-OBJ-003 | TLR 2.1 | Implemented and tested (data layer); superseded note as OBJ-002 | Clarified in v1.1 (log #9: keys per item) | DRAFT: custom properties and predefined properties in ONE collection vs TLR: separate per-item collection (log #18) | None |
| RQ-OBJ-004 | TLR 2.1 | Implemented and tested (ItemValidator) | None | DRAFT/TLR wording "prevent deletion from the property collection" presumes the collection model of DRAFT; with typed fields (log #18) no deletion path exists -- statement is satisfied by construction; verification is by absence of a removal action | Statement weakly testable after typed-field choice |
| RQ-OBJ-005 | TLR 2.3 | Implemented and tested (ADR-005) | None | None | None |
| RQ-OBJ-006 | TLR 2.3 | Implemented and tested | None (behaviour refined by RQ-OBJ-012) | v1 implementation disabled the save button (FA B6) vs RQ-OBJ-012 "save action shall remain enabled": not a wording conflict, OBJ-006 kept unchanged, OBJ-012 governs the UI | None |
| RQ-OBJ-007 | TLR 2.3 | Implemented and tested | None | STATUS v1 "Implemented" while sort control unreachable and reset on every emission (ISS-005, FA B1/B2): sorted insertion only by default name order in v1 | None |
| RQ-OBJ-008 | TLR 2.3 | Implemented and tested | None | None | None |
| RQ-OBJ-009 | TLR 2.4 [v2.0 supersedes] | v1 "Edit screen on item tap" Implemented; v2 amended: Implemented and tested (ADR-022) | v2.0: tap opens read-only detail (RQ-DET-001); edit from detail | DRAFT 2.4 / TLR v1 sentence "tap -> edit screen" vs [v2.0] "tap -> detail view"; v2 wording retained. ADR-SEL-001 (legacy ADR-007) still describes "Tap item -> EditScreen" | None |
| RQ-OBJ-010 | TLR 2.5 | Implemented and tested (ADR-004, ADR-007) | None | ISS-006: media files never deleted with items in v1 (fixed through RQ-MED-005) | None |
| RQ-OBJ-011 | TLR 2.5 | Implemented and tested | v1.1 added "stating the count" (DRAFT: confirmation only) | None | None |
| RQ-OBJ-012 | TLR 4.4 | Implemented and tested (ADR-022) | New v2.0 | Contradicts v1 behaviour (FA B6), not v1 wording | None |
| RQ-OBJ-013 | TLR 4.4 | Implemented and tested | New v2.0 | None | "Unsaved changes" definition not in RQ (ADR-SCR-002 D-106: compare with initial state) |
| RQ-OBJ-014 | TLR 4.4 | Implemented and tested | New v2.0 | None | Statement bundles two concerns (reject invalid key / rename key) -- kept as one RQ to preserve the legacy ID; title "Custom property key editing" |
| RQ-OBJ-015 | TLR 4.4 | Implemented and tested | New v2.0 | None | None |
| RQ-OBJ-016 | TLR 4.5 | Implemented and tested | New v2.0 | None | None |
| RQ-OBJ-017 | TLR 4.5 | Implemented and tested (ADR-016) | New v2.0 | None | Media duplication semantics (re-encrypted copies) only in DEC-NFR-020, not in RQ |
| RQ-OBJ-018 | TLR 4.4 | Implemented and tested | New v2.0 | None | Predefined category list not specified in any requirement document (only in code/l10n) |
| RQ-OBJ-019 | TLR 4.4 | Implemented and tested (ADR-016) | New v2.0 | None | No upper bound stated although REV-D* fixed a "money overflow" defect |
| RQ-OBJ-020 | TLR 4.4 | Implemented and tested | New v2.0 | Window differs from RQ-DOS-004: OBJ-020 = any past end or <= 30 days ahead; DOS-004 = +/- 30 days. Both kept (different purposes), not a conflict but easy to confuse | None |

## SCR

| ID | Source used | Status | Amendments | Contradictions | Gaps |
|---|---|---|---|---|---|
| RQ-SCR-001 | TLR 2.2 | Implemented and tested | None | "as a list showing thumbnail and name" vs RQ-SCR-008 (grid layout) and RQ-SCR-012 (grid shows value too); FA 1.3: v1 list also showed category. v1 wording kept; SCR-008 added as dependency | Not amended for the grid layout |
| RQ-SCR-002 | TLR 2.2 + [v2.0] | v1 "Implemented and tested" -- WRONG per STATUS v2 correction (ISS-005, FA B1); v2 amended Implemented and tested | v2.0: control in action bar, list of 7 sortable properties, custom properties excluded, missing values last | DRAFT 2.2 / TLR v1 "sort by ANY item property" vs [v2.0] "custom properties are not sortable" (also FEAT section 4 out of scope); v2 wording retained | Brand, model, condition, warranty end, place of purchase not sortable -- no rationale recorded |
| RQ-SCR-003 | TLR 2.2 | Implemented and tested | Added in v1.1 (log #4) | Interaction with RQ-SCR-005 (persisted sort) not stated: default applies only when no sort was persisted (assumption in criteria) | None |
| RQ-SCR-004 | TLR 2.2 | Implemented and tested (ADR-008) | None | **Code vs statement**: lib/presentation/home/item_search_filter.dart searches name, category, serial number, custom properties and tag names only; v2 properties (brand, model, room, place of purchase, notes, condition) are NOT searched although RQ says "all item properties" and STATUS says Implemented | Possible implementation defect to raise with the lead (not fixed: out of migration scope) |
| RQ-SCR-005 | TLR 4.3 | Implemented and tested | New v2.0 | None | None |
| RQ-SCR-006 | TLR 4.3 + [v3.0] | Implemented and tested; v3.0 amended Implemented and tested (ADR-025) | v3.0: figures carried by the dashboard while shown | None | Value rule duplicated in DEC-NFR-018 |
| RQ-SCR-007 | TLR 4.3 | Implemented and tested | New v2.0 | None | None |
| RQ-SCR-008 | TLR 4.3 | Implemented and tested | New v2.0 | None | None |
| RQ-SCR-009 | TLR 4.3 | Implemented and tested | New v2.0 | None | None |
| RQ-SCR-010 | TLR 4.3 [v2.1] | Implemented and tested (ADR-024) | New v2.1 | Card content "thumbnail, name, value, warranty badge" (v2.1) vs RQ-SCR-012 (v3.0) square photo with value and badge OVERLAID: SCR-010 content list partly outdated; v3.0 TLR keeps both unamended | Ask stakeholder whether SCR-010 is superseded by SCR-012 |
| RQ-SCR-011 | TLR 5.2 | Implemented and tested (ADR-025) | New v3.0 | None | Rooms ordering not specified |
| RQ-SCR-012 | TLR 5.2 | Implemented and tested | New v3.0 | See RQ-SCR-010 | None |

## SEL

| ID | Source used | Status | Amendments | Contradictions | Gaps |
|---|---|---|---|---|---|
| RQ-SEL-001 | TLR 2.6 | Implemented and tested | None | None | None |
| RQ-SEL-002 | TLR 2.6 | Implemented and tested | Added in v1.1 (log #6) | None | None |
| RQ-SEL-003 | TLR 2.6 | Implemented and tested | None (scope refined by RQ-SEL-004) | TLR v1 "select all items matching criteria" vs RQ-SEL-004 "only the displayed items, added to the selection" (FA B14: v1 selected all and replaced) -- SEL-003 kept, SEL-004 narrows it | Criteria list not stated (FA 1.3: all / by tag / by category) |
| RQ-SEL-004 | TLR 4.3 | Implemented and tested | New v2.0 | None | None |
| RQ-SEL-005 | TLR 4.3 | Implemented and tested | New v2.0 | None | Platform clause "On Windows" written as WHILE state (EARS Complex) |

## TAG

| ID | Source used | Status | Amendments | Contradictions | Gaps |
|---|---|---|---|---|---|
| RQ-TAG-001 | TLR 2.7 | Implemented and tested | None | None | None |
| RQ-TAG-002 | TLR 2.7 | Implemented and tested | None | None | None |
| RQ-TAG-003 | TLR 2.7 | Implemented and tested | None | None | None |
| RQ-TAG-004 | TLR 2.7 | v1 "Implemented (FK ON DELETE CASCADE)" -- WRONG per STATUS v2 correction (ISS-007: foreign keys never enabled); fixed in v2.0 | Added in v1.1 (log #10) | STATUS v1 row vs ISS-007 | None |
| RQ-TAG-005 | TLR 4.7 | Implemented and tested | New v2.0 | None | None |
| RQ-TAG-006 | TLR 4.7 | Implemented and tested | New v2.0 | None | None |

## DET

| ID | Source used | Status | Amendments | Contradictions | Gaps |
|---|---|---|---|---|---|
| RQ-DET-001 | TLR 4.5 | Implemented and tested | New v2.0 | None | None |
| RQ-DET-002 | TLR 4.5 | Implemented and tested ("form entry point added in review fixes") | New v2.0 | Status note shows the item-form entry point was missing at first delivery | None |
| RQ-DET-003 | TLR 4.5 | Implemented and tested (opener faked in tests) | New v2.0 | None | Real OS opening never exercised by tests |
| RQ-DET-004 | TLR 4.5 [v2.1] | Implemented and tested (ADR-024) | New v2.1 | None | 600 px literal replaced by existing token `AppBreakpoints.compactActions` (lib/core/constants/app_breakpoints.dart); value kept in criteria. Token lives outside the theme file (not in AppPalette/AppShape) |
| RQ-DET-005 | TLR 4.5 [v2.1] | Implemented and tested | New v2.1 | None | 40 % / 360 px / 800 px kept as raw values: only private constants `_Layout.maxPhotoHeightFraction` / `_Layout.maxPhotoHeight` in item_detail_pane.dart, no design-system token exists |

## DOS

| ID | Source used | Status | Amendments | Contradictions | Gaps |
|---|---|---|---|---|---|
| RQ-DOS-001 | TLR 5.1 | Implemented and tested (ADR-025) | New v3.0 | None | None |
| RQ-DOS-002 | TLR 5.1 | Implemented and tested | New v3.0 | "owner's first name" vs RQ-SET-002 which stores only a full name: first-name derivation (first word, dossier_header.dart) not specified | "D-68" rewritten DEC-NFR-018 (G4) |
| RQ-DOS-003 | TLR 5.1 | Implemented and tested | New v3.0 | Opens the EDIT screen whereas RQ-OBJ-009 (v2.0) makes the detail view the entry point -- intentional per TLR wording, recorded | None |
| RQ-DOS-004 | TLR 5.1 | Implemented and tested | New v3.0 | See RQ-OBJ-020 window | "Closest to today" = absolute distance (code: dossier.dart), tie-break not specified |

## Index check
52 RQ IDs of these trigrams are cited in lib/ + test/; all 52 defined once in the new FTR files. Only duplicates reported by agnos-index: new FTR vs legacy top-level-requirements-ai-reviewed.md.


Abbreviations of the five legacy documents (agnos-process/1.requirements/):
- **MAIN** = top-level-requirements-ai-reviewed.md v3.0 (wording used for every RQ: latest reviewed wording)
- **DRAFT** = top-level-requirements.draft.md (French draft, v1 only)
- **STAT** = top-level-requirements-ai-reviewed-implementation-status.md (Appendix B v1 table, v2.0 table, Appendix C issues)
- **FEAT** = features-v2.md
- **AUDIT** = functional-analysis-v1.fr.md (v1 audit, French)

Legacy ADR -> AGNOS ADR used for Dependencies: 001 NFR-001, 002 NFR-002, 003 DAT-001, 009 MED-001, 011 EXP-001,
012 EXP-002, 013 NFR-003, 015 DAT-003, 016 NFR-004, 017 DAT-004, 019 MED-002, 020 BCK-001, 021 SEC-001,
022 SCR-002, 023 EXP-003, 025 DOS-001 (MIGRATION-MAP.md). No legacy document gives a priority or Gherkin criteria
for these RQs: every Priority was set to Must and every acceptance criterion was derived from the statement.

## Requirement table

| ID | Source used | Implementation status (STAT) | Amendments (v1 -> v2/v3) | Contradictions between documents | Gaps |
|---|---|---|---|---|---|
| RQ-MED-001 | MAIN §2.4; DRAFT §2.4 | Implemented and tested, ADR-009, 2026-03-29 | None (DRAFT -> v1.1 translation only) | STAT says "Implemented and tested" on 2026-03-29, but Appendix C ISS-001 ("Main photo disappears after save and re-edit", fixed 2026-03-30) and ISS-002 ("thumbnail shows placeholder icon", fixed 2026-04-01) show it was not working at that date | Single-file picking in v1 (AUDIT §1.5 "un seul fichier à la fois"), extended by RQ-MED-008 |
| RQ-MED-002 | MAIN §2.4; MAIN App. A #7 | Implemented and tested, ADR-009 | Added by AI review v1.1 (not in DRAFT) | None | "Detected" mechanism unspecified in RQ (runtime check per DEC-NFR-004) |
| RQ-MED-003 | MAIN §2.4; DRAFT §2.4 | Implemented and tested, ADR-009 | DRAFT -> v1.1: default directory changed | DRAFT: documents follow "le processus identique aux photos" (photo process defaults to the user's image directory) vs MAIN: "defaulting to the OS-defined user documents directory". MAIN kept | Accepted file types not specified (AUDIT §1.5: "tous types") |
| RQ-MED-004 | MAIN §2.4; MAIN App. A #8 | Implemented and tested, ADR-009 | Added by AI review v1.1. Since v2 the stored file is deleted on save (RQ-MED-006) | None | RQ states the selection only, not the delete action nor a confirmation; gallery deletion behaviour lives in DEC-MED-006 only |
| RQ-MED-005 | MAIN §4.6; FEAT FEAT-05 | Implemented and tested, ADR-019, WP-A3 | New in v2.0 | STAT v1 marks RQ-OBJ-010 "Implemented and tested" while ISS-006 / AUDIT B3 state "Fichiers médias jamais supprimés du disque" | None |
| RQ-MED-006 | MAIN §4.6; FEAT FEAT-05 | Implemented and tested, ADR-019, WP-A6, WP-4 | New in v2.0 | None | ADR-019 D-88 also deletes unreferenced files at application start (crash recovery): behaviour not required by any RQ |
| RQ-MED-007 | MAIN §4.6; FEAT FEAT-05; AUDIT B12 | Implemented and tested, ADR-019, WP-A3 | New in v2.0 | MAIN "shall store it as a JPEG" vs ADR-019 PhotoProcessor: "If decoding fails (unsupported format) the original bytes are kept unchanged". MAIN kept; the fallback is undocumented at RQ level | Thumbnails (320 px, quality 80, ADR-019) have no RQ |
| RQ-MED-008 | MAIN §4.6; FEAT FEAT-15 | Implemented and tested, ADR-022, WP-4 | New in v2.0 | None | None |
| RQ-MED-009 | MAIN §4.6; FEAT FEAT-15 | Implemented and tested, ADR-022, WP-4 | New in v2.0 | None | Behaviour when the item has no main photo yet is not specified |
| RQ-MED-010 | MAIN §4.6; FEAT FEAT-10; AUDIT §3.4 | Implemented and tested, ADR-017, WP-4 | New in v2.0 (DRAFT listed "la facture d'achat" as a property; MAIN App. A #1 moved it under documents) | STAT cites ADR-017 only; ADR-022 and ADR-023 also cite it | Type labels localisation not stated (covered generally by RQ-LNG-001) |
| RQ-EXP-001 | MAIN §2.8; MAIN App. A #11 | Implemented and tested, ADR-011, 2026-03-30 | Added by AI review v1.1 (not in DRAFT). Content made precise in v2 by RQ-EXP-007/008 | AUDIT §1.7 (v1 behaviour): PDF generated immediately on export vs RQ-EXP-004 (v2) format choice first. Latest (RQ-EXP-004) applies | Export from the detail view (RQ-DET-001, one item) is not stated as a "selection"; scope accepted as a one-item selection |
| RQ-EXP-002 | MAIN §2.8 | Implemented and tested, ADR-011, ADR-012, 2026-03-31; corrected in v2.0 note | v2: "Save as" now RQ-EXP-006; ADR-022 removed the v1 export screen | STAT v1 "Implemented and tested" vs ISS-004 "ZIP Save as always failed on Android" (fixed 2026-12-13). Also AUDIT B13: "un nouvel export PDF est requis avant chaque ZIP" | "If not possible" in MAIN is ambiguous (dialog unavailable vs cancelled); FTR reads it as "dialog unavailable". Location dialog of RQ-EXP-002 and "Save as" of RQ-EXP-006 overlap; the v1 flow (location asked on generation) is no longer what ADR-022 D-104 implements (save location chosen after generation) |
| RQ-EXP-003 | MAIN §2.8 | Implemented and tested, ADR-011, 2026-03-31 | Partially restated by RQ-EXP-006 (Share action) | None | None |
| RQ-EXP-004 | MAIN §4.8; FEAT FEAT-18 | Implemented and tested, ADR-022, WP-6 | New in v2.0 | None | None |
| RQ-EXP-005 | MAIN §4.8; FEAT FEAT-18; AUDIT B5 | Implemented and tested, ADR-022, WP-A6, WP-6 | New in v2.0 | None (AUDIT B5 was "à confirmer") | De-duplication naming scheme not specified (code only) |
| RQ-EXP-006 | MAIN §4.8; FEAT FEAT-18 | Implemented and tested (OS dialogs faked), ADR-022, WP-6 | New in v2.0 | No ADR cites RQ-EXP-006 individually, only the range "RQ-EXP-004..006" in ADR-022 | Real OS save / share dialogs never exercised by tests (STAT) |
| RQ-EXP-007 | MAIN §4.8; FEAT FEAT-19 | Implemented and tested, ADR-023, WP-6 | New in v2.0 | None | Value rule used in totals (replacement ?? purchase) is DEC-NFR-018, not in the RQ (RQ asks totals of both amounts separately) |
| RQ-EXP-008 | MAIN §4.8; FEAT FEAT-19; AUDIT B15 | Implemented and tested, ADR-023, WP-6 | New in v2.0 | None | None |
| RQ-BCK-001 | MAIN §4.9; FEAT FEAT-12 | Implemented and tested, ADR-020, WP-7 | New in v2.0 | MAIN "all items, tags, custom properties, settings and media" vs ADR-020 D-91: settings "except appLockEnabled, which is device-specific"; thumbnails also excluded (regenerated). MAIN kept | Key derivation parameters (PBKDF2) only in ADR-020 |
| RQ-BCK-002 | MAIN §4.9; FEAT FEAT-12 | Implemented and tested, ADR-020, WP-7, review fixes | New in v2.0 | None | Restore crash-safety defects (REV-D) were found after first delivery; no RQ states crash safety (only RQ-BCK-003 failure cases) |
| RQ-BCK-003 | MAIN §4.9; FEAT FEAT-12 | Implemented and tested, ADR-020, WP-7 | New in v2.0 | None | None |
| RQ-BCK-004 | MAIN §4.9; FEAT FEAT-12 | Implemented and tested, ADR-020, WP-7, WP-3 | New in v2.0 | MAIN wording "contains at least one item and no backup has been created, or the last backup is older than 30 days" has ambiguous precedence; ADR-020 D-95 implements `itemCount > 0 && (lastBackupAt == null \|\| > 30 days)`. FTR uses the D-95 reading | ADR-020 D-95 makes the banner "dismissible for the session": not in the RQ |
| RQ-SEC-001 | MAIN §3.3 + [v2.0 amendment]; MAIN App. A #12, #16 | v1: Implemented and tested, ADR-003; v2 amended: Implemented and tested, ADR-021, WP-8 | v2.0: "unless the user has enabled the optional app lock (RQ-SEC-005)" | v1.1 "No authentication screen shall be required at launch" vs v2.0 amendment and AUDIT §3.15 (lock "écartée par RQ-SEC-001, à réévaluer"). Amended wording kept. DRAFT has no key requirement (only "cryptée par défaut") | RQ does not say what the key encrypts; ADR-003 uses it for the database, ADR-019 D-86 adds a separate media key. STAT cites only ADR-003 while ADR-001/002/020/021 also cite it |
| RQ-SEC-002 | MAIN §4.1; FEAT FEAT-01; AUDIT B4 | Implemented and tested, ADR-017, WP-A4 | New in v2.0 | Conflicts with RQ-DAT-001 "all application data in a local SQLite3 database": media are files outside the database. Both kept | AUDIT B4 location problem was "à confirmer" |
| RQ-SEC-003 | MAIN §4.9; FEAT FEAT-11; AUDIT B4 | Implemented and tested, ADR-019, WP-A3 | New in v2.0 | None | Encryption of thumbnails not stated |
| RQ-SEC-004 | MAIN §4.9; FEAT FEAT-11 | Implemented and tested, ADR-019, WP-A3 | New in v2.0 | None | AUDIT B4 also flags generated PDF files stored in clear; RQ covers decrypted media copies only (ADR-023 writes reports to the same temp directory) |
| RQ-SEC-005 | MAIN §4.9; FEAT FEAT-13 | Implemented and tested (real biometric prompt not exercised), ADR-021, WP-8 | New in v2.0; amends RQ-SEC-001 | Contradicts v1.1 RQ-SEC-001 (no launch authentication); resolved by the v2.0 amendment | ADR-021 D-99 (authentication required to enable the lock) and D-97 (stay locked on failure / cancel) are not in the RQ. Placed in "Functional Requirements" while SEC-001..004 are non-functional |
| RQ-DAT-001 | MAIN §3.2; DRAFT §3 item 2 | Implemented and tested, ADR-003, 2026-03-25 | None | STAT description adds a technology choice ("via Drift ORM") absent from MAIN. Conflict with RQ-SEC-002 / RQ-MED-007 (media stored as files) | NFR Type not recorded in legacy: Portability chosen (assumption) |
| RQ-DAT-002 | MAIN §3.2; DRAFT §3 item 2 | Implemented and tested, ADR-003, 2026-03-25 | None | STAT "Implemented and tested" on 2026-03-25 vs ISS-003 Android startup crash (libsqlcipher.so missing), fixed 2026-04-01 | "By default" implies an opt-out that no document defines |

## Cross-document observations
- No RQ ID of these trigrams cited in lib/ or test/ is undefined: MED-001..010, EXP-001..008, BCK-001..004,
  SEC-001..005, DAT-001..002 are all cited in code and all defined in the FTR files.
- FEAT lists FEAT-19 after FEAT-21 in its table (ordering only).
- Design system: no dedicated design-system RQ/ADR exists; UI RQs cite RQ-NFR-002, RQ-NFR-006, ADR-NFR-003 and
  DEC-DOS-004 (AppPalette / AppShape in lib/core/theme/app_theme.dart). None of these RQs contains a raw visual
  literal (pixel values 2560 / 1600 are image-processing limits, not UI metrics).


Sources: MAIN = top-level-requirements-ai-reviewed.md v3.0; DRAFT = top-level-requirements.draft.md (French v1 draft);
STATUS = top-level-requirements-ai-reviewed-implementation-status.md; FV2 = features-v2.md; FA = functional-analysis-v1.fr.md.
Code citations (grep lib/ + test/): every one of the 12 IDs below is cited in code, and every one is now defined in a FTR file.
No legacy document gives a MoSCoW priority or Gherkin criteria for these 12 RQs: all set to Must, all Gherkin derived from the statement.

| ID | Source document + section | Implementation status (STATUS) | Amendments v1 -> v2/v3 | Contradictions between documents (both sides quoted) | Gaps |
|---|---|---|---|---|---|
| RQ-SET-001 | MAIN 4.2; FV2 FEAT-03 (lot B) | "Implemented and tested", ADR-022, WP-1 | New in v2.0 (FA: "pas d'écran de réglages") | None between requirement documents | Code: ADR-022 route table says `/settings` "hosts lock and backup entries" -- these entries are not listed in RQ-SET-002 |
| RQ-SET-002 | MAIN 4.2; FV2 FEAT-03, section 4 (single currency) | "Implemented and tested", ADR-017, ADR-018, WP-1 | New in v2.0 | None in requirement docs. Precision only in ADR-016 D-67: "Changing the setting relabels amounts, it does not convert them" -- not in the RQ text | (1) Settings store D-79 also holds `appLockEnabled`, `lastBackupAt`, `sortOption`, `listLayout`: the app-lock toggle (ADR-021 cites RQ-SET-002) has no settings-screen requirement of its own. (2) Relabel-not-convert behavior of currency change is not a requirement. (3) No maximum length / format for owner free-text fields |
| RQ-SET-003 | MAIN 4.1; FV2 FEAT-01 (lot A) | "Implemented and tested", ADR-017, WP-A2 | New in v2.0 | None | Category not stated by legacy (in "Data Foundation"); classified Functional |
| RQ-LNG-001 | MAIN 4.2; FV2 FEAT-02 (lot A); FA section 3 item 10 | "Implemented and tested", ADR-018, WP-A5 | New in v2.0 | None | "Entire user interface" has no measurable check recorded (no test enumerating untranslated strings found in STATUS) |
| RQ-LNG-002 | MAIN 4.2; FV2 FEAT-02 | "Implemented, tested indirectly", ADR-018, WP-A5 | New in v2.0 | None | Only RQ of the scope not "Implemented and tested": no direct test recorded. Exact formats (date pattern, currency symbol position) not specified |
| RQ-ABT-001 | MAIN 2.9; FA section 1 ("showAboutDialog standard : nom, version, licence, auteur, mention IA") | Appendix B "Implemented and tested", ADR-014, 2026-03-31 | No v2 amendment. Entry point moved from AppBar info button (D-64) to overflow menu (ADR-022 D-102) | MAIN: "displaying the application name, package identifier, version number, author name, and licence" vs STATUS: "About dialog with app name, version, author, licence, and AI-generation attribution" and FA: "nom, version, licence, auteur, mention IA" -- package identifier missing from both | Code: `home_overflow_menu.dart` `showAboutDialog` passes name, version, legalese (licence + author) and attribution, but NOT `AppConstants.packageId` -> package identifier not displayed; STATUS "Implemented and tested" is not accurate for that element. Test group still named "info button" (D-64) although the entry is in the overflow menu |
| RQ-NFR-001 | MAIN 3.1; DRAFT section 3 item 1 ("implémentée en flutter, en visant en priorité les plateformes windows et android"); FV2 section 4 (iOS/macOS/Linux out of scope) | Appendix B "Implemented and tested", ADR-002, 2026-03-25; ISS-003 Android crash fixed (ADR-015) | None | None (DRAFT and MAIN agree) | No measurable threshold in the requirement; minimum OS versions only in ADR-002 D-10. No measurement method recorded |
| RQ-NFR-002 | MAIN 3.4 | Appendix B "Implemented and tested", ADR-013, 2026-03-31 | Not amended in text, but superseded in practice by RQ-NFR-006 (v3.0) | Requirement-level: RQ-NFR-002 and RQ-NFR-006 are compatible (M3, light/dark). Decision-level conflict: ADR-013 D-58 "seed color shall be a deep professional blue-grey (`Color(0xFF1A5276`)" / D-59 "Roboto ... without additional font files" / D-60 "Rounded corners (12dp)" vs ADR-025 D-118 "`ColorScheme.fromSeed(seedColor: sage)` ... Manrope 400-800 bundled ... cards radius 20". ADR-013 status still "Proposed" while STATUS says implemented. `lib/main.dart` comment "D-58: Professional blue-grey seed color" sits on `buildLightTheme()` which uses the sage seed | No quantified threshold ("professional-grade", "cohesive", "thoughtful" are subjective). ADR-NFR-003 should be marked superseded (partly) by ADR-DOS-001 -- decision for ADR converters / lead |
| RQ-NFR-003 | MAIN 4.10; FV2 FEAT-17 (lot E); FA "Desktop (Windows) ... pas de mise en page adaptative" | "Implemented and tested", ADR-022, WP-3 | New in v2.0 | None | Requirement says nothing below 840 px; behavior (push detail route) only in D-101 |
| RQ-NFR-004 | MAIN 4.10; FV2 FEAT-17 | "Implemented and tested", ADR-022, WP-3 | New in v2.0 | MAIN: "On Windows" vs code `app_shortcuts.dart`: "(Windows / hardware keyboard)" -- shortcuts active on any platform with a hardware keyboard (wider than required, not contradictory) | "On Windows" is not an EARS trigger; rewritten as WHILE state |
| RQ-NFR-005 | MAIN 4.1; FV2 FEAT-01 (lot A) | "Implemented and tested", ADR-017, WP-A2, WP-A4; REV-D defects fixed (legacy migration ordering) | New in v2.0 | None | Requirement says "previous schema version"; only v1 -> v2 exists and is tested (D-76) |
| RQ-NFR-006 | MAIN 5.3; FV2 FEAT-21 (lot G) | "Implemented and tested", ADR-025, WP-10 | New in v3.0 | MAIN: "cards with 20 to 24 logical pixels corner radius" vs code `AppConstants.cardBorderRadius = 8.0` used by `photos_section.dart` for the photo tiles of the form (not `Card` widgets): a second "card radius" constant at 8, outside 20-24 -- naming/value inconsistency to confirm. D-118 also sets controls radius 16 (not in RQ, no conflict) | Test asserts contrast of palette pairs, not of every text actually rendered; "soft elevation" not quantified in the RQ (D-118: elevation 1 light, 0 + outline dark). No design-system RQ/ADR exists to depend on (MANDATORY DESIGN SYSTEM) |

## Cross-document notes
- FV2 lists FEAT-19 after FEAT-21 (ordering only).
- DRAFT has no SET, LNG, ABT or theme requirement; only RQ-NFR-001 has a draft origin.
- MAIN Appendix A row 17 "48 new requirements" in section 4 -- not recounted here (outside my trigrams).


## Resolutions (PLAN-MIG-002, RQ-MIG-008)

Precedence applied: v3 requirements > v2 requirements > current code > v1 requirements (RQ-MIG-008).

| RQ | Contradiction | Resolution | Task |
|---|---|---|---|
| RQ-OBJ-001, RQ-OBJ-003 | DRAFT collection model vs typed fields / separate custom collection | TLR wording kept (later version) | TASK-MIG-012 |
| RQ-OBJ-009 | v1 "tap -> edit" vs v2 "tap -> detail" | v2 wording already retained; EARS type Complex | TASK-MIG-012, TASK-MIG-017 |
| RQ-OBJ-020 / RQ-DOS-004 | Different warranty windows | No conflict (different purposes); both kept | TASK-MIG-012 |
| RQ-SCR-001 | v1 list only vs v2 grid (RQ-SCR-008, RQ-SCR-012) | Amended: list or grid, list row content as coded | TASK-MIG-012 |
| RQ-SCR-002 | v1 "any property" vs v2 "custom properties not sortable" | v2 wording already retained | TASK-MIG-012 |
| RQ-SCR-004 | v1 "all properties" vs code fields | Amended to the coded fields (code > v1) | TASK-MIG-012 |
| RQ-SCR-010 / RQ-SCR-012 | v2.1 card content vs v3 photo-first card | Amended: content as defined by RQ-SCR-012 (v3) | TASK-MIG-012 |
| RQ-SEL-003 / RQ-SEL-004 | v1 "all matching items" vs v2 "displayed items, added" | Amended: all, tag, category or room among displayed items | TASK-MIG-012 |
| RQ-DOS-003 / RQ-OBJ-009 | Edit screen vs detail view entry point | v3 edit screen kept | TASK-MIG-012 |
| RQ-DOS-002 / RQ-SET-002 | First name vs full name | First name = first word of the full name (code) | TASK-MIG-015 |
| RQ-EXP-002 / RQ-EXP-006 | v1 location dialog and fallback vs v2 Save as | Amended: location through Save as; fallback removed (not coded) | TASK-MIG-013 |
| RQ-EXP-001 / RQ-EXP-004 | v1 immediate PDF vs v2 format choice | v2 RQ-EXP-004 applies; no change | TASK-MIG-013 |
| RQ-DAT-001 / RQ-SEC-002 | All data in SQLite vs media files outside | Amended: records in SQLite, media files outside (code > v1) | TASK-MIG-013 |
| RQ-ABT-001 | Package identifier required vs not displayed | Amended: package identifier removed (code > v1) | TASK-MIG-013 |
| RQ-NFR-004 | "On Windows" vs any hardware keyboard | Amended: any physical keyboard (stakeholder exception) | TASK-MIG-013 |
| RQ-SEC-001 / RQ-SEC-005 | v1 no launch authentication vs v2 app lock | v2 amended wording already retained | TASK-MIG-013 |
| RQ-BCK-001 | Backup of all settings vs code excluding the app lock setting | Amended: app lock setting excluded, device-specific (stakeholder answer, ADR-BCK-001) | TASK-MIG-013, TASK-MIG-020 |
| RQ-MED-007 | Always JPEG vs code keeping undecodable originals | v2 RQ kept; code fixed: undecodable photo import rejected (stakeholder answer, DEC-MED-007 amended) | TASK-MIG-013, TASK-MIG-021 |
| RQ-NFR-006 | Card radius 20-24 vs `cardBorderRadius = 8` on form photo tiles | v3 RQ kept; tiles confirmed non-card (stakeholder answer), constant renamed `photoTileRadius` | TASK-MIG-013, TASK-MIG-022 |
| RQ-NFR-002 / RQ-NFR-006 | ADR-NFR-003 theme decisions vs ADR-DOS-001 | Requirements compatible; decision-level conflict still open (design-system work) | TASK-MIG-016 |

New RQs written from the code (RQ-MIG-008 rule 3): RQ-MED-011, RQ-MED-012, RQ-BCK-005, RQ-BCK-006, RQ-SEC-006,
RQ-SEC-007, RQ-SET-004, RQ-DET-006 (TASK-MIG-014). Parameters made explicit: RQ-SCR-011, RQ-OBJ-018, RQ-OBJ-019,
RQ-EXP-005, RQ-DOS-002 (TASK-MIG-015). Specified from the code in PLAN-MIG-008 (RQ-MIG-008 rule 3): RQ-DOS-004
tie-break = first item of the active sort order (TASK-MIG-039), RQ-LNG-002 exact formats with a direct test
(TASK-MIG-040), RQ-SET-002 owner fields without length limit, blank = not provided (TASK-MIG-041), RQ-MED-003 any
file type, several files (TASK-MIG-042). Open, not verifiable in the container: `pickDocuments` passes no initial
directory to the file picker, so the "user documents directory" of RQ-MED-003 relies on the OS default dialog
location; to check on Windows and Android.
