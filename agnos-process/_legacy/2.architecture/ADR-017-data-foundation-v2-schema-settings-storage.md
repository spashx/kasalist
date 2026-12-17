<!-- Generated with Claude Code -->

# ADR-017: Data Foundation v2 -- Schema v2 Migration, Settings Store and Private Storage Location (RQ-NFR-005, RQ-SEC-002, RQ-SET-003, RQ-OBJ-001, RQ-MED-010)

## Status

Accepted

---

## Context

Version 2.0 adds nine optional item properties (RQ-OBJ-001 amendment), a document type
(RQ-MED-010), user settings (RQ-SET-002/003) and requires that existing v1.0 data survive the
upgrade (RQ-NFR-005). v1.0 also stores its files in the wrong place (RQ-SEC-002):

| Platform | `getApplicationDocumentsDirectory()` (v1.0) | `getApplicationSupportDirectory()` (v2.0) |
|---|---|---|
| Windows | `C:\Users\<u>\Documents` -- **user-visible, often synced by OneDrive** | `%APPDATA%\com.spashx\flutins` |
| Android | `/data/data/<pkg>/app_flutter` (private) | `/data/data/<pkg>/files` (private) |

v1.0 writes `flutins.db` and `media/<itemId>/<uuid>.<ext>` directly in the Documents folder on
Windows. A generic `media` folder name in the user's Documents may also belong to the user, so a
blind folder move is not acceptable.

v1.0 stores the **absolute** path of each media file in `media_attachments.file_path`, which breaks
as soon as the storage root changes.

---

## Decision

### D-76 -- One schema migration v1 -> v2

`AppDatabaseConstants.schemaVersion = 2`, with a Drift `MigrationStrategy`:

| Table | Change |
|---|---|
| `items` | `addColumn` (all nullable): `brand`, `model`, `purchase_price_cents` (int), `replacement_value_cents` (int), `purchase_place`, `room`, `item_condition` (text, enum name), `warranty_end_date` (int, ms UTC), `notes` |
| `media_attachments` | `addColumn`: `document_type` (text, nullable, enum name), `sort_order` (int, default 0) |
| `app_settings` | `createTable`: `key` TEXT PRIMARY KEY, `value` TEXT NOT NULL |

All later v2.0 features read these columns; no further schema change is planned in v2.0.
`beforeOpen` enables `PRAGMA foreign_keys = ON` (v1.0 relied on Drift's default; made explicit so
the RQ-TAG-004 cascade is guaranteed).

### D-77 -- Media path becomes a relative storage key

The domain field `MediaAttachment.filePath` is renamed **`storageKey`**: a path *relative to the
media root*, always `<itemId>/<fileName>` with `/` separators. The column keeps its name
`file_path` (no column rename needed). Only the media store (ADR-019) resolves a key to a real file.

### D-78 -- Startup relocation of legacy files (RQ-SEC-002)

A `LegacyStorageMigrator` runs in `main()` **before** the database is opened and again **after**:

1. *Before open:* if `<Documents>/flutins.db` exists and `<Support>/flutins.db` does not, move
   the database file (and `-wal`/`-shm` companions if present) to the support directory.
2. *After open:* for each media row whose `file_path` is absolute, move exactly that file into
   `<Support>/media/<itemId>/`, encrypt it (ADR-019, D-85), and rewrite the row with the relative
   key. Rows whose file is missing are kept with their key rewritten (display falls back to the
   broken-image placeholder, as in v1.0).

Only files referenced by the database are touched -- never a whole folder. Moves use
`rename`, with a copy-then-delete fallback when source and target are on different volumes.
The step is idempotent: a relative key is never processed twice.

### D-79 -- Settings store

- Domain entity `AppSettings` (immutable): `languageCode` (`null` = system), `currencyCode`
  (default `EUR`), `ownerName`, `ownerAddress`, `insurerName`, `policyNumber`, `sortOption`,
  `listLayout` (`list`/`grid`), `appLockEnabled` (default false), `lastBackupAt` (nullable).
- Domain interface `SettingsRepository { Stream<AppSettings> watch(); Future<AppSettings> load(); Future<void> save(AppSettings); }`
- Implementation `SettingsRepositoryImpl` maps each field to one `app_settings` row
  (string-encoded); unknown keys are ignored and missing keys take defaults, so adding a setting
  later needs no migration.
- Riverpod: `settingsRepositoryProvider` (keepAlive) and `appSettingsProvider` (StreamProvider).

### D-80 -- Domain entity extension

`Item` gains the nine optional fields of RQ-OBJ-001 with the value objects `Money` (D-66) and
the enum `ItemCondition { newItem, veryGood, good, fair, poor }`. `MediaAttachment` gains
`documentType` (enum `DocumentType { invoice, warranty, manual, certificate, other }`, null for
photos) and `sortOrder`. `copyWith` uses a sentinel for nullable fields so that a value can be
cleared (v1.0 `Item.copyWith` could not clear `serialNumber`).

### Alternatives considered

| Option | Outcome |
|---|---|
| Store settings with `shared_preferences` | Rejected: plaintext on disk, separate from the encrypted DB, not included in the backup (RQ-BCK-001) without extra code. |
| Separate migrations per lot (v2, v3, v4 ...) | Rejected: more migration code and tests for no benefit; all v2.0 columns are known now. |
| Move the whole `Documents/media` folder | Rejected: may belong to the user (see Context). |

---

## Consequences

- **Easier:** later lots only read/write existing columns; settings are encrypted and backed up
  for free; the media root can move without touching the DB.
- **Harder:** every consumer of `filePath` must go through the media store (handled in ADR-019).
- **Risk:** a crash in the middle of relocation leaves a mix of absolute and relative keys; the
  idempotent design (D-78) resumes at next launch.
- **Tests:** migration is tested by creating a v1 schema in an in-memory database with raw SQL,
  inserting rows, opening it with `AppDatabase` v2 and asserting columns and data.

---

## Diagram

```mermaid
sequenceDiagram
    participant M as main()
    participant L as LegacyStorageMigrator
    participant K as KeystoreService
    participant D as AppDatabase (v2)
    participant S as MediaStore
    M->>K: getOrCreateEncryptionKey()
    M->>L: relocateDatabaseFile()
    Note over L: Documents/flutins.db -> Support/flutins.db (once)
    M->>D: open (PRAGMA key)
    D->>D: onUpgrade 1->2: addColumn x11, createTable app_settings
    M->>L: migrateLegacyMedia(db, mediaStore)
    loop each media row with absolute path
        L->>S: importLegacyFile(absPath, itemId)
        S-->>L: relative storage key (encrypted file)
        L->>D: update file_path = key
    end
    M->>S: purgeTemp() + collectGarbage(db)
    M->>M: runApp(ProviderScope)
```
