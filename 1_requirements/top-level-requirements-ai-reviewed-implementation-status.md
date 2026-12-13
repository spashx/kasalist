
# APPENDIX B -- Implementation Status

| Requirement ID | Description | Status | ADR | Date |
|---|---|---|---|---|
| RQ-NFR-001 | Flutter app targeting Windows and Android | Implemented and tested | ADR-002 | 2026-03-25 |
| RQ-DAT-001 | Local SQLite3 database via Drift ORM | Implemented and tested | ADR-003 | 2026-03-25 |
| RQ-DAT-002 | SQLite3 database encrypted by default (SQLCipher) | Implemented and tested | ADR-003 | 2026-03-25 |
| RQ-SEC-001 | Device-specific OS-keystore encryption key, transparent to user | Implemented and tested | ADR-003 | 2026-03-25 |
| RQ-OBJ-001 | Item entity with mandatory/optional properties | Implemented and tested (data layer) | ADR-004 | 2026-03-25 |
| RQ-OBJ-002 | Item-tag association | Implemented and tested (data layer) | ADR-004 | 2026-03-25 |
| RQ-OBJ-003 | Per-item custom key/value properties | Implemented and tested (data layer) | ADR-004 | 2026-03-25 |
| RQ-OBJ-004 | Prevent deletion of mandatory properties during edit | Implemented and tested (ItemValidator) | ADR-004 | 2026-03-25 |
| RQ-OBJ-005 | Create new item | Implemented and tested | ADR-005 | 2026-03-26 |
| RQ-OBJ-006 | Require mandatory properties before save | Implemented and tested | ADR-005 | 2026-03-26 |
| RQ-OBJ-007 | Insert item at sort-order position after save | Implemented and tested | ADR-005 | 2026-03-26 |
| RQ-OBJ-008 | Associate tag when creating/editing item | Implemented and tested | ADR-005 | 2026-03-26 |
| RQ-OBJ-009 | Edit screen on item tap | Implemented and tested | ADR-006 | 2026-03-26 |
| RQ-OBJ-010 | Delete one or more selected items | Implemented and tested | ADR-004, ADR-007 | 2026-03-29 |
| RQ-OBJ-011 | Deletion confirmation dialog with count | Implemented and tested | ADR-007 | 2026-03-29 |
| RQ-SCR-001 | Main screen item list with thumbnail and name | Implemented and tested | ADR-005 | 2026-03-26 |
| RQ-SCR-002 | Sort item list by any property | Implemented and tested | ADR-005 | 2026-03-26 |
| RQ-SCR-003 | Default sort: ascending alphabetical by name | Implemented and tested | ADR-005 | 2026-03-26 |
| RQ-SCR-004 | Text search bar filtering across all properties | Implemented and tested | ADR-008 | 2026-03-29 |
| RQ-SEL-001 | Enter multi-selection mode on long-press | Implemented and tested | ADR-007 | 2026-03-29 |
| RQ-SEL-002 | Cancel button exits multi-selection mode | Implemented and tested | ADR-007 | 2026-03-29 |
| RQ-SEL-003 | Filter mechanism to select all items by criteria | Implemented and tested | ADR-007 | 2026-03-29 |
| RQ-MED-001 | Add photo via camera or file system | Implemented and tested | ADR-009 | 2026-03-29 |
| RQ-MED-002 | Hide camera option when no camera detected | Implemented and tested | ADR-009 | 2026-03-29 |
| RQ-MED-003 | Add document via file system only | Implemented and tested | ADR-009 | 2026-03-29 |
| RQ-MED-004 | Media gallery edit mode with checkboxes for deletion | Implemented and tested | ADR-009 | 2026-03-29 |
| RQ-TAG-001 | Tag management screen | Implemented and tested | ADR-010 | 2026-03-30 |
| RQ-TAG-002 | Full CRUD on tags | Implemented and tested | ADR-004, ADR-010 | 2026-03-30 |
| RQ-TAG-003 | Show affected item count before tag modification/deletion | Implemented and tested | ADR-004, ADR-010 | 2026-03-30 |
| RQ-TAG-004 | Tag deletion cascades silently to all referencing items | Implemented (FK ON DELETE CASCADE) | ADR-003 | 2026-03-25 |
| RQ-EXP-001 | Export selection as PDF report | Implemented and tested | ADR-011 | 2026-03-30 |
| RQ-EXP-002 | Export selection as ZIP archive (PDF + media) with native file save dialog and fallback | Implemented and tested | ADR-011, ADR-012 | 2026-03-31 |
| RQ-EXP-003 | Share PDF or ZIP via native OS share mechanism | Implemented and tested | ADR-011 | 2026-03-31 |
| RQ-NFR-002 | Professional-grade Material 3 UI with light/dark mode | Implemented and tested | ADR-013 | 2026-03-31 |
| RQ-ABT-001 | About dialog with app name, version, author, licence, and AI-generation attribution | Implemented and tested | ADR-014 | 2026-03-31 |

---


## v2.0 status (2026-12-13)

> Corrections of v1.1 rows found during the v2.0 audit:
> - RQ-SCR-002 was marked "Implemented and tested" but no sort control existed (ISS-005) -- fixed in v2.0.
> - RQ-TAG-004 relied on FK cascades, but SQLite foreign keys were never enabled (ISS-007) -- fixed in v2.0.
> - RQ-EXP-002 "Save as" always failed on Android (ISS-004) -- fixed in v2.0.
> - RQ-OBJ-001..003 "data layer" status is superseded: UI complete since v1.1, extended in v2.0.

| Requirement ID | Description | Status | ADR | Work package |
|---|---|---|---|---|
| RQ-OBJ-001 (amended) | Nine optional insurance properties | Implemented and tested | ADR-017 | WP-A1/A2, WP-4 |
| RQ-OBJ-009 (amended) | Tap opens read-only detail, Edit from detail | Implemented and tested | ADR-022 | WP-5 |
| RQ-SCR-002 (amended) | Sort control, sortable fields, missing last | Implemented and tested | ADR-016, ADR-022 | WP-A1, WP-3 |
| RQ-SEC-001 (amended) | Launch authentication only through optional lock | Implemented and tested | ADR-021 | WP-8 |
| RQ-NFR-005 | Automatic v1 -> v2 migration without data loss | Implemented and tested | ADR-017 | WP-A2, WP-A4 |
| RQ-SEC-002 | Private storage location + relocation of v1 files | Implemented and tested | ADR-017 | WP-A4 |
| RQ-SET-003 | Settings persisted in encrypted DB | Implemented and tested | ADR-017 | WP-A2 |
| RQ-SET-001 | Settings screen | Implemented and tested | ADR-022 | WP-1 |
| RQ-SET-002 | Language, currency, owner information | Implemented and tested | ADR-017, ADR-018 | WP-1 |
| RQ-LNG-001 | French / English UI, OS fallback | Implemented and tested | ADR-018 | WP-A5 |
| RQ-LNG-002 | Locale-aware dates and amounts | Implemented, tested indirectly | ADR-018 | WP-A5 |
| RQ-SCR-005 | Sort kept across refresh and restart | Implemented and tested | ADR-022 | WP-A6, WP-3 |
| RQ-SCR-006 | Count and total value of displayed items | Implemented and tested | ADR-016 | WP-3 |
| RQ-SCR-007 | Filters by category, room, tag | Implemented and tested | ADR-022 | WP-3 |
| RQ-SCR-008 | List / grid layout, persisted | Implemented and tested | ADR-022 | WP-3 |
| RQ-SCR-009 | Empty state | Implemented and tested | ADR-022 | WP-3 |
| RQ-SEL-004 | Selection on displayed items, additive | Implemented and tested | ADR-022 | WP-3 |
| RQ-SEL-005 | Right-click enters selection (Windows) | Implemented and tested | ADR-022 | WP-3 |
| RQ-OBJ-012 | Errors after touch / submit, Save always enabled | Implemented and tested | ADR-022 | WP-4 |
| RQ-OBJ-013 | Discard confirmation | Implemented and tested | ADR-022 | WP-4 |
| RQ-OBJ-014 | Custom property key validation and rename | Implemented and tested | ADR-022 | WP-4 |
| RQ-OBJ-015 | Pending custom property committed on save | Implemented and tested | ADR-022 | WP-4 |
| RQ-OBJ-016 | Delete from detail view | Implemented and tested | ADR-022 | WP-5 |
| RQ-OBJ-017 | Duplicate item | Implemented and tested | ADR-016 | WP-5 |
| RQ-OBJ-018 | Category / room suggestions | Implemented and tested | ADR-022 | WP-4 |
| RQ-OBJ-019 | Money input validation | Implemented and tested | ADR-016 | WP-A1, WP-4 |
| RQ-OBJ-020 | Warranty indicator | Implemented and tested | ADR-022 | WP-5, WP-3 |
| RQ-DET-001 | Read-only detail view | Implemented and tested | ADR-022 | WP-5 |
| RQ-DET-002 | Full-screen photo viewer | Implemented and tested (form entry point added in review fixes) | ADR-022 | WP-5, review fixes |
| RQ-DET-003 | Open document with OS application | Implemented and tested (opener faked in tests) | ADR-016 | WP-5 |
| RQ-MED-005 | Media files deleted with the item | Implemented and tested | ADR-019 | WP-A3 |
| RQ-MED-006 | Unused files deleted on save / discard | Implemented and tested | ADR-019 | WP-A6, WP-4 |
| RQ-MED-007 | Photo normalisation 2560 px / JPEG 85 | Implemented and tested | ADR-019 | WP-A3 |
| RQ-MED-008 | Multi-selection of photos / documents | Implemented and tested | ADR-022 | WP-4 |
| RQ-MED-009 | Set any photo as main | Implemented and tested | ADR-022 | WP-4 |
| RQ-MED-010 | Document types | Implemented and tested | ADR-017 | WP-4 |
| RQ-TAG-005 | Unique tag names | Implemented and tested | ADR-022 | WP-2 |
| RQ-TAG-006 | Tag usage counts | Implemented and tested | ADR-022 | WP-2 |
| RQ-EXP-004 | Format choice before export | Implemented and tested | ADR-022 | WP-6 |
| RQ-EXP-005 | ZIP '/' separators, unique entries | Implemented and tested | ADR-022 | WP-A6, WP-6 |
| RQ-EXP-006 | Share / Save as / Open after export | Implemented and tested (OS dialogs faked) | ADR-022 | WP-6 |
| RQ-EXP-007 | Cover, owner, summary table, totals | Implemented and tested | ADR-023 | WP-6 |
| RQ-EXP-008 | Localized PDF, embedded font, 1600 px photos | Implemented and tested | ADR-023 | WP-6 |
| RQ-SEC-003 | AES-256-GCM media encryption | Implemented and tested | ADR-019 | WP-A3 |
| RQ-SEC-004 | Decrypted copies only in purged temp dir | Implemented and tested | ADR-019 | WP-A3 |
| RQ-SEC-005 | Optional app lock | Implemented and tested (real biometric prompt not exercised) | ADR-021 | WP-8 |
| RQ-BCK-001 | Encrypted backup | Implemented and tested | ADR-020 | WP-7 |
| RQ-BCK-002 | Restore with confirmation | Implemented and tested | ADR-020 | WP-7, review fixes |
| RQ-BCK-003 | Wrong password / corrupted file leave data intact | Implemented and tested | ADR-020 | WP-7 |
| RQ-BCK-004 | Backup reminder | Implemented and tested | ADR-020 | WP-7, WP-3 |
| RQ-DET-004 | Detail app bar: Edit + overflow menu below 600 px, two-line title (v2.1) | Implemented and tested | ADR-024 | WP-9 |
| RQ-DET-005 | Detail photo capped at 40 % of window height, max 360 px (v2.1) | Implemented and tested | ADR-024 | WP-9 |
| RQ-SCR-010 | Grid rows sized to their content (v2.1) | Implemented and tested | ADR-024 | WP-9 |
| RQ-DOS-001 | Justified item = proof document (invoice / certificate) + value (v3.0) | Implemented and tested | ADR-025 | WP-10 |
| RQ-DOS-002 | Dossier summary: greeting, total, N/M justified, ring (v3.0) | Implemented and tested | ADR-025 | WP-10 |
| RQ-DOS-003 | Next recommended action, opens the edit screen (v3.0) | Implemented and tested | ADR-025 | WP-10 |
| RQ-DOS-004 | Warranty alert for the closest end within +/-30 days (v3.0) | Implemented and tested | ADR-025 | WP-10 |
| RQ-SCR-011 | "By room" cards applying the room filter (v3.0) | Implemented and tested | ADR-025 | WP-10 |
| RQ-SCR-012 | Photo-first grid card with overlaid value and warranty (v3.0) | Implemented and tested | ADR-025 | WP-10 |
| RQ-NFR-006 | "Sérénité" identity, bundled Manrope, contrast >= 4.5:1 (v3.0) | Implemented and tested | ADR-025 | WP-10 |
| RQ-SCR-006 (amended v3.0) | Figures carried by the dashboard while shown | Implemented and tested | ADR-025 | WP-10 |
| RQ-NFR-003 | Master-detail >= 840 px | Implemented and tested | ADR-022 | WP-3 |
| RQ-NFR-004 | Windows keyboard shortcuts | Implemented and tested | ADR-022 | WP-3 |

# APPENDIX C -- Issues

| Issue ID | Related Req | Summary | Root Cause | Fix | Date |
|---|---|---|---|---|---|
| ISS-001 | RQ-MED-001 | Main photo disappears after save and re-edit | `ItemRepositoryImpl.saveItem()` persisted item row, custom properties, and tag associations but never called `mediaDao` to persist media attachments. The load path read media correctly, but nothing was ever written. | Added `replaceAttachmentsForItem()` to `MediaDao` (delete-all + re-insert). Called it inside `saveItem()` transaction alongside properties and tags. Added 3 regression tests. | 2026-03-30 |
| ISS-002 | RQ-MED-001 | Home screen thumbnail shows placeholder icon instead of actual main photo | `_ItemThumbnail` widget located the main photo `MediaAttachment` but rendered a static `Icons.photo` icon instead of loading the image from `filePath`. The TODO was left from the initial scaffold and never resolved. | Replaced the static icon with `Image.file(mainPhoto.filePath)` using `ClipRRect` for rounded corners, `BoxFit.cover` for proper scaling, and an `errorBuilder` fallback for missing files. Removed the TODO comment. | 2026-04-01 |
| ISS-003 | RQ-DAT-002, RQ-NFR-001 | App crashes on Android at startup: `dlopen failed: library "libsqlcipher.so" not found` | `sqlcipher_flutter_libs: ^0.7.0` in `pubspec.yaml` resolved to `0.7.0+eol`, a tombstone package with an empty Dart file and **no native libraries**. `libsqlcipher.so` was never bundled in the APK. Secondary issue: `open.overrideFor()` must be called inside the background Dart isolate spawned by `NativeDatabase.createInBackground` (each isolate has independent global state) via `isolateSetup`. | Downgraded `sqlcipher_flutter_libs` to `^0.6.0` (resolves to `0.6.8`) which bundles `libsqlcipher.so` for `arm64-v8a`, `armeabi-v7a`, and `x86_64`. Added top-level `openSqlcipherLibrary()` (bare dlopen + full-path fallback via `/proc/self/cmdline`) passed via `_overrideSqliteLibraryForAndroid()` as `isolateSetup` to `NativeDatabase.createInBackground`. APK grew from ~25 MB to 69.6 MB confirming the `.so` is now bundled. Added warning comment in `pubspec.yaml` to prevent re-upgrade to v0.7. Two passing unit tests in `test/data/database/database_factory_test.dart`. See ADR-015. | 2026-04-01 |
| ISS-004 | RQ-EXP-002 | ZIP "Save as" always failed on Android | `file_picker.saveFile` requires `bytes` on Android/iOS; v1 passed none | `SaveLocationService.saveCopy` passes bytes on mobile, copies on Windows (WP-6) | 2026-12-13 |
| ISS-005 | RQ-SCR-002 | Sort control unreachable and reset on every DB emission | `setSort` had no caller; sort was a `const` in `build()` | Sort menu + sort persisted in settings (WP-A6, WP-3) | 2026-12-13 |
| ISS-006 | RQ-OBJ-010 | Media files never deleted | No file deletion anywhere in v1 | Media lifecycle (ADR-019 D-88) | 2026-12-12 |
| ISS-007 | RQ-TAG-004 | Tag cascade not effective, orphan association rows | SQLite foreign keys never enabled | `PRAGMA foreign_keys = ON` + orphan cleanup in migration v2 | 2026-12-12 |
| REV-D1..D12 | RQ-BCK-002, RQ-SEC-005, RQ-NFR-005, RQ-BCK-004, RQ-OBJ-019, ... | Defects found by the v2.0 independent review (crash-safety of restore, lock released by settings writes, legacy migration ordering, money overflow, ...) | See review fix commit | `fix(review)` commit on main | 2026-12-13 |
| UI-1..3 | RQ-DET-004, RQ-DET-005, RQ-SCR-010 | Truncated detail title on phones, oversized detail photo on large windows, dead space in grid cards | Four app bar icons left ~150 px for the title; photo sized to the full pane width; grid rows had a fixed height sized for the tallest possible card | ADR-024 / WP-9 (first grid attempt with one set-wide height rejected after visual review: one badge reserved space for every card; replaced by per-row IntrinsicHeight) | 2026-12-13 |
