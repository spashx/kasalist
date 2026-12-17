# AGNOS migration map

Legacy identifier -> AGNOS identifier (RQ-MIG-001, TASK-MIG-002).
Requirement IDs `RQ-<TRI>-<NNN>` already conform and are kept unchanged.
Legacy titles are quoted as found; AGNOS titles of DEC are set in the converted ADR files.
Legacy documents are archived unchanged under `agnos-process/_legacy/` (RQ-MIG-006).

## Decision records

| Legacy ADR | Legacy file | AGNOS ADR | AGNOS title |
|---|---|---|---|
| ADR-001 | `ADR-001-requirements-baseline.md` | ADR-NFR-001 | Product scope baseline |
| ADR-002 | `ADR-002-flutter-application-scaffold.md` | ADR-NFR-002 | Application scaffold |
| ADR-003 | `ADR-003-data-layer-drift-sqlcipher.md` | ADR-DAT-001 | Encrypted local persistence |
| ADR-004 | `ADR-004-repository-implementation.md` | ADR-DAT-002 | Repository layer structure |
| ADR-005 | `ADR-005-item-creation-ui.md` | ADR-OBJ-001 | Item creation interface |
| ADR-006 | `ADR-006-item-edit-screen.md` | ADR-OBJ-002 | Item edit interface |
| ADR-007 | `ADR-007-multi-selection-and-deletion-ui.md` | ADR-SEL-001 | Multi-selection interface |
| ADR-008 | `ADR-008-text-search-bar.md` | ADR-SCR-001 | Text search |
| ADR-009 | `ADR-009-media-picker-and-gallery-ui.md` | ADR-MED-001 | Media acquisition interface |
| ADR-010 | `ADR-010-tag-management-ui.md` | ADR-TAG-001 | Tag administration interface |
| ADR-011 | `ADR-011-export-and-share.md` | ADR-EXP-001 | Export pipeline |
| ADR-012 | `ADR-012-zip-save-location-dialog.md` | ADR-EXP-002 | Archive save location |
| ADR-013 | `ADR-013-professional-ui-theme.md` | ADR-NFR-003 | Visual theme |
| ADR-014 | `ADR-014-about-dialog.md` | ADR-ABT-001 | Application information display |
| ADR-015 | `ADR-015-android-sqlcipher-library-workaround.md` | ADR-DAT-003 | Android SQLCipher library loading |
| ADR-016 | `ADR-016-requirements-baseline-v2.md` | ADR-NFR-004 | Product scope baseline revision |
| ADR-017 | `ADR-017-data-foundation-v2-schema-settings-storage.md` | ADR-DAT-004 | Persistent data foundation |
| ADR-018 | `ADR-018-internationalisation-fr-en.md` | ADR-LNG-001 | Interface localisation |
| ADR-019 | `ADR-019-media-storage-pipeline-encryption-lifecycle.md` | ADR-MED-002 | Media storage pipeline |
| ADR-020 | `ADR-020-encrypted-backup-restore.md` | ADR-BCK-001 | Portable inventory backup |
| ADR-021 | `ADR-021-optional-app-lock.md` | ADR-SEC-001 | Application access lock |
| ADR-022 | `ADR-022-ux-v2-navigation-detail-home-form-export.md` | ADR-SCR-002 | Application screen structure |
| ADR-023 | `ADR-023-insurance-pdf-report-v2.md` | ADR-EXP-003 | Insurance report generation |
| ADR-024 | `ADR-024-ui-review-fixes.md` | ADR-DET-001 | Narrow-width layout adaptation |
| ADR-025 | `ADR-025-design-v3-dossier-dashboard.md` | ADR-DOS-001 | Dossier completeness presentation |

## Decisions

DEC trigram = trigram of the ADR holding it. `D-15-1` is the single decision of legacy ADR-015.

| Legacy D | Legacy ADR | AGNOS DEC | AGNOS ADR | Legacy title |
|---|---|---|---|---|
| D-01 | ADR-001 | DEC-NFR-001 | ADR-NFR-001 | Encryption strategy -- transparent OS-keystore key (RQ-SEC-001) |
| D-02 | ADR-001 | DEC-NFR-002 | ADR-NFR-001 | Custom item properties are per-item, not global (RQ-OBJ-003) |
| D-03 | ADR-001 | DEC-NFR-003 | ADR-NFR-001 | Export and sharing capability added (RQ-EXP-001/002/003) |
| D-04 | ADR-001 | DEC-NFR-004 | ADR-NFR-001 | Camera availability handled at runtime (RQ-MED-002) |
| D-05 | ADR-001 | DEC-NFR-005 | ADR-NFR-001 | Tag deletion cascade -- silent removal after confirmation (RQ-TAG-004) |
| D-06 | ADR-002 | DEC-NFR-006 | ADR-NFR-002 | Flutter stable channel, latest 3.x (RQ-NFR-001) |
| D-07 | ADR-002 | DEC-NFR-007 | ADR-NFR-002 | Riverpod for state management and dependency injection (RQ-NFR-001) |
| D-08 | ADR-002 | DEC-NFR-008 | ADR-NFR-002 | go_router for navigation (RQ-NFR-001) |
| D-09 | ADR-002 | DEC-NFR-009 | ADR-NFR-002 | Clean Architecture -- three-layer project structure (RQ-NFR-001) |
| D-10 | ADR-002 | DEC-NFR-010 | ADR-NFR-002 | Minimum OS targets -- Android 8.0 (API 26) / Windows 10 (RQ-NFR-001) |
| D-11 | ADR-002 | DEC-NFR-011 | ADR-NFR-002 | Application identity (RQ-NFR-001) |
| D-12 | ADR-003 | DEC-DAT-001 | ADR-DAT-001 | Drift as the SQLite ORM (RQ-DAT-001) |
| D-13 | ADR-003 | DEC-DAT-002 | ADR-DAT-001 | SQLCipher for transparent database encryption (RQ-DAT-002) |
| D-14 | ADR-003 | DEC-DAT-003 | ADR-DAT-001 | flutter_secure_storage for OS keystore abstraction (RQ-SEC-001) |
| D-15 | ADR-003 | DEC-DAT-004 | ADR-DAT-001 | Database initialisation order in main() (RQ-DAT-001 / RQ-SEC-001) |
| D-16 | ADR-004 | DEC-DAT-005 | ADR-DAT-002 | Three Drift DAOs, one per aggregate responsibility (RQ-OBJ-001) |
| D-17 | ADR-004 | DEC-DAT-006 | ADR-DAT-002 | @DataClassName annotation to prevent row/entity name collisions (RQ-OBJ-001) |
| D-18 | ADR-004 | DEC-DAT-007 | ADR-DAT-002 | Static mapper classes as the boundary between data and domain (RQ-OBJ-001) |
| D-19 | ADR-004 | DEC-DAT-008 | ADR-DAT-002 | ItemValidator in the domain layer for RQ-OBJ-004 |
| D-20 | ADR-005 | DEC-OBJ-001 | ADR-OBJ-001 | SortOption domain value object for RQ-OBJ-007 / RQ-SCR-002/003 |
| D-21 | ADR-005 | DEC-OBJ-002 | ADR-OBJ-001 | ItemListNotifier -- Riverpod AsyncNotifier for the home item list |
| D-22 | ADR-005 | DEC-OBJ-003 | ADR-OBJ-001 | ItemFormController -- Riverpod Notifier for draft item state |
| D-23 | ADR-005 | DEC-OBJ-004 | ADR-OBJ-001 | TagPicker inline widget for RQ-OBJ-008 |
| D-24 | ADR-006 | DEC-OBJ-005 | ADR-OBJ-002 | Promote ItemFormController to AsyncNotifier family |
| D-25 | ADR-006 | DEC-OBJ-006 | ADR-OBJ-002 | ItemFormState.fromItem factory and createdAt preservation |
| D-26 | ADR-006 | DEC-OBJ-007 | ADR-OBJ-002 | Unified ItemFormScreen for create and edit |
| D-27 | ADR-006 | DEC-OBJ-008 | ADR-OBJ-002 | GoRouter itemEdit route registration |
| D-28 | ADR-007 | DEC-SEL-001 | ADR-SEL-001 | SelectionNotifier -- dedicated Riverpod Notifier for selection state (RQ-SEL-001 / RQ-SEL- |
| D-29 | ADR-007 | DEC-SEL-002 | ADR-SEL-001 | AppBar transforms during selection mode (RQ-SEL-002 / RQ-OBJ-011) |
| D-30 | ADR-007 | DEC-SEL-003 | ADR-SEL-001 | Deletion confirmation dialog with item count (RQ-OBJ-011) |
| D-31 | ADR-007 | DEC-SEL-004 | ADR-SEL-001 | Filter-select mechanism for batch selection by criteria (RQ-SEL-003) |
| D-32 | ADR-008 | DEC-SCR-001 | ADR-SCR-001 | SearchNotifier -- dedicated Riverpod Notifier for search query state (RQ-SCR-004) |
| D-33 | ADR-008 | DEC-SCR-002 | ADR-SCR-001 | Search bar UI placement and interaction (RQ-SCR-004) |
| D-34 | ADR-008 | DEC-SCR-003 | ADR-SCR-001 | Client-side item filtering with tag name resolution (RQ-SCR-004) |
| D-35 | ADR-009 | DEC-MED-001 | ADR-MED-001 | Add image_picker and file_picker dependencies (RQ-MED-001 / RQ-MED-003) |
| D-36 | ADR-009 | DEC-MED-002 | ADR-MED-001 | MediaPickerService -- abstraction over image/file picking (RQ-MED-001 / RQ-MED-002 / RQ-ME |
| D-37 | ADR-009 | DEC-MED-003 | ADR-MED-001 | Photo source action sheet with camera detection (RQ-MED-001 / RQ-MED-002) |
| D-38 | ADR-009 | DEC-MED-004 | ADR-MED-001 | Replace _MainPhotoSection stub with real picker (RQ-MED-001) |
| D-39 | ADR-009 | DEC-MED-005 | ADR-MED-001 | Media gallery grid with add buttons (RQ-MED-001 / RQ-MED-003) |
| D-40 | ADR-009 | DEC-MED-006 | ADR-MED-001 | Gallery edit mode with checkboxes for batch deletion (RQ-MED-004) |
| D-41 | ADR-010 | DEC-TAG-001 | ADR-TAG-001 | TagManagementNotifier -- Riverpod AsyncNotifier for mutations (RQ-TAG-002) |
| D-42 | ADR-010 | DEC-TAG-002 | ADR-TAG-001 | Wire AppRoutes.tagManagement into GoRouter (RQ-TAG-001) |
| D-43 | ADR-010 | DEC-TAG-003 | ADR-TAG-001 | Navigation entry point -- AppBar icon in HomeScreen (RQ-TAG-001) |
| D-44 | ADR-010 | DEC-TAG-004 | ADR-TAG-001 | TagManagementScreen -- layout and reactive list (RQ-TAG-001 / RQ-TAG-002) |
| D-45 | ADR-010 | DEC-TAG-005 | ADR-TAG-001 | TagEditDialog -- modal dialog for create and rename (RQ-TAG-002 / RQ-TAG-003) |
| D-46 | ADR-010 | DEC-TAG-006 | ADR-TAG-001 | TagDeleteConfirmationDialog -- deletion with item count (RQ-TAG-003 / RQ-TAG-004) |
| D-47 | ADR-011 | DEC-EXP-001 | ADR-EXP-001 | Dependencies -- pdf, archive, share_plus (RQ-EXP-001 / RQ-EXP-002 / RQ-EXP-003) |
| D-48 | ADR-011 | DEC-EXP-002 | ADR-EXP-001 | PdfExportService -- domain-level interface + data-layer implementation (RQ-EXP-001) |
| D-49 | ADR-011 | DEC-EXP-003 | ADR-EXP-001 | pdfExportServiceProvider -- Riverpod provider (RQ-EXP-001) |
| D-50 | ADR-011 | DEC-EXP-004 | ADR-EXP-001 | ExportNotifier -- AsyncNotifier for export operations (RQ-EXP-001 / RQ-EXP-002) |
| D-51 | ADR-011 | DEC-EXP-005 | ADR-EXP-001 | Export entry point -- icon in selection-mode AppBar (RQ-EXP-001) |
| D-52 | ADR-011 | DEC-EXP-006 | ADR-EXP-001 | ExportScreen -- progress and result screen (RQ-EXP-001, future: RQ-EXP-002 / RQ-EXP-003) |
| D-53 | ADR-012 | DEC-EXP-007 | ADR-EXP-002 | SaveLocationService -- domain interface for user-driven save-path selection (RQ-EXP-002) |
| D-54 | ADR-012 | DEC-EXP-008 | ADR-EXP-002 | SaveLocationServiceImpl -- file_picker primary, path_provider fallback (RQ-EXP-002) |
| D-55 | ADR-012 | DEC-EXP-009 | ADR-EXP-002 | ZipExportService interface -- explicit targetPath parameter (RQ-EXP-002) |
| D-56 | ADR-012 | DEC-EXP-010 | ADR-EXP-002 | ExportNotifier.exportZip() -- orchestrate dialog -> fallback -> write (RQ-EXP-002) |
| D-57 | ADR-012 | DEC-EXP-011 | ADR-EXP-002 | saveLocationServiceProvider -- Riverpod provider (RQ-EXP-002) |
| D-58 | ADR-013 | DEC-NFR-012 | ADR-NFR-003 | Native Material 3 implementation with professional blue-grey seed color (RQ-NFR-002) |
| D-59 | ADR-013 | DEC-NFR-013 | ADR-NFR-003 | Typography -- Roboto with Material 3 standard sizes (RQ-NFR-002) |
| D-60 | ADR-013 | DEC-NFR-014 | ADR-NFR-003 | Component styling -- Rounded corners and Material elevation (RQ-NFR-002) |
| D-61 | ADR-013 | DEC-NFR-015 | ADR-NFR-003 | Dark mode support via ThemeMode.system (RQ-NFR-002) |
| D-62 | ADR-014 | DEC-ABT-001 | ADR-ABT-001 | Use Flutter's built-in showAboutDialog() |
| D-63 | ADR-014 | DEC-ABT-002 | ADR-ABT-001 | Add package_info_plus for runtime metadata |
| D-64 | ADR-014 | DEC-ABT-003 | ADR-ABT-001 | Home screen AppBar info button as entry point |
| D-65 | ADR-014 | DEC-ABT-004 | ADR-ABT-001 | About dialog string constants |
| D-15-1 | ADR-015 | DEC-DAT-009 | ADR-DAT-003 | Pass open.overrideFor() as the isolateSetup callback of |
| D-66 | ADR-016 | DEC-NFR-016 | ADR-NFR-004 | Money is stored as an integer number of minor units (cents) in a domain value object Money |
| D-67 | ADR-016 | DEC-NFR-017 | ADR-NFR-004 | A single inventory-wide currency (setting, default EUR). Amounts carry no currency code. C |
| D-68 | ADR-016 | DEC-NFR-018 | ADR-NFR-004 | Item value = replacement value ?? purchase price ?? 0 for totals (RQ-SCR-006) and the repo |
| D-69 | ADR-016 | DEC-NFR-019 | ADR-NFR-004 | Items lacking the sort key are always placed last, whatever the direction; ties are broken |
| D-70 | ADR-016 | DEC-NFR-020 | ADR-NFR-004 | Duplicate copies media files (each file is re-encrypted under the new item's folder) and r |
| D-71 | ADR-016 | DEC-NFR-021 | ADR-NFR-004 | Document opening: Android uses the open_filex plugin (content URI through a FileProvider); |
| D-72 | ADR-016 | DEC-NFR-022 | ADR-NFR-004 | Model identifier header. The project rule "include the exact model name and version in eve |
| D-73 | ADR-016 | DEC-NFR-023 | ADR-NFR-004 | Error-recovery protocol. The rules file contains two thresholds ("one attempt then stop" a |
| D-74 | ADR-016 | DEC-NFR-024 | ADR-NFR-004 | Out-of-scope list of features-v2.md section 4 is part of this baseline (no cloud sync, no  |
| D-75 | ADR-016 | DEC-NFR-025 | ADR-NFR-004 | Version and traceability. App version becomes 2.0.0+2. Requirement status is tracked in ag |
| D-76 | ADR-017 | DEC-DAT-010 | ADR-DAT-004 | One schema migration v1 -> v2 |
| D-77 | ADR-017 | DEC-DAT-011 | ADR-DAT-004 | Media path becomes a relative storage key |
| D-78 | ADR-017 | DEC-DAT-012 | ADR-DAT-004 | Startup relocation of legacy files (RQ-SEC-002) |
| D-79 | ADR-017 | DEC-DAT-013 | ADR-DAT-004 | Settings store |
| D-80 | ADR-017 | DEC-DAT-014 | ADR-DAT-004 | Domain entity extension |
| D-81 | ADR-018 | DEC-LNG-001 | ADR-LNG-001 | Flutter gen-l10n with ARB files |
| D-82 | ADR-018 | DEC-LNG-002 | ADR-LNG-001 | _Strings classes are replaced by ARB keys |
| D-83 | ADR-018 | DEC-LNG-003 | ADR-LNG-001 | Domain returns codes, presentation translates |
| D-84 | ADR-018 | DEC-LNG-004 | ADR-LNG-001 | Locale resolution and formatting |
| D-85 | ADR-019 | DEC-MED-007 | ADR-MED-002 | A single MediaStore owns every media byte |
| D-86 | ADR-019 | DEC-MED-008 | ADR-MED-002 | Media encryption key |
| D-87 | ADR-019 | DEC-MED-009 | ADR-MED-002 | Image display goes through an ImageProvider |
| D-88 | ADR-019 | DEC-MED-010 | ADR-MED-002 | File lifecycle |
| D-89 | ADR-019 | DEC-MED-011 | ADR-MED-002 | Decrypted copies |
| D-90 | ADR-019 | DEC-MED-012 | ADR-MED-002 | Picker hints |
| D-91 | ADR-020 | DEC-BCK-001 | ADR-BCK-001 | Container format .flutinsbackup |
| D-92 | ADR-020 | DEC-BCK-002 | ADR-BCK-001 | Key derivation |
| D-93 | ADR-020 | DEC-BCK-003 | ADR-BCK-001 | Backup flow |
| D-94 | ADR-020 | DEC-BCK-004 | ADR-BCK-001 | Restore flow (all-or-nothing) |
| D-95 | ADR-020 | DEC-BCK-005 | ADR-BCK-001 | Reminder |
| D-96 | ADR-021 | DEC-SEC-001 | ADR-SEC-001 | local_auth behind a domain interface |
| D-97 | ADR-021 | DEC-SEC-002 | ADR-SEC-001 | Lock state machine |
| D-98 | ADR-021 | DEC-SEC-003 | ADR-SEC-001 | Lock screen overlay |
| D-99 | ADR-021 | DEC-SEC-004 | ADR-SEC-001 | Enabling the lock |
| D-100 | ADR-022 | DEC-SCR-004 | ADR-SCR-002 | Route map |
| D-101 | ADR-022 | DEC-SCR-005 | ADR-SCR-002 | Adaptive master-detail (RQ-NFR-003) |
| D-102 | ADR-022 | DEC-SCR-006 | ADR-SCR-002 | Main screen composition |
| D-103 | ADR-022 | DEC-SCR-007 | ADR-SCR-002 | Selection |
| D-104 | ADR-022 | DEC-SCR-008 | ADR-SCR-002 | Export flow v2 (RQ-EXP-004..006) |
| D-105 | ADR-022 | DEC-SCR-009 | ADR-SCR-002 | Detail view (RQ-DET-001..003, RQ-OBJ-016, RQ-OBJ-017) |
| D-106 | ADR-022 | DEC-SCR-010 | ADR-SCR-002 | Item form v2 (RQ-OBJ-012..015, RQ-OBJ-018..019, RQ-MED-008..010) |
| D-107 | ADR-022 | DEC-SCR-011 | ADR-SCR-002 | Desktop shortcuts (RQ-NFR-004) |
| D-108 | ADR-022 | DEC-SCR-012 | ADR-SCR-002 | Tags screen (RQ-TAG-005, RQ-TAG-006) |
| D-109 | ADR-023 | DEC-EXP-012 | ADR-EXP-003 | Structure |
| D-110 | ADR-023 | DEC-EXP-013 | ADR-EXP-003 | Fonts |
| D-111 | ADR-023 | DEC-EXP-014 | ADR-EXP-003 | Inputs |
| D-112 | ADR-024 | DEC-DET-001 | ADR-DET-001 | Detail app bar actions collapse by width. ItemDetailActions gets a compact mode used by It |
| D-113 | ADR-024 | DEC-DET-002 | ADR-DET-001 | Photo height cap. The main photo of _PhotoHeader is wrapped in ConstrainedBox(maxHeight: m |
| D-114 | ADR-024 | DEC-DET-003 | ADR-DET-001 | Per-row content-sized grid. A SliverGrid imposes one main-axis extent for every row, which |
| D-115 | ADR-025 | DEC-DOS-001 | ADR-DOS-001 | Dossier rules are pure domain functions |
| D-116 | ADR-025 | DEC-DOS-002 | ADR-DOS-001 | Dashboard as the list header |
| D-117 | ADR-025 | DEC-DOS-003 | ADR-DOS-001 | Photo-first grid card (direction B) |
| D-118 | ADR-025 | DEC-DOS-004 | ADR-DOS-001 | "Sérénité" theme |

## Features

One FTR file per functional trigram holds every `RQ-<TRI>-*` (user decision, session MIG).

| Trigram | AGNOS FTR |
|---|---|
| OBJ | FTR-OBJ-001 |
| SCR | FTR-SCR-001 |
| SEL | FTR-SEL-001 |
| TAG | FTR-TAG-001 |
| DET | FTR-DET-001 |
| DOS | FTR-DOS-001 |
| MED | FTR-MED-001 |
| EXP | FTR-EXP-001 |
| BCK | FTR-BCK-001 |
| SEC | FTR-SEC-001 |
| DAT | FTR-DAT-001 |
| SET | FTR-SET-001 |
| LNG | FTR-LNG-001 |
| ABT | FTR-ABT-001 |
| NFR | FTR-NFR-001 |

Legacy v2 features group requirements of several trigrams; each maps to the FTR files of its RQ trigrams.

| Legacy feature | Legacy title | Requirements | AGNOS FTR |
|---|---|---|---|
| FEAT-01 | Data foundation: schema v2 migration, private storage location, settings store | RQ-NFR-005, RQ-SEC-002, RQ-SET-003 | FTR-SEC-001, FTR-SET-001, FTR-NFR-001 |
| FEAT-02 | Internationalisation (French / English) | RQ-LNG-001, RQ-LNG-002 | FTR-LNG-001 |
| FEAT-03 | Settings screen | RQ-SET-001, RQ-SET-002 | FTR-SET-001 |
| FEAT-04 | Reliable sorting | RQ-SCR-002 (amended), RQ-SCR-005 | FTR-SCR-001 |
| FEAT-05 | Media file lifecycle and photo compression | RQ-MED-005, RQ-MED-006, RQ-MED-007 | FTR-MED-001 |
| FEAT-06 | Reliable item form | RQ-OBJ-012, RQ-OBJ-013, RQ-OBJ-014, RQ-OBJ-015 | FTR-OBJ-001 |
| FEAT-07 | Tag integrity | RQ-TAG-005, RQ-TAG-006 | FTR-TAG-001 |
| FEAT-08 | Selection consistency | RQ-SEL-004 | FTR-SEL-001 |
| FEAT-09 | Insurance data model (value, brand, room, condition, warranty, notes) | RQ-OBJ-001 (amended), RQ-OBJ-018, RQ-OBJ-019, RQ-OBJ-020 | FTR-OBJ-001 |
| FEAT-10 | Typed proof documents | RQ-MED-010 | FTR-MED-001 |
| FEAT-11 | Media encryption at rest | RQ-SEC-003, RQ-SEC-004 | FTR-SEC-001 |
| FEAT-12 | Encrypted backup and restore | RQ-BCK-001, RQ-BCK-002, RQ-BCK-003, RQ-BCK-004 | FTR-BCK-001 |
| FEAT-13 | Optional app lock | RQ-SEC-001 (amended), RQ-SEC-005 | FTR-SEC-001 |
| FEAT-14 | Item detail view, photo viewer, document opening | RQ-OBJ-009 (amended), RQ-DET-001, RQ-DET-002, RQ-DET-003, RQ-OBJ-016, RQ-OBJ-017 | FTR-OBJ-001, FTR-DET-001 |
| FEAT-15 | Richer media handling | RQ-MED-008, RQ-MED-009 | FTR-MED-001 |
| FEAT-16 | Main screen v2 (summary, filters, grid, empty state) | RQ-SCR-006, RQ-SCR-007, RQ-SCR-008, RQ-SCR-009 | FTR-SCR-001 |
| FEAT-17 | Desktop adaptation (master-detail, shortcuts, right-click) | RQ-NFR-003, RQ-NFR-004, RQ-SEL-005 | FTR-SEL-001, FTR-NFR-001 |
| FEAT-18 | Export flow v2 (format choice, save / share / open, Android fix) | RQ-EXP-004, RQ-EXP-005, RQ-EXP-006 | FTR-EXP-001 |
| FEAT-19 | Insurance-grade PDF report | RQ-EXP-007, RQ-EXP-008 | FTR-EXP-001 |
| FEAT-20 | UI review fixes (detail app bar, wide photo, grid card height) | RQ-DET-004, RQ-DET-005, RQ-SCR-010 | FTR-SCR-001, FTR-DET-001 |
| FEAT-21 | Design v3: dossier dashboard (proof figures, next action, warranty alert, rooms) + photo grid + Sérénité identity | RQ-DOS-001..004, RQ-SCR-011, RQ-SCR-012, RQ-NFR-006 | FTR-SCR-001, FTR-DOS-001, FTR-NFR-001 |

## Plans

v1 work had no plan file: one PLAN per implemented legacy ADR. v2 work packages come from legacy `PLAN-v2.md`.
TASK IDs are assigned in each PLAN file (TASK trigram = PLAN trigram).

| Legacy work | Legacy title | AGNOS PLAN |
|---|---|---|
| v1 / ADR-002 | Flutter scaffold | PLAN-NFR-001 |
| v1 / ADR-003 | Data layer | PLAN-DAT-001 |
| v1 / ADR-004 | Repositories | PLAN-DAT-002 |
| v1 / ADR-005 | Item creation UI | PLAN-OBJ-001 |
| v1 / ADR-006 | Item edit screen | PLAN-OBJ-002 |
| v1 / ADR-007 | Multi-selection and deletion | PLAN-SEL-001 |
| v1 / ADR-008 | Text search | PLAN-SCR-001 |
| v1 / ADR-009 | Media picker and gallery | PLAN-MED-001 |
| v1 / ADR-010 | Tag management | PLAN-TAG-001 |
| v1 / ADR-011 | Export and share | PLAN-EXP-001 |
| v1 / ADR-012 | ZIP save location | PLAN-EXP-002 |
| v1 / ADR-013 | UI theme | PLAN-NFR-002 |
| v1 / ADR-014 | About dialog | PLAN-ABT-001 |
| v1 / ADR-015 | Android SQLCipher workaround | PLAN-DAT-003 |
| WP-A1 | Domain v2 | PLAN-OBJ-003 |
| WP-A2 | Data v2 | PLAN-DAT-004 |
| WP-A3 | Media pipeline | PLAN-MED-002 |
| WP-A4 | Startup sequence | PLAN-SEC-001 |
| WP-A5 | i18n infrastructure | PLAN-LNG-001 |
| WP-A6 | Rewire v1 screens | PLAN-MED-003 |
| WP-1 | Settings screen | PLAN-SET-001 |
| WP-2 | Tags integrity | PLAN-TAG-002 |
| WP-3 | Main screen v2 | PLAN-SCR-002 |
| WP-4 | Item form v2 | PLAN-OBJ-004 |
| WP-5 | Detail view | PLAN-DET-001 |
| WP-6 | Export flow v2 | PLAN-EXP-003 |
| WP-7 | Encrypted backup | PLAN-BCK-001 |
| WP-8 | Optional app lock | PLAN-SEC-002 |
| WP-9 | UI review fixes | PLAN-DET-002 |
| WP-10 | Design v3 | PLAN-DOS-001 |
| WP-F | Release v2 | PLAN-NFR-003 |
