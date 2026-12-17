# ADR-BCK-001: Portable inventory backup

## Status
Accepted

## Context
Motivating requirements: RQ-BCK-001 (password-protected backup creation), RQ-BCK-002 (restore on another device),
RQ-BCK-003 (wrong password and failure leave data unchanged), RQ-BCK-004 (backup reminder). The backup screen and
reminder banner are UI-affecting and follow the design system (ADR-NFR-003, DEC-DOS-004). Design system since PLAN-MIG-005: ADR-DSN-001 (FTR-DSN-001, RQ-DSN-001), which takes its global values from DEC-DOS-004.

The database key and the media key are random, device-specific and stored in the OS keystore (RQ-SEC-001,
DEC-DAT-003, DEC-MED-008). They cannot be exported. Losing the device, the very event the inventory must document,
therefore destroys the inventory.

Constraints:
- Inventories may hold hundreds of photos (hundreds of MB): the backup is produced and read file by file, never
  fully in memory.
- A wrong password must be detected before any data is touched (RQ-BCK-003).
- A failure during restore must leave the current data unchanged (RQ-BCK-003).

RQ-BCK-005 (backup reminder dismissal) and RQ-BCK-006 (interrupted restoration recovery), written from the code by PLAN-MIG-002 (RQ-MIG-008), state the requirements behind the session dismissal of the reminder and the crash-safe restore protocol decided here.

## Decision

### DEC-BCK-001: Encrypted ZIP backup container
- **Statement**: The backup service SHALL use a stored (uncompressed) ZIP container `.flutinsbackup` holding a plaintext `manifest.json` (format, version, counts, KDF parameters, cipher, password verifier), an encrypted `data.enc` JSON dump and one re-encrypted `media/<storageKey>.enc` entry per media file, for portable backups.
- **Rationale**: Content is already compressed or encrypted; each encrypted entry reuses the `FLM1` format of DEC-MED-007 with its own nonce; settings are included except the device-specific `appLockEnabled`; thumbnails are excluded and regenerated on restore.

### DEC-BCK-002: PBKDF2 password key derivation
- **Statement**: The backup service SHALL apply PBKDF2-HMAC-SHA256 with 600,000 iterations, a 16-byte random salt and a 256-bit output, computed in a background isolate, for deriving the backup key from a password of at least 8 characters entered twice (RQ-BCK-001).
- **Rationale**: OWASP Password Storage Cheat Sheet recommendation for PBKDF2-HMAC-SHA256; iterations are stored in the manifest so the parameter can evolve without breaking old backups.

### DEC-BCK-003: Temporary-file backup export
- **Statement**: The backup service SHALL expose `createBackup(password)` writing the streamed archive into `<Temp>/flutins_tmp/`, then offered by the UI through Share and Save as, for backup delivery (RQ-BCK-001).
- **Rationale**: Share (`share_plus`) works for any size on every platform; Save as uses the native dialog on Windows and `file_picker.saveFile(bytes:)` on Android, which needs the bytes in memory (acceptable for typical inventories). On success `AppSettings.lastBackupAt` is set (RQ-BCK-004).

### DEC-BCK-004: Staged all-or-nothing restore
- **Statement**: The backup service SHALL apply a staged restore (manifest check, verifier decryption, data validation, media staging in `<Support>/media_restore/`, single database transaction, folder swap) for all-or-nothing restoration (RQ-BCK-002, RQ-BCK-003).
- **Rationale**: Unknown format or version is rejected as an invalid file; a verifier mismatch is a wrong password; both are detected before anything is touched; any exception before the swap deletes the staging folder and rethrows.

### DEC-BCK-005: 30-day backup reminder banner
- **Statement**: The main screen SHALL expose a session-dismissible backup reminder with a "Back up now" action, shown when the inventory is not empty and the last backup is missing or older than 30 days, for backup prompting (RQ-BCK-004).
- **Rationale**: The reminder rule is a pure domain function, testable without UI.

## Consequences
- Easier: the user can keep the backup anywhere (USB key, e-mail, cloud drive) without trusting that location.
- Harder: a forgotten password makes the backup unrecoverable (stated in the UI).
- Constrained: the JSON dump must evolve with the schema; `formatVersion` gates it.
- Tests: round trip (create then restore into an empty database) with media; wrong password; corrupted `data.enc`
  (MAC failure) leaves existing data intact; unknown format rejected.
- As implemented (`lib/data/backup/`): the restore is made crash-safe by `RestoreRecovery`: after media staging, a
  marker file `restore_pending.json` with a random `restoreId` is written, the folders are swapped
  (`media` -> `media_old`, `media_restore` -> `media`), then the database transaction commits and stores the id;
  a failed transaction rolls the swap back. `StartupMaintenance` calls `recoverInterruptedRestore()` at each start.
  A manifest iteration count above `BackupFormat.maxIterations` is rejected. The reminder rule is
  `isBackupReminderDue` (`lib/domain/services/backup_reminder.dart`), the banner is `BackupReminderCard`.

## Alternatives Considered
- Copy of the SQLCipher database file with its key wrapped by the password: rejected, schema-coupled, exposes the
  database key, media still need separate handling.
- Argon2id: rejected for now, the pure-Dart implementation is slow on Windows and its memory cost is hard to bound
  on low-end Android; PBKDF2 parameters follow OWASP.
- One single encrypted blob: rejected, requires the whole inventory in memory.

## Diagram

```mermaid
classDiagram
    class BackupService {
        <<interface>>
        +createBackup(String password) Future~String~
        +readManifest(String path) Future~BackupManifest~
        +restore(String path, String password) Future~void~
    }
    class BackupServiceImpl {
        +int iterations
        +deriveCipher(password, salt, iterations)$ Future~MediaCipher~
    }
    class BackupManifest
    class BackupFormat {
        +String formatName$
        +int formatVersion$
        +int productionIterations$
        +String verifierText$
    }
    class RestoreRecovery {
        +writeMarker(String restoreId) Future~void~
        +swapIn() Future~void~
        +rollbackSwap() Future~void~
        +recoverInterruptedRestore() Future~void~
    }
    class BackupWrongPasswordException
    class BackupInvalidFileException
    class MediaCipher
    BackupServiceImpl ..|> BackupService
    BackupServiceImpl --> BackupFormat
    BackupServiceImpl --> RestoreRecovery
    BackupServiceImpl --> MediaCipher
    BackupService --> BackupManifest
    BackupServiceImpl ..> BackupWrongPasswordException : throws
    BackupServiceImpl ..> BackupInvalidFileException : throws
```

```mermaid
sequenceDiagram
    participant U as User
    participant B as BackupServiceImpl
    participant Z as Backup archive
    participant R as RestoreRecovery
    participant DB as AppDatabase
    U->>B: restore(path, password)
    B->>Z: read manifest.json
    B->>B: PBKDF2(password, salt, iterations) -> key
    B->>B: decrypt verifier
    alt wrong password or invalid file
        B-->>U: error, nothing changed
    else valid
        B->>Z: decrypt data.enc -> JSON, validate
        loop each media entry
            B->>B: decrypt, re-encrypt with device key into media_restore
        end
        B->>R: writeMarker(restoreId)
        B->>R: swapIn()
        B->>DB: transaction: delete all, insert backup rows, store restoreId
        alt transaction fails
            B->>R: rollbackSwap()
            B-->>U: error, data unchanged
        else committed
            B->>R: deleteOld(), deleteMarker()
            B-->>U: restored
        end
    end
```

Legacy: ADR-020 (D-91..D-95)
