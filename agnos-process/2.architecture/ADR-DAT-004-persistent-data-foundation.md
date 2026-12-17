# ADR-DAT-004: Persistent data foundation

## Status
Accepted

## Context
Motivating requirements: RQ-NFR-005 (v1.0 data survives the upgrade), RQ-SEC-002 (private storage location),
RQ-SET-003 and RQ-SET-002 (user settings), RQ-OBJ-001 amended (nine optional item properties), RQ-MED-010
(document type). Builds on ADR-DAT-001 (encrypted local persistence) and ADR-NFR-004 (money, DEC-NFR-016).

v1.0 stored its files in the wrong place (RQ-SEC-002):

| Platform | `getApplicationDocumentsDirectory()` (v1.0) | `getApplicationSupportDirectory()` (v2.0) |
|---|---|---|
| Windows | `C:\Users\<u>\Documents`, user-visible, often synced by OneDrive | `%APPDATA%\com.spashx\flutins` |
| Android | `/data/data/<pkg>/app_flutter` (private) | `/data/data/<pkg>/files` (private) |

v1.0 wrote `flutins.db` and `media/<itemId>/<uuid>.<ext>` directly in the Windows Documents folder. A generic
`media` folder there may belong to the user, so a blind folder move is not acceptable. v1.0 also stored the
absolute path of each media file in `media_attachments.file_path`, which breaks as soon as the storage root
changes.

## Decision

### DEC-DAT-010: Single Drift schema migration
- **Statement**: The database SHALL apply one Drift `MigrationStrategy` from schema version 1 to 2 (nullable `items` columns `brand`, `model`, `purchase_price_cents`, `replacement_value_cents`, `purchase_place`, `room`, `item_condition`, `warranty_end_date`, `notes`; `media_attachments` columns `document_type`, `sort_order`; new table `app_settings`; explicit `PRAGMA foreign_keys = ON` in `beforeOpen`) for the v2.0 data model.
- **Rationale**: All v2.0 columns were known up front; one migration minimises migration code and tests. Explicit foreign keys guarantee the RQ-TAG-004 cascade.

### DEC-DAT-011: Relative media storage key
- **Statement**: The media attachment entity SHALL use a `storageKey` relative to the media root, always `<itemId>/<fileName>` with `/` separators and stored in the unchanged `file_path` column, for locating media files.
- **Rationale**: The media root can move without touching the database; only the media store (DEC-MED-007) resolves a key to a file.

### DEC-DAT-012: Startup legacy file relocation
- **Statement**: The startup sequence SHALL apply a `LegacyStorageMigrator` that moves the v1.0 database file (with its companions) to the support directory before opening, then moves, encrypts and re-keys each media file referenced by an absolute path, for relocating legacy data (RQ-SEC-002).
- **Rationale**: Only files referenced by the database are touched, never a whole folder; moves use `rename` with a copy-then-delete fallback across volumes; the step is idempotent (a relative key is never processed twice).

### DEC-DAT-013: Encrypted key-value settings store
- **Statement**: The data layer SHALL expose a `SettingsRepository` (`watch`, `load`, `save`) backed by one string-encoded `app_settings` row per `AppSettings` field, with unknown keys ignored and missing keys defaulted, for persisting user settings.
- **Rationale**: Settings live in the encrypted database and are included in the backup (RQ-BCK-001) at no extra cost; adding a setting needs no migration.

### DEC-DAT-014: Optional entity field extension
- **Statement**: The domain layer SHALL apply nine optional `Item` fields with the value objects `Money` and `ItemCondition`, plus `MediaAttachment.documentType` (`DocumentType`) and `sortOrder`, with sentinel-based `copyWith`, for the v2.0 data model (RQ-OBJ-001, RQ-MED-010).
- **Rationale**: The sentinel lets a nullable value be cleared (v1.0 `Item.copyWith` could not clear `serialNumber`).

## Consequences
- Easier: later work only reads and writes existing columns; settings are encrypted and backed up for free; the
  media root can move without touching the database.
- Harder: every consumer of the former `filePath` must go through the media store (ADR-MED-002).
- Risk: a crash during relocation leaves a mix of absolute and relative keys; the idempotent design
  (DEC-DAT-012) resumes at next launch.
- Tests: migration is tested by creating a v1 schema with raw SQL in an in-memory database, inserting rows,
  opening it with `AppDatabase` v2 and asserting columns and data.
- As implemented: the database relocation runs inside `createEncryptedDatabase` (`relocateDatabaseFile`, which
  also moves the `-journal` companion); media relocation runs in `StartupMaintenance.run()` (`migrateMedia`)
  before `runApp`. `AppSettings` holds `languageCode`, `currencyCode`, `ownerName`, `ownerAddress`,
  `insurerName`, `policyNumber`, `sortOption`, `listLayout`, `appLockEnabled`, `lastBackupAt`. The schema
  stayed at version 2 through v3 (ADR-DOS-001).

## Alternatives Considered
- `shared_preferences` for settings: rejected, plaintext on disk, separate from the encrypted database, not
  included in the backup without extra code.
- One migration per work package (v2, v3, v4...): rejected, more migration code and tests for no benefit.
- Moving the whole `Documents/media` folder: rejected, it may belong to the user.

## Diagram

```mermaid
classDiagram
    class Item {
        +String? brand
        +String? model
        +Money? purchasePrice
        +Money? replacementValue
        +String? purchasePlace
        +String? room
        +ItemCondition? condition
        +DateTime? warrantyEndDate
        +String? notes
    }
    class MediaAttachment {
        +String storageKey
        +MediaType type
        +DocumentType? documentType
        +int sortOrder
    }
    class AppSettings {
        +String? languageCode
        +String currencyCode
        +String? ownerName
        +SortOption sortOption
        +ListLayout listLayout
        +bool appLockEnabled
        +DateTime? lastBackupAt
    }
    class SettingsRepository {
        <<interface>>
        +watch() Stream~AppSettings~
        +load() Future~AppSettings~
        +save(AppSettings settings) Future~void~
    }
    class SettingsRepositoryImpl
    class LegacyStorageMigrator {
        +relocateDatabaseFile(legacyDir, targetDir) Future~bool~
        +migrateMedia(AppDatabase db, MediaStore store) Future~LegacyMediaReport~
    }
    Item "1" o-- "*" MediaAttachment
    SettingsRepositoryImpl ..|> SettingsRepository
    SettingsRepository --> AppSettings
```

```mermaid
sequenceDiagram
    participant M as main()
    participant K as KeystoreService
    participant F as createEncryptedDatabase
    participant L as LegacyStorageMigrator
    participant D as AppDatabase v2
    participant SM as StartupMaintenance
    participant S as MediaStore
    M->>K: getOrCreateEncryptionKey()
    M->>F: createEncryptedDatabase(key)
    F->>L: relocateDatabaseFile(Documents, Support)
    F->>D: open (PRAGMA key)
    D->>D: onUpgrade 1->2: addColumn x11, createTable app_settings
    M->>SM: run()
    SM->>L: migrateMedia(db, store)
    loop each media row with an absolute path
        L->>S: importLegacyFile(absolutePath, itemId)
        S-->>L: relative storage key (encrypted file)
        L->>D: update file_path = key
    end
    SM->>S: purgeTemp(), collectGarbage(referenced keys)
    M->>M: runApp(ProviderScope)
```

Legacy: ADR-017 (D-76..D-80)
