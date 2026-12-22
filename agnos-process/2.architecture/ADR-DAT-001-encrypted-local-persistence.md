# ADR-DAT-001: Encrypted local persistence

## Status
Accepted

## Context
RQ-DAT-001 mandates a local SQLite3 database. RQ-DAT-002 mandates that the database be encrypted by default. RQ-SEC-001 mandates a device-specific, automatically generated encryption key managed by the OS keystore, with no password prompt at launch (baseline decision DEC-NFR-001). The application targets Windows and Android (RQ-NFR-001), so every technology choice must compile and work on both platforms. Code generation already runs through `build_runner` for Riverpod (DEC-NFR-007), and domain entities must stay free of persistence types (DEC-NFR-009).

Requirements motivating the decisions: RQ-DAT-001, RQ-DAT-002, RQ-SEC-001, RQ-NFR-001.

The data layer was implemented and verified on 2026-03-25 (Drift, SQLCipher and `KeystoreService` in place, 19 tests passing at that date).

## Decision

### DEC-DAT-001: Drift ORM over SQLite
- **Statement**: The data layer SHALL use Drift (`drift`, `drift_dev`, `drift/native.dart`) as a type-safe ORM over SQLite for local persistence (RQ-DAT-001).
- **Rationale**: Drift supports Android and Windows through one `NativeDatabase` code path; generated DAOs and tables give compile-time type safety; `NativeDatabase.createInBackground` runs the database on a background isolate, keeping the UI responsive; `drift_dev` fits the existing `build_runner` pipeline (DEC-NFR-007).

### DEC-DAT-002: SQLCipher engine for page encryption
- **Statement**: The data layer SHALL use SQLCipher (through `sqlcipher_flutter_libs`) as the only SQLite engine on Android and Windows for transparent AES-256 page-level database encryption (RQ-DAT-002).
- **Rationale**: SQLCipher encrypts transparently, needing only `PRAGMA key`; the package ships pre-compiled Android and Windows binaries (no C++ build from source); page-level encryption keeps partial reads secure and also encrypts the journal, unlike whole-file encryption.

### DEC-DAT-003: flutter_secure_storage keystore adapter
- **Statement**: The `KeystoreService` SHALL use `flutter_secure_storage` to generate once, persist and retrieve the 256-bit database key in the OS keystore for transparent key management (RQ-SEC-001).
- **Rationale**: On Android it uses the Android Keystore (secret bound to device hardware, protected against off-device extraction); on Windows it uses DPAPI (secret bound to the user account); neither needs a user password; the key is generated with `Random.secure()` and reused at every launch.

### DEC-DAT-004: Database opening before first frame
- **Statement**: The `main()` function SHALL apply an opening of the encrypted database before `runApp()`, injected into the Riverpod `ProviderScope` with `appDatabaseProvider.overrideWithValue(...)`, for availability of the database from the first frame (RQ-DAT-001, RQ-SEC-001).
- **Rationale**: No frame is rendered while the database is unavailable, avoiding async loading states for a fundamental dependency; a `ProviderScope` override is the idiomatic Riverpod way to inject a pre-built singleton (DEC-NFR-007) and lets tests supply an in-memory instance.

## Consequences
- DEC-DAT-001: `drift` and `drift_dev` are dependencies; tables, DAOs and database classes are regenerated after schema changes with `build_runner build --delete-conflicting-outputs`; Drift row types are separated from domain entities by mappers in the data layer (DEC-DAT-007). Schema migrations must be versioned from day one (done in ADR-DAT-004).
- DEC-DAT-002: `sqlite3_flutter_libs` must NOT be added (only one SQLite binary in the dependency graph); `PRAGMA key` is the first statement of the `setup` callback of `createInBackground`. Amended by DEC-DAT-009 (ADR-DAT-003): on Android the `open.overrideFor()` library override is passed as the `isolateSetup` callback so that the background isolate loads `libsqlcipher.so`. `sqlcipher_flutter_libs` is held at `^0.6.0` (v0.7.0 ships no native library).
- DEC-DAT-003: `KeystoreService` is the single component that reads or writes keystore entries. If the keystore entry is deleted (device wipe, account change) the database is unreadable; the risk is covered later by the encrypted backup of ADR-BCK-001. Extended by DEC-MED-008: the same service also holds an independent media encryption key.
- DEC-DAT-004: `main()` is `async` and calls `WidgetsFlutterBinding.ensureInitialized()` first; widget tests that reach the database override `appDatabaseProvider` with an in-memory `AppDatabase`. The start-up order is extended by DEC-DAT-012 (legacy file relocation) and DEC-MED-010 (temporary purge and media garbage collection before `runApp`).

| Decision | Risk | Mitigation |
|---|---|---|
| DEC-DAT-001 | Schema migration complexity as the app grows | Versioned `schemaVersion` and migration steps |
| DEC-DAT-002 | `PRAGMA key` applied at the wrong moment corrupts the database | Key applied as the first statement of `setup` |
| DEC-DAT-003 | Key loss makes the database unreadable | Documented; encrypted backup (ADR-BCK-001) |
| DEC-DAT-004 | Slow start-up if opening is slow | Background isolate through `createInBackground` |

## Alternatives Considered
- Whole-file encryption (for example AES-CBC over the database file) instead of SQLCipher (DEC-DAT-002): rejected, partial reads and the journal would not be protected.
- Plain SQLite binary (`sqlite3_flutter_libs`) next to SQLCipher (DEC-DAT-002): rejected, only one SQLite binary may be present.
- Async database provider with loading states (DEC-DAT-004): rejected, a fundamental dependency should be ready before the first frame.

## Diagram

Static view: persistence and key-management types (`lib/data/`).

```mermaid
classDiagram
    class KeystoreService {
        -String _storageKey
        +getOrCreateEncryptionKey() Future~String~
    }
    class FlutterSecureStorage {
        <<external>>
    }
    class AppDatabase {
        +int schemaVersion
    }
    class NativeDatabase {
        <<external>>
        +createInBackground(file, setup)
    }
    class Items
    class Tags
    class ItemTags
    class ItemCustomProperties
    class MediaAttachments
    KeystoreService --> FlutterSecureStorage : Keystore or DPAPI
    AppDatabase --> NativeDatabase : SQLCipher executor
    AppDatabase *-- Items
    AppDatabase *-- Tags
    AppDatabase *-- ItemTags
    AppDatabase *-- ItemCustomProperties
    AppDatabase *-- MediaAttachments
```

Dynamic view: key retrieval and database opening at start-up (DEC-DAT-003, DEC-DAT-004).

```mermaid
sequenceDiagram
    participant M as main()
    participant KS as KeystoreService
    participant OS as OS Keystore (Keystore / DPAPI)
    participant DF as createEncryptedDatabase
    participant DB as AppDatabase (SQLCipher)
    participant RV as ProviderScope
    M->>KS: getOrCreateEncryptionKey()
    KS->>OS: read(flutins_db_encryption_key)
    OS-->>KS: null (first launch)
    KS->>KS: generate 256-bit key with Random.secure()
    KS->>OS: write(flutins_db_encryption_key, key)
    KS-->>M: encryptionKey
    M->>DF: createEncryptedDatabase(encryptionKey)
    DF->>DB: NativeDatabase.createInBackground(file, setup: PRAGMA key)
    DB-->>DF: AppDatabase
    DF-->>M: database
    M->>RV: ProviderScope(overrides: appDatabaseProvider.overrideWithValue(database))
    RV-->>M: FlutinsApp running
```

Legacy: ADR-003 (D-12..D-15)
