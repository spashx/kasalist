# FTR-WEB-001: Product presentation website

## Overview
Single-page website published with GitHub Pages from the `docs/` folder of the repository: it presents what
KasaList is for, its main features, screenshots and a sample insurance report, and gives access to the downloads
of the Android and Windows builds. It reuses the visual identity of the application through design tokens
(ADR-DSN-001). Covers RQ-WEB-001 to RQ-WEB-006 (session YOL) the repository README of RQ-WEB-007 and the use cases of RQ-WEB-008 (session UXE).

## Stakeholders
- **Owner**: Project stakeholder (product owner)
- **Consumers**: Prospective users visiting the GitHub page of the project; GitHub Pages

---

## Functional Requirements

### RQ-WEB-001: Single-page product presentation
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The website SHALL be a single self-contained HTML page under `docs/` presenting the purpose of the application, the main features in one list, screenshots of the application and an image of the insurance report.
- **Rationale**: Visitors of the GitHub page must understand what the application is for before downloading it.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the page `docs/index.html` opened in a browser without network access
  - When the page is displayed
  - Then it shows the purpose of the application, one list of the main features, screenshots and a report image
  - And every asset it uses is stored under `docs/`
- **Dependencies**: RQ-NFR-001, RQ-NFR-006, RQ-DSN-001, ADR-DSN-001

---

### RQ-WEB-002: Download access
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The website SHALL offer, in its first screen and in a download section, links to the Android APK and to the Windows build published on the GitHub Releases page of the repository.
- **Rationale**: Visitors must be able to get the application from its page.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the website
  - When the visitor activates the download action of the first screen
  - Then the download section shows one link for Android and one for Windows, both pointing to the GitHub Releases page of the repository
- **Dependencies**: RQ-WEB-001, RQ-NFR-001

---

### RQ-WEB-003: Release asset publication
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the owner runs the "Release" workflow on the main branch, the continuous integration SHALL publish a GitHub release, tagged with the version of pubspec.yaml, holding the Android APK and the zipped Windows application of a successful main build and their SHA-256 checksums.
- **Rationale**: The download links of the website need published binaries; workflow artifacts require a GitHub login and expire. Publishing the binaries of the main build avoids a second build (stakeholder request of 2026-12-23, session UXE).
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a successful "Flutter build" push run on main for version 3.1.0+5
  - When the owner runs the workflow `.github/workflows/release.yaml` on main
  - Then a GitHub release "v3.1.0" is created on the commit of that run with `kasalist-v3.1.0-android.apk`, `kasalist-v3.1.0-windows-x64.zip` and `SHA256SUMS.txt` attached
  - And when the tag or the release "v3.1.0" already exists, the workflow fails and publishes nothing
- **Dependencies**: RQ-WEB-002, RQ-NFR-001, RQ-NFR-009, RQ-SGN-002, ADR-WEB-002

---

### RQ-WEB-004: Bilingual page content
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the website is opened, the website SHALL display its content in French when the browser language is French and in English otherwise, and SHALL let the visitor switch between both languages.
- **Rationale**: The application is bilingual (RQ-LNG-001) and its visitors are French- and English-speaking.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a browser set to French
  - When the page is opened
  - Then the content is in French
  - And when the visitor selects English, the content switches to English
- **Dependencies**: RQ-LNG-001, RQ-WEB-001

---

## Non-Functional Requirements

### RQ-WEB-005: Page layout width range
- **Category**: Non-Functional
- **NFR Type**: Usability
- **EARS Type**: Ubiquitous
- **Statement**: The website SHALL be readable without horizontal scrolling at every viewport width from 360 to 1920 CSS pixels.
- **Metric**: 0 horizontal overflow at the widths 360, 768, 1280 and 1920 CSS pixels.
- **Measurement Method**: Headless browser (Playwright) measuring document scroll width against viewport width at each width, with screenshots.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the page displayed at 360, 768, 1280 and 1920 CSS pixels wide
  - When the document width is measured
  - Then it never exceeds the viewport width
- **Dependencies**: RQ-WEB-001, RQ-DSN-001, ADR-DSN-001

---

### RQ-WEB-006: Page text contrast ratio
- **Category**: Non-Functional
- **NFR Type**: Accessibility
- **EARS Type**: Ubiquitous
- **Statement**: The website SHALL give every text colour a contrast ratio of at least 4.5:1 against its background and SHALL take every colour, font and spacing value from design tokens declared once as CSS custom properties aligned with the application tokens.
- **Metric**: Every text/background token pair has a WCAG contrast ratio >= 4.5:1; 0 raw colour literal outside the token declarations.
- **Measurement Method**: Script computing the WCAG ratio of each text/background token pair and scanning the stylesheet for colour literals outside the token block.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the token declarations of the website
  - When the contrast of each text colour on its background is computed
  - Then every ratio is at least 4.5:1
  - And no colour literal appears outside the token declarations
- **Dependencies**: RQ-NFR-006, RQ-DSN-001, ADR-DSN-001

---

### RQ-WEB-007: Repository README presentation
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The repository SHALL provide a README in English and in French, each linking to the other, that presents what KasaList is and its use cases with screenshots taken from `docs/assets/img/`, links to the product website, describes the repository structure, explains how the project is developed with the AGNOS process, gives the build and test commands, states the former name Flutins (RQ-NFR-008) and the license, and contains no version history.
- **Rationale**: The README must introduce the product and the repository to a visitor, not tell how the application was generated (session UXE).
- **Priority**: Should
- **Acceptance Criteria**:
  - Given the repository root
  - When a visitor opens README.md or README.fr.md
  - Then each file presents KasaList, its use cases, screenshots, the website link, the repository structure, the AGNOS process, the build commands, the former name and the license, and links to the other language
  - And no version history section is present
- **Dependencies**: RQ-WEB-001, RQ-WEB-004, RQ-NFR-008, ADR-NFR-005

---

### RQ-WEB-008: Use case presentation
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The website SHALL list, in French and in English, a selection of at most eight use cases of the repository READMEs under the same titles, in a section placed before the features, and SHALL present each use case and each feature as one title followed by one short phrase.
- **Rationale**: A visitor recognises a situation before reading features; the former lists were too long to scan (stakeholder requests, session UXE).
- **Priority**: Should
- **Acceptance Criteria**:
  - Given the use case tables of README.md and README.fr.md
  - When docs/index.html is displayed in either language
  - Then each use case shown has the title of a use case of the README in that language
  - And each use case and each feature takes one title and one phrase, without horizontal scroll (RQ-WEB-005)
- **Dependencies**: RQ-WEB-001, RQ-WEB-004, RQ-WEB-005, RQ-WEB-006, RQ-WEB-007, RQ-DSN-001, ADR-DSN-001, ADR-WEB-001
