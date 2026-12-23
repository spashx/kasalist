<!-- RQ-WEB-007 / RQ-NFR-008 / ADR-NFR-005 / TASK-UXE-005: bilingual repository presentation. -->

# KasaList

[![SonarQube Cloud quality gate](https://sonarcloud.io/api/project_badges/measure?project=spashx_kasalist&metric=alert_status)](https://sonarcloud.io/summary/overall?id=spashx_kasalist)

**English** · [Français](README.fr.md)

**A private inventory of everything you own, ready the day you need to prove it.**

KasaList records your belongings room by room, with their photos, invoices, certificates and values, and turns
them into a professional PDF report or a complete ZIP archive. Everything stays on your device, encrypted.
Free and open source, for **Android** and **Windows**.

### 👉 [Discover KasaList on its website](https://spashx.github.io/kasalist/) · [Download](https://github.com/spashx/kasalist/releases/latest)

<p align="center">
  <img src="docs/assets/img/screen-list.webp" alt="Item list" width="24%">
  <img src="docs/assets/img/screen-detail.webp" alt="Item detail" width="24%">
  <img src="docs/assets/img/screen-form.webp" alt="Item form" width="24%">
  <img src="docs/assets/img/screen-grid.webp" alt="Photo grid" width="24%">
</p>

---

## What KasaList is for

| Use case | How KasaList helps |
|---|---|
| **Home insurance dossier** | Prove what you own and what it is worth before a burglary, a fire or water damage, then hand over a single report. |
| **Theft report** | Serial numbers, brands, models and photos ready for the police report and the insurance claim. |
| **Moving house** | Room-by-room inventory, values to declare to the removal company, check on arrival for breakage or loss. |
| **Preparatory inventory for a bailiff** | A structured, illustrated list prepared beforehand (estate, separation, dispute) to support the official deed, which it does not replace. |
| **Estate settlement** | List the belongings of a home with photos and values to prepare the sharing between heirs. |
| **Separation or divorce** | List shared belongings with their purchase proofs to prepare their division. |
| **Furnished rental** | Inventory of the furniture handed to the tenant, with photos of its condition at check-in and check-out. |
| **Warranties and after-sales** | Warranty end alerts, invoices and manuals always at hand. |
| **Valuables and collections** | Watches, jewellery, artworks, instruments: certificates, appraisals and replacement values. |
| **Second home, cellar, storage unit** | Know what is where without going there. |
| **Second-hand sale** | Photos, original invoice and serial number ready for a listing. |

## Main features

- **Quick capture** — save an item with just a name and complete it later; a guided room inventory chains items room after room.
- **Insurance-ready records** — category, brand, model, serial number, purchase price, replacement value, condition, warranty end, notes and custom properties.
- **Photos and documents** — camera or files; each document is typed (invoice, warranty, manual, certificate or appraisal).
- **Text and barcode recognition** (Android) — fields proposed from an invoice, a rating plate or a barcode, processed on the device.
- **Dossier dashboard** — share of justified items, next action to take, warranty alerts, completeness of each item.
- **PDF report and ZIP export** — items with photos and values, totals by room, invoices appended.
- **Privacy by design** — SQLCipher database (AES-256), media encrypted with AES-256-GCM, optional app lock, encrypted backup and restore; no account, no server, no ads, no analytics.

<p align="center">
  <img src="docs/assets/img/screen-desktop.webp" alt="KasaList on Windows" width="70%">
</p>

The complete presentation, the sample report and the FAQ are on the **[website](https://spashx.github.io/kasalist/)**.

---

## Repository structure

```
kasalist/
├── lib/                  Application source (Flutter / Dart)
│   ├── core/             Constants, formatting, router, design-system theme
│   ├── domain/           Entities, business rules, use cases (pure Dart)
│   ├── data/             Encrypted database, media store, backup, export, recognition
│   ├── presentation/     Screens and widgets (home, item detail, item form, settings…)
│   └── l10n/             English and French translations (ARB files and generated code)
├── test/                 Unit, widget and smoke tests, mirroring lib/
├── test_screens/         Screen captures for visual review (not part of the test suite)
├── agnos-process/        Engineering artifacts of the AGNOS process (see below)
├── docs/                 Product website, published with GitHub Pages
├── android/  windows/    Platform projects
├── assets/               Bundled fonts
└── .github/workflows/    Continuous integration
```

The architecture is domain-driven in three layers (domain / data / presentation), with Riverpod for state
management and Drift on SQLCipher for storage.

---

## Developed with AGNOS

KasaList is developed by AI agents following **[AGNOS](https://github.com/spashx/agnos-marketplace)**, a lightweight, human-supervised software engineering
process. Every change goes through the same chain, and every artifact carries an identifier that links it to the
others:

```mermaid
flowchart LR
    S["Session<br/>feature/TRI branch"] --> R["Requirements<br/>FTR / RQ (EARS + Gherkin)"]
    R --> A["Architecture decisions<br/>ADR / DEC"]
    A --> P["Plans and tasks<br/>PLAN / TASK (DoR, DoD)"]
    P --> C["Code and tests<br/>test-first"]
    C --> G["Commit per task"]
```

- **Requirements** (`agnos-process/1.requirements/`) are written in EARS with Gherkin acceptance criteria.
- **Architecture decisions** (`agnos-process/2.architecture/`) record each cross-cutting choice, its alternatives and its diagrams.
- **Plans and tasks** (`agnos-process/3.plan/`) carry a tier (S / M / L), acceptance criteria and the evidence of their verification.
- **Traceability**: requirement and decision IDs (for example `RQ-OBJ-023`, `DEC-DET-009`) appear in the code comments and the test names, so `grep` finds everything related to a requirement.
- `agnos-process/process.idx.md` is the generated index of all artifacts; `agnos-process/project-rules.md` holds this project's own rules.

AGNOS is installed as a plugin from the [AGNOS marketplace](https://github.com/spashx/agnos-marketplace).
To learn how a session runs, read [AGNOS-GETTING-STARTED.md](agnos-process/AGNOS-GETTING-STARTED.md).

---

## Build and test

Requirements: the Flutter SDK version set in `.github/workflows/flutter-build.yaml`, an Android SDK for Android
builds, Visual Studio for Windows builds.

```bash
flutter pub get
```

```bash
flutter analyze
```

```bash
flutter test
```

```bash
flutter build apk
```

```bash
flutter build windows
```

Generated sources (`*.g.dart`, `lib/l10n/generated/`) are committed. After changing annotated classes or ARB files:

```bash
dart run build_runner build --delete-conflicting-outputs
```

```bash
flutter gen-l10n
```

Continuous integration (`.github/workflows/`) analyses, tests and builds the Android and Windows applications.
Releases are published from the build of `main`: see [RELEASING.md](RELEASING.md).

---

## Name and license

KasaList was formerly named **Flutins**. The Dart package and the Android application id keep the
technical name `flutins`, so that installed versions upgrade in place and keep their data and backups.

KasaList is free software, released under the [GNU GPL v3](LICENSE) with an
[additional permission for Google ML Kit](LICENSE-EXCEPTION.md): the Android application reads texts and barcodes
with this library, which is not free software.
