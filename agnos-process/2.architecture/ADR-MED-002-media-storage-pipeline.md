# ADR-MED-002: Media storage pipeline

## Status
Accepted

## Context
Motivating requirements: RQ-MED-005 (media deleted with their item), RQ-MED-006 (no orphan file after form save or
discard), RQ-MED-007 (photo compression), RQ-SEC-002 (private storage location), RQ-SEC-003 (media encryption at
rest), RQ-SEC-004 (decrypted temporary copies). Builds on ADR-MED-001 (media acquisition), DEC-DAT-011 (relative
storage key) and ADR-DAT-001 (encrypted database, keystore). Image display is UI-affecting and keeps the
broken-image placeholder of the design system (ADR-NFR-003, DEC-DOS-004). Design system since PLAN-MIG-005: ADR-DSN-001 (FTR-DSN-001, RQ-DSN-001), which takes its global values from DEC-DOS-004.

In v1.0 media handling was spread across the presentation layer:
- `MediaStorageServiceImpl.copyMediaToAppStorage()` copied the picked file as-is (full camera resolution, often
  4-12 MB) into `<Documents>/media/<itemId>/`.
- Widgets read files directly with `Image.file(File(filePath))`; the PDF and ZIP services used
  `File(path).readAsBytes()`.
- No file was ever deleted: deleting an item, removing or replacing a photo, or abandoning a form left orphan files.
- Files were plaintext while the database is SQLCipher-encrypted (RQ-DAT-002): invoices, serial numbers and photos
  of the home were readable by any process, and on Windows they sat in the user's Documents folder.

RQ-MED-011 (orphan media removal at startup) and RQ-MED-012 (photo thumbnail generation), written from the code by PLAN-MIG-002 (RQ-MIG-008), state the requirements behind the startup garbage collection and the thumbnail encoding decided here.

## Decision

### DEC-MED-007: Single encrypted media store
- **Statement**: The application SHALL expose a domain interface `MediaStore` (import, duplicate, read, readThumbnail, exportToTemp, delete, deleteItemFolder, purgeTemp, collectGarbage), implemented by `EncryptedMediaStore` composed of `MediaPaths`, `PhotoProcessor` and `MediaCipher`, for exclusive ownership of media bytes.
- **Rationale**: One place to change storage, encryption or layout. `PhotoProcessor` (pure Dart `image` package in `Isolate.run`) bakes orientation, resizes the longest edge to 2560 px at JPEG quality 85 and builds a 320 px thumbnail at quality 80; when a user photo import cannot be decoded, `EncryptedMediaStore` rejects it with `UnsupportedPhotoException` and stores nothing (RQ-MED-007, TASK-MIG-021), while legacy and restored photos, imported without recompression, keep their original bytes. `MediaCipher` writes AES-256-GCM files: `FLM1` magic (4 bytes) + random nonce (12 bytes) + ciphertext + MAC (16 bytes). Layout `media/<itemId>/<uuid>.<ext>` plus `<uuid>.thumb` for photos; the extension is kept so the opener (DEC-NFR-021) and the ZIP export restore meaningful names.

### DEC-MED-008: Dedicated keystore media key
- **Statement**: The keystore service SHALL expose a second random 256-bit key, `flutins_media_encryption_key`, independent of the SQLCipher key, for media encryption.
- **Rationale**: The backup (ADR-BCK-001) can re-encrypt media without exposing the database key. Stored through `flutter_secure_storage` (Android Keystore, Windows DPAPI). `cryptography_flutter` provides the platform AES-GCM on Android; Windows uses the pure-Dart implementation.

### DEC-MED-009: Decrypting image provider
- **Statement**: The presentation layer SHALL use an `EncryptedMediaImage` `ImageProvider` keyed by `(storageKey, thumbnail)` in place of every `Image.file` for displaying media.
- **Rationale**: Equality on the key lets Flutter's `ImageCache` avoid decrypting twice; the existing broken-image `errorBuilder` is kept.

### DEC-MED-010: Event-driven media file lifecycle
- **Statement**: The application SHALL apply event-driven file deletion (item deletion through `DeleteItemsUseCase`, form save and discard through `MediaEditSession`, startup `purgeTemp` then `collectGarbage` before `runApp`) for media lifecycle management (RQ-MED-005, RQ-MED-006).
- **Rationale**: Item deletion removes rows in a transaction then each item folder; a saved form deletes `(original keys ∪ imported keys) − saved keys`; a discarded form deletes imported keys; startup garbage collection removes any unreferenced file left by a crash or kill during an edit session, when no edit session can be in progress.

### DEC-MED-011: Temporary decrypted media copies
- **Statement**: The media store SHALL expose `exportToTemp()` copies in `<Temp>/flutins_tmp/` for share, open and save-as operations, while the PDF and ZIP services receive bytes from `read()` (RQ-SEC-004).
- **Rationale**: No consumer touches the media folder directly; temporary copies are purged at each start.

### DEC-MED-012: Image picker resolution hints
- **Statement**: The media picker SHALL apply `maxWidth`/`maxHeight = 2560` and `imageQuality = 85` to `image_picker` calls for early photo downscaling (RQ-MED-007).
- **Rationale**: Effective on Android, where it also converts HEIC to JPEG; `PhotoProcessor` then normalises on every platform.

## Consequences
- Easier: one place to change storage, encryption or layout; consumers only know keys.
- Harder: images cannot be shown with `Image.file`; every display decrypts (mitigated by thumbnails and the image
  cache). Pure-Dart AES on Windows is slower than native, acceptable for JPEGs of about 0.5-1.5 MB after
  compression.
- Constrained: tests inject a `MediaPaths` pointing to a temporary directory and the cipher key.
- New dependencies: `cryptography`, `cryptography_flutter`, `image` (direct; previously transitive).
- As implemented: `MediaStore` also exposes `importBytes` and `tempDirectoryPath`; `PhotoProcessor` additionally
  provides the 1600 px report size used by DEC-EXP-014. No explicit `cryptography_flutter` enable call was found
  in `lib/` (the plugin is a declared dependency).

## Alternatives Considered
- Media as BLOBs inside the SQLCipher database: rejected, very large database file, slow backups of the whole file,
  memory pressure when loading rows.
- `pointycastle` for AES-GCM: rejected, no native acceleration on Android; `cryptography` with
  `cryptography_flutter` offers it with a simpler async API.
- Plain files in the private support directory: rejected, Android backups, rooted devices and Windows profile
  access still expose them; RQ-SEC-003 asks for encryption.
- `flutter_image_compress`: rejected, no Windows implementation.

## Diagram

```mermaid
classDiagram
    class MediaStore {
        <<interface>>
        +importFile(sourcePath, itemId, type) Future~String~
        +importLegacyFile(absolutePath, itemId) Future~String~
        +duplicate(storageKey, targetItemId) Future~String~
        +read(storageKey) Future~Uint8List~
        +readThumbnail(storageKey) Future~Uint8List~
        +exportToTemp(storageKey, fileName) Future~String~
        +delete(storageKeys) Future~void~
        +deleteItemFolder(itemId) Future~void~
        +purgeTemp() Future~void~
        +collectGarbage(referencedKeys) Future~int~
    }
    class EncryptedMediaStore
    class MediaPaths {
        +String mediaFolderName$
        +String tempFolderName$
        +String thumbnailSuffix$
    }
    class PhotoProcessor {
        +int storedMaxEdge$
        +int thumbnailMaxEdge$
        +int reportMaxEdge$
    }
    class MediaCipher {
        +List~int~ magic$
        +int nonceLength$
        +int macLength$
    }
    class EncryptedMediaImage {
        +MediaStore store
        +String storageKey
        +bool thumbnail
    }
    class MediaEditSession {
        +registerOriginal(keys) void
        +importFile(sourcePath, itemId, type) Future~String~
        +commit(savedKeys) Future~void~
        +discard() Future~void~
    }
    class DeleteItemsUseCase
    EncryptedMediaStore ..|> MediaStore
    EncryptedMediaStore *-- MediaPaths
    EncryptedMediaStore *-- PhotoProcessor
    EncryptedMediaStore *-- MediaCipher
    EncryptedMediaImage --> MediaStore : read
    MediaEditSession --> MediaStore : import, delete
    DeleteItemsUseCase --> MediaStore : deleteItemFolder
```

```mermaid
sequenceDiagram
    participant F as ItemFormController
    participant E as MediaEditSession
    participant S as EncryptedMediaStore
    participant P as PhotoProcessor
    participant C as MediaCipher
    F->>E: importFile(picked path)
    E->>S: importFile(sourcePath, itemId, photo)
    S->>P: normalise (orient, 2560 px, JPEG 85) + thumbnail 320 px
    P-->>S: photo bytes, thumbnail bytes
    S->>C: encrypt (FLM1 + nonce + ciphertext + MAC)
    S-->>E: storage key itemId/uuid.jpg
    alt form saved
        F->>E: commit(saved keys)
        E->>S: delete((original ∪ imported) − saved)
    else form discarded
        F->>E: discard()
        E->>S: delete(imported keys)
    end
```

```mermaid
flowchart LR
    P["Picker"] --> I["MediaStore.importFile"]
    I -->|photo| PP["PhotoProcessor"]
    I -->|document| C
    PP --> C["MediaCipher AES-256-GCM"]
    C --> F[("Support/media/itemId/uuid.ext")]
    F --> R["read / readThumbnail"]
    R --> IMG["EncryptedMediaImage"]
    R --> PDF["PDF and ZIP services"]
    F --> T["exportToTemp: Temp/flutins_tmp"]
    T --> SH["Share / Open / Save as"]
```

Legacy: ADR-019 (D-85..D-90)
