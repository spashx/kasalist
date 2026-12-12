<!-- Generated with Claude Code -->

# ADR-020: Encrypted Backup and Restore (RQ-BCK-001, RQ-BCK-002, RQ-BCK-003, RQ-BCK-004)

## Status

Accepted

---

## Context

The database key and the media key are random, device-specific and stored in the OS keystore
(RQ-SEC-001, ADR-019 D-86). They cannot be exported. Losing the device -- the very event the
inventory must document -- therefore destroys the inventory. RQ-BCK-001..004 require a portable,
password-protected backup that can be restored on another device.

Constraints:
- Inventories may hold hundreds of photos (hundreds of MB): the backup must be produced and read
  **file by file**, never fully in memory.
- A wrong password must be detected **before** any data is touched (RQ-BCK-003).
- A failure during restore must leave the current data unchanged (RQ-BCK-003).

---

## Decision

### D-91 -- Container format `.flutinsbackup`

A ZIP archive (stored, no compression -- content is already encrypted/compressed) with:

| Entry | Content |
|---|---|
| `manifest.json` | Plaintext: `format: "flutins-backup"`, `formatVersion: 1`, `createdAt`, `appVersion`, `itemCount`, `mediaCount`, `kdf: {algorithm: "PBKDF2-HMAC-SHA256", iterations, salt(base64)}`, `cipher: "AES-256-GCM"`, `verifier` (base64 of the encryption of the constant `"flutins-backup-v1"`). |
| `data.enc` | AES-GCM encryption of a JSON document: items, tags, item_tags, custom properties, media rows and settings (except `appLockEnabled`, which is device-specific). |
| `media/<storageKey>.enc` | Each media file (and nothing else), decrypted with the device media key and re-encrypted with the backup key. Thumbnails are not included; they are regenerated on restore. |

Each encrypted entry uses the `FLM1` format of ADR-019 D-85 with its own random nonce.

### D-92 -- Key derivation

PBKDF2-HMAC-SHA256, **600,000 iterations** (OWASP Password Storage Cheat Sheet recommendation
for PBKDF2-HMAC-SHA256), 16-byte random salt, 256-bit output; computed in a background isolate.
Iterations are stored in the manifest so the parameter can evolve without breaking old backups.
Minimum password length: 8 characters, entered twice (RQ-BCK-001).

### D-93 -- Backup flow

`BackupService.createBackup(password) -> String tempPath` writes the archive into
`<Temp>/flutins_tmp/` (streamed with `archive`'s `OutputFileStream`), then the UI offers
**Share** (`share_plus`, any size, any platform) and **Save as** (Windows: native dialog returns a
path, the file is copied; Android: `file_picker.saveFile(bytes: ...)`, which requires the bytes
in memory -- acceptable for typical inventories, Share remains available for very large ones).
On success `AppSettings.lastBackupAt` is set (RQ-BCK-004).

### D-94 -- Restore flow (all-or-nothing)

1. Read `manifest.json`; reject unknown `format`/`formatVersion` -> *invalid file* error.
2. Derive key; decrypt `verifier` -> mismatch = *wrong password* error. Nothing touched yet.
3. Decrypt `data.enc`, parse and validate JSON (schema version, referential integrity).
4. Decrypt each media entry and re-import it with the device media key into a **staging**
   folder `<Support>/media_restore/`.
5. In one database transaction: delete all rows of all tables, insert the backup rows.
6. Swap folders: `media` -> `media_old`, `media_restore` -> `media`, delete `media_old`.
7. Any exception in steps 1-5 deletes the staging folder and rethrows: the current DB and media
   are untouched. Step 6 is a pair of renames on the same volume.

### D-95 -- Reminder

`backupReminderProvider` = `itemCount > 0 && (lastBackupAt == null || now - lastBackupAt > 30 days)`.
The main screen shows a dismissible-for-the-session banner with a "Back up now" action.

### Alternatives considered

| Option | Outcome |
|---|---|
| Copy the SQLCipher DB file + export its key wrapped by the password | Rejected: schema-coupled, exposes the DB key, media still need separate handling. |
| Argon2id | Rejected for now: the pure-Dart implementation is slow on Windows and its memory cost is hard to bound on low-end Android; PBKDF2 parameters follow OWASP. |
| One single encrypted blob | Rejected: requires the whole inventory in memory. |

---

## Consequences

- **Easier:** the user can keep the backup anywhere (USB key, e-mail, cloud drive) without
  trusting that location.
- **Harder:** a forgotten password makes the backup unrecoverable (stated in the UI).
- **Constrained:** the JSON dump must evolve with the schema; `formatVersion` gates it.
- **Tests:** round-trip (create -> restore into an empty DB) with media; wrong password; corrupted
  `data.enc` (MAC failure) leaves existing data intact; unknown format rejected.

---

## Diagram

```mermaid
sequenceDiagram
    participant U as User
    participant B as BackupService
    participant DB as AppDatabase
    participant MS as MediaStore
    participant Z as .flutinsbackup (ZIP)
    U->>B: restore(file, password)
    B->>Z: read manifest.json
    B->>B: PBKDF2(password, salt, 600k) -> key
    B->>B: decrypt verifier
    alt wrong password / invalid
        B-->>U: error, nothing changed
    else ok
        B->>Z: decrypt data.enc -> JSON
        loop each media entry
            B->>MS: re-encrypt into media_restore/
        end
        B->>DB: transaction: delete all + insert backup rows
        B->>MS: swap media_restore -> media
        B-->>U: restored
    end
```
