# PLAN-NFR-006: KasaList product renaming

## Overview
Renaming of the product from "Flutins" to "KasaList", chosen by the stakeholder in session YOL: every user-visible
name changes, technical identifiers stay so that installed versions upgrade without data loss.

## References
- **Requirements**: RQ-NFR-008
- **ADRs**: ADR-NFR-005, ADR-DSN-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-NFR-016: Rename product to KasaList
- **Tier**: L
- **Status**: Done
- **Description**: Replace the user-visible name "Flutins" by "KasaList" in the application, the report, the export file names, the Windows and Android resources, the website and the README, keeping technical identifiers and data compatibility.
- **Requirement refs**: RQ-NFR-008
- **ADR refs**: ADR-NFR-005
- **Acceptance Criteria**:
  - Given the application, the report, the website and the README
  - When their user-visible texts are searched for "Flutins"
  - Then none is found and "KasaList" is shown instead
  - And the persistence, backup and restore tests pass unchanged
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: DEC-NFR-026 to DEC-NFR-029 written in ADR-NFR-005 (2 Mermaid diagrams, both parsed OK by mermaid 11). AC1 "none found, KasaList shown": case-insensitive grep of "flutins" outside build/.dart_tool/.git/agnos-process lists only kept identifiers (package, Android id, Runner.rc ProductName, flutins.db, keystore keys, flutins_tmp, backup format/extension, SonarCloud key, repo/site URLs, site language key, tests, README history note), classified in ADR-NFR-005; `aapt2 dump badging` app-debug.apk: `application-label:'KasaList'`, package `com.spashx.flutins`; product_identity_test.dart 9 tests (appName, en/fr appTitle and 3 texts, android:label, window title + FileDescription, kasalist.exe) pass; regenerated docs screenshots, report cover and og-image show KasaList; web check.js RESULT: PASS, strict.js no overflow, tokens_check.py min contrast 4.84:1, 0 literal. AC2 "persistence, backup, restore tests unchanged": all existing persistence/backup/restore tests pass unmodified, plus a new test restoring a backup saved as `flutins-backup-<n>.flutinsbackup`. `flutter analyze`: No issues found; `flutter test`: 822 passed, 0 skipped, 0 failed (812 + 10 new); `flutter build apk --debug`: built. Visible-text expectations updated in 11 existing test files (title, lock title, report appName, kasalist_* file names).
- **Assumptions**: Backup extension `.flutinsbackup` kept as a format identifier (DEC-BCK-001), only the backup file prefix becomes `kasalist-backup-`; executable renamed `kasalist.exe` because path_provider_windows 2.3.0 and flutter_secure_storage_windows 3.1.2 derive the data directory from CompanyName/ProductName only (not verified on a real Windows machine: Windows build left to the CI job); root widget class `FlutinsApp` and CMake project name kept as internal identifiers; report-2/3 website images unchanged (they do not contain the name), report-1 re-rendered with the same demo values.
