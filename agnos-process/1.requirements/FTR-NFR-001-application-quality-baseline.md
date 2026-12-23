# FTR-NFR-001: Application quality baseline

## Overview
Quality attributes that apply to the whole application: target platforms and implementation framework
(RQ-NFR-001), visual theme (RQ-NFR-002) and "Sérénité" visual identity (RQ-NFR-006), desktop adaptation by
an adaptive master-detail layout (RQ-NFR-003) and keyboard shortcuts (RQ-NFR-004, RQ-NFR-007), and preservation of the
user data across schema upgrades (RQ-NFR-005), and licence compatibility of the bundled libraries (RQ-NFR-010), and launcher icon
(RQ-NFR-011).
Legacy: top-level-requirements-ai-reviewed.md v3.0 sections 3.1, 3.4, 4.1, 4.10, 5.3; top-level-requirements.draft.md section 3 item 1; features-v2.md FEAT-01, FEAT-17, FEAT-21; top-level-requirements-ai-reviewed-implementation-status.md "Appendix B" and "v2.0 status".

## Stakeholders
- **Owner**: Project stakeholder
- **Consumers**: Application user on Windows and Android; every screen of the application; developers and AI agents maintaining the code base

---

## Functional Requirements

None

---

## Non-Functional Requirements

### RQ-NFR-001: Primary platform coverage
- **Category**: Non-Functional
- **NFR Type**: Portability
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL be implemented in Flutter and SHALL target Windows and Android as primary platforms.
- **Metric**: Primary platforms supported = Windows and Android (2 of 2), from one Flutter code base. No numeric threshold in the legacy requirement; the minimum OS versions (Android 8.0 / API 26, Windows 10) are set by DEC-NFR-010, not by the requirement.
- **Measurement Method**: Not recorded in legacy requirement documents. Recorded evidence: application built and run on both platforms (an Android startup defect was found and fixed on a device build) and the widget smoke test `test/widget_test.dart`.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the Flutter code base of the application
  - When it is built for Windows and for Android
  - Then both builds succeed and the application starts on each platform
- **Dependencies**: ADR-NFR-001, ADR-NFR-002 (DEC-NFR-006, DEC-NFR-010), ADR-DAT-001, ADR-DAT-003

### RQ-NFR-002: Visual theme consistency
- **Category**: Non-Functional
- **NFR Type**: Usability
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL provide a professional-grade user interface using Material Design 3 with a cohesive color scheme, consistent typography and consistent component styling across all screens, and SHALL support both light and dark modes, adapting automatically to the operating system preference.
- **Metric**: No quantified threshold in the legacy requirement. Verifiable properties: Material Design 3 enabled on every screen; one light and one dark theme defined; theme mode follows the operating system preference.
- **Measurement Method**: Not recorded in legacy requirement documents. ADR-NFR-003 records a visual check of every screen on Windows, `flutter analyze` and the existing test suite.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the operating system is in light mode
  - When any screen is displayed
  - Then the light theme is applied with the application color scheme, typography and component styles
  - Given the operating system is in dark mode
  - When any screen is displayed
  - Then the dark theme is applied without any user action in the application
- **Dependencies**: ADR-NFR-003 (DEC-NFR-012, DEC-NFR-013, DEC-NFR-014, DEC-NFR-015), RQ-DSN-001, ADR-DSN-001

### RQ-NFR-003: Master-detail layout breakpoint
- **Category**: Non-Functional
- **NFR Type**: Usability
- **EARS Type**: State-driven
- **Statement**: WHILE the application window is at least 840 logical pixels wide, the application SHALL display the item list and the detail view of the selected item side by side.
- **Metric**: Window width >= 840 logical pixels -> list and detail side by side; width < 840 logical pixels -> single pane.
- **Measurement Method**: Widget test at window widths on each side of the 840 logical pixel threshold (`test/presentation/home/home_screen_test.dart`).
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the application window is 840 logical pixels wide or more
  - When the user selects an item in the list
  - Then the list and the detail view of that item are displayed side by side
  - Given the application window is less than 840 logical pixels wide
  - When the main screen is displayed
  - Then the list is displayed without the detail view beside it
- **Dependencies**: RQ-DET-001, ADR-SCR-002 (DEC-SCR-005), RQ-DSN-001, ADR-DSN-001

### RQ-NFR-004: Keyboard shortcut coverage
- **Category**: Non-Functional
- **NFR Type**: Usability
- **EARS Type**: State-driven
- **Statement**: WHILE a physical keyboard is available, on any platform, the application SHALL support the keyboard shortcuts Ctrl+N (new item), Ctrl+F (focus search), Escape (exit multi-selection mode) and Delete (delete selected items, with confirmation).
- **Metric**: 4 of 4 listed shortcuts trigger their action with a physical keyboard.
- **Measurement Method**: Widget tests sending each key combination to the main screen (`test/presentation/home/home_screen_test.dart`).
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the main screen is displayed with a physical keyboard
  - When the user presses Ctrl+N
  - Then the new item screen opens
  - Given the main screen is displayed with a physical keyboard
  - When the user presses Ctrl+F
  - Then the search field receives the focus
  - Given multi-selection mode is active with a physical keyboard
  - When the user presses Escape
  - Then multi-selection mode is exited
  - Given at least one item is selected with a physical keyboard
  - When the user presses Delete
  - Then the deletion confirmation is displayed before any item is deleted
- **Dependencies**: RQ-OBJ-005, RQ-SCR-004, RQ-SEL-002, RQ-OBJ-011, ADR-SCR-002 (DEC-SCR-011), RQ-DSN-001, ADR-DSN-001

### RQ-NFR-005: Schema upgrade data preservation
- **Category**: Non-Functional
- **NFR Type**: Reliability
- **EARS Type**: Complex
- **Statement**: WHILE the database was created by a previous schema version, WHEN the application starts, the application SHALL migrate it to the current schema automatically, without loss of any item, tag, custom property, media attachment or tag association.
- **Metric**: Records lost by the migration = 0 for items, tags, custom properties, media attachments and tag associations; user actions required = 0.
- **Measurement Method**: Migration test that creates a v1 schema in an in-memory database with raw SQL, inserts rows, opens it with the current schema and asserts columns and data (`test/data/database/app_database_migration_test.dart`), and media relocation tests (`test/data/migration/legacy_storage_migrator_test.dart`).
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a database created by a previous schema version holding items, tags, custom properties, media attachments and tag associations
  - When the application starts
  - Then the database is at the current schema version without any user action
  - And every item, tag, custom property, media attachment and tag association is still present
- **Dependencies**: RQ-OBJ-001, RQ-OBJ-002, RQ-OBJ-003, RQ-SEC-002, ADR-DAT-004 (DEC-DAT-010, DEC-DAT-011, DEC-DAT-012)

### RQ-NFR-006: Visual identity conformity
- **Category**: Non-Functional
- **NFR Type**: Usability
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL use the "Sérénité" visual identity in light and dark modes: warm sand background, sage green accent, the Manrope typeface bundled with the application without network download, cards with 20 to 24 logical pixels corner radius and soft elevation, with every text meeting a 4.5:1 contrast ratio.
- **Metric**: Text contrast ratio >= 4.5:1 for every text color on its background, in light and dark modes; card corner radius between 20 and 24 logical pixels; network requests for fonts = 0.
- **Measurement Method**: Unit test of the WCAG contrast ratio of each palette pair and of the light and dark themes (`test/core/theme/app_theme_test.dart`); bundled font assets declared in `pubspec.yaml`.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the light or the dark theme
  - When the contrast ratio of each text color on its background is measured
  - Then every ratio is at least 4.5:1
  - Given the light theme
  - When any screen is displayed
  - Then the background is warm sand, the accent is sage green and the text uses the Manrope typeface
  - Given a device without network access
  - When the application starts
  - Then the Manrope typeface is displayed from the fonts bundled with the application
  - Given any card of the application
  - When its shape is measured
  - Then its corner radius is between 20 and 24 logical pixels
- **Dependencies**: RQ-NFR-002, ADR-DOS-001 (DEC-DOS-004), RQ-DSN-001, ADR-DSN-001

### RQ-NFR-007: Detail and form shortcut coverage
- **Category**: Non-Functional
- **NFR Type**: Usability
- **EARS Type**: State-driven
- **Statement**: WHILE a physical keyboard is available, on any platform, the application SHALL support, in addition to RQ-NFR-004, the keyboard shortcuts Ctrl+S (save the item form), Ctrl+E (edit the displayed item), Ctrl+D (duplicate the displayed item), Alt+Left and Alt+Right (previous and next item in the detail view, RQ-DET-007).
- **Metric**: 5 of 5 listed shortcuts trigger their action with a physical keyboard.
- **Measurement Method**: Widget tests sending each key combination to the item form and to the detail view.
- **Priority**: Should
- **Acceptance Criteria**:
  - Given the item form with valid input and a physical keyboard
  - When the user presses Ctrl+S
  - Then the item is saved
  - Given the detail view of "Drill" with a physical keyboard
  - When the user presses Ctrl+E
  - Then the edit form of "Drill" opens
  - And when the user presses Ctrl+D on the detail view, a copy of "Drill" is created
  - And when the user presses Alt+Right, the detail view of the next displayed item is shown
- **Dependencies**: RQ-NFR-004, RQ-DET-007, RQ-OBJ-017, RQ-OBJ-009

### RQ-NFR-008: Product name consistency
- **Category**: Non-Functional
- **NFR Type**: Usability
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL present itself under the product name "KasaList" in every user-visible place (launcher label, window title, in-app title, about dialog, PDF report, exported file names, website, README, repository and website addresses), while keeping its technical identifiers (Dart package name, Android application id, Windows data directory, database, key and backup format names) unchanged so that existing installations keep their data and backups.
- **Metric**: 0 occurrence of the former name "Flutins" in user-visible strings; 100 % of data written by a previous version still readable after upgrade.
- **Measurement Method**: Search of the localisation files, Android manifest, Windows runner resources and window title, report texts, export file names, docs/ and README for the former name; existing persistence, backup and restore tests still passing unchanged.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the application installed on Android or Windows
  - When the user looks at the launcher, the window title, the main screen title or the about dialog
  - Then the name shown is "KasaList"
  - Given a PDF report or a ZIP archive exported by the application
  - When the user opens it
  - Then it names "KasaList" and its file name starts with "kasalist"
  - Given data and a backup created by the version named "Flutins"
  - When the application named "KasaList" is installed over it
  - Then the inventory and the backup are still readable
- **Dependencies**: RQ-NFR-001, RQ-NFR-005, RQ-NFR-006, RQ-ABT-001, RQ-EXP-001, RQ-BCK-002, RQ-WEB-001, RQ-WEB-007, RQ-DSN-001, ADR-DSN-001, ADR-NFR-005, ADR-NFR-006

### RQ-NFR-009: Build artifact identification
- **Category**: Non-Functional
- **NFR Type**: Maintainability
- **EARS Type**: Ubiquitous
- **Statement**: The continuous integration SHALL name every Android and Windows build artifact with the application version and the short commit identifier it was built from, SHALL fail the Android build when the built APK label, version name or version code differ from the source, and the application SHALL show that commit identifier next to its version in the About dialog (RQ-ABT-001).
- **Metric**: 100 % of build artifacts named kasalist-<platform>-<version>-<commit>; 0 APK published whose label or version differs from pubspec.yaml and AndroidManifest.xml.
- **Measurement Method**: Workflow run page (artifact names, job summary) and the APK verification step reading the APK with aapt2; unit test of the About version label.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a push of commit a65ab3e with the version 3.1.0+5
  - When the "Flutter build" workflow completes
  - Then its artifacts are named kasalist-android-3.1.0+5-a65ab3e and kasalist-windows-x64-3.1.0+5-a65ab3e
  - And the job summary shows the APK label "KasaList", version 3.1.0 and version code 5
  - Given an APK whose label or version differs from the source
  - When the verification step runs
  - Then the workflow fails
  - Given the application built from commit a65ab3e
  - When the user opens the About dialog
  - Then the version reads "3.1.0+5 (a65ab3e)"
- **Dependencies**: RQ-NFR-001, RQ-NFR-008, RQ-ABT-001, RQ-WEB-003

---

### RQ-NFR-010: Licence compatibility of bundled libraries
- **Category**: Non-Functional
- **NFR Type**: Compliance
- **EARS Type**: Ubiquitous
- **Statement**: The repository SHALL grant an additional permission under GNU GPL v3 section 7 for each library that is linked into the application and is not GPL-compatible, and the READMEs and the website SHALL name that library.
- **Metric**: 0 linked GPL-incompatible library without a permission; Google ML Kit named in README.md, README.fr.md and docs/index.html.
- **Measurement Method**: Unit test reading LICENSE-EXCEPTION.md, the READMEs and the website; review of the licences when a dependency is added.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the application linked with Google ML Kit on Android (RQ-OCR-001, RQ-OCR-003)
  - When LICENSE-EXCEPTION.md is read
  - Then it grants the permission to convey the application combined with Google ML Kit
  - And README.md, README.fr.md and docs/index.html name Google ML Kit
- **Dependencies**: RQ-OCR-001, RQ-OCR-003, RQ-WEB-001, RQ-WEB-007

---

### RQ-NFR-011: Launcher icon identity
- **Category**: Non-Functional
- **NFR Type**: Usability
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL show the KasaList logo of the website, on the sage green of the design system, as its icon on Android and on Windows.
- **Metric**: 2 of 2 platforms with the logo; icon background equal to the design token `colourSage600`.
- **Measurement Method**: Unit test reading the icon files (`test/core/constants/launcher_icon_test.dart`) and visual review of the rendered icons.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the application installed on Android or on Windows
  - When its icon is displayed by the system
  - Then the KasaList logo is shown instead of the Flutter logo
  - And on Android 13 or later with themed icons, the logo takes the colours of the system
- **Dependencies**: RQ-NFR-001, RQ-NFR-006, RQ-NFR-008, RQ-WEB-001, RQ-DSN-001, ADR-DSN-001
