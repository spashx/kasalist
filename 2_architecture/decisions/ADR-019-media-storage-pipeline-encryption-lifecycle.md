<!-- Generated with Claude Code -->

# ADR-019: Media Storage Pipeline -- Compression, Encryption at Rest and File Lifecycle (RQ-MED-005, RQ-MED-006, RQ-MED-007, RQ-SEC-002, RQ-SEC-003, RQ-SEC-004)

## Status

Accepted

---

## Context

In v1.0 media handling is spread across the presentation layer:

- `MediaStorageServiceImpl.copyMediaToAppStorage()` copies the picked file as-is (full camera
  resolution, often 4-12 MB) into `<Documents>/media/<itemId>/`.
- Widgets read the file directly with `Image.file(File(filePath))`; the PDF and ZIP services do
  the same with `File(path).readAsBytes()`.
- No file is ever deleted (ISS-006): deleting an item, removing or replacing a photo, or
  abandoning a form leaves orphan files.
- Files are **plaintext**, while the database is SQLCipher-encrypted (RQ-DAT-002): invoices,
  serial numbers and photos of the home are readable by any process, and on Windows they sit in
  the user's Documents folder.

---

## Decision

### D-85 -- A single `MediaStore` owns every media byte

Domain interface (`lib/domain/services/media_store.dart`):

```dart
abstract interface class MediaStore {
  Future<String> importFile(String sourcePath, {required String itemId, required MediaType type});
  Future<String> importLegacyFile(String absolutePath, {required String itemId}); // ADR-017 D-78
  Future<String> duplicate(String storageKey, {required String targetItemId});
  Future<Uint8List> read(String storageKey);
  Future<Uint8List> readThumbnail(String storageKey);   // photos only; falls back to read()
  Future<String> exportToTemp(String storageKey, {required String fileName}); // decrypted copy
  Future<void> delete(Iterable<String> storageKeys);
  Future<void> deleteItemFolder(String itemId);
  Future<void> purgeTemp();
  Future<int> collectGarbage(Set<String> referencedKeys);
}
```

Implementation `EncryptedMediaStore` (`lib/data/media/`) composed of three single-purpose
collaborators, each unit-tested:

| Collaborator | Responsibility |
|---|---|
| `MediaPaths` | Resolves `<Support>/media` (root) and `<Temp>/flutins_tmp`; converts key <-> file (`/`-separated keys). |
| `PhotoProcessor` | Pure Dart (`image` package) in `Isolate.run`: decode, `bakeOrientation`, resize longest edge to `2560` px, encode JPEG quality `85`; thumbnail `320` px quality `80`. If decoding fails (unsupported format) the original bytes are kept unchanged. |
| `MediaCipher` | AES-256-GCM (`cryptography` package). File format: `"FLM1"` magic (4 bytes) + nonce (12 bytes) + ciphertext + MAC (16 bytes). Random nonce per file. |

Storage layout: `media/<itemId>/<uuid>.<ext>` and, for photos, `media/<itemId>/<uuid>.thumb`.
The original extension is kept in the key so that the opener (ADR-016 D-71) and the ZIP export
can restore a meaningful file name.

### D-86 -- Media encryption key

A second 256-bit random key, `flutins_media_encryption_key`, is generated and stored by the
existing `KeystoreService` (Android Keystore / Windows DPAPI through `flutter_secure_storage`).
It is independent from the SQLCipher key so that the backup (ADR-020) can re-encrypt media without
exposing the database key. On Android, `cryptography_flutter` is enabled at startup to use the
platform AES-GCM implementation; Windows uses the pure-Dart implementation.

### D-87 -- Image display goes through an `ImageProvider`

`EncryptedMediaImage(store, storageKey, {thumbnail})` extends `ImageProvider` and decodes the
decrypted bytes; equality is `(storageKey, thumbnail)`, so Flutter's `ImageCache` avoids
decrypting twice. All `Image.file` usages are replaced by `Image(image: EncryptedMediaImage(...))`
with the existing broken-image `errorBuilder`.

### D-88 -- File lifecycle

| Event | Action |
|---|---|
| Item(s) deleted (RQ-MED-005) | `DeleteItemsUseCase`: delete rows (transaction), then `deleteItemFolder(itemId)` for each id. |
| Form saved (RQ-MED-006) | `MediaEditSession` in `ItemFormController` tracks `originalKeys` and `importedKeys`; after a successful save it deletes `(originalKeys ∪ importedKeys) − savedKeys`. |
| Form discarded (RQ-MED-006) | `MediaEditSession.discard()` deletes `importedKeys`. |
| Application start | `purgeTemp()` (RQ-SEC-004), then `collectGarbage(keys referenced by the DB)` removes any file or item folder under the media root that is not referenced (crash or kill during an edit session). Runs before `runApp`, so no edit session can be in progress. |

### D-89 -- Decrypted copies

Share, open and save-as operate on `exportToTemp()` copies in `<Temp>/flutins_tmp/` (RQ-SEC-004).
The PDF and ZIP services receive bytes from `read()` and never touch the media folder directly.

### D-90 -- Picker hints

`image_picker` is called with `maxWidth/maxHeight = 2560` and `imageQuality = 85` (effective on
Android, where it also converts HEIC to JPEG); `PhotoProcessor` then normalises on every platform.

### Alternatives considered

| Option | Outcome |
|---|---|
| Store media as BLOBs inside the SQLCipher database | Rejected: large DB file (hundreds of MB), slow backups of the whole file, memory pressure when loading rows. |
| `pointycastle` for AES-GCM | Rejected: no native acceleration on Android; `cryptography` + `cryptography_flutter` offers it with a simpler async API. |
| Plain files in the private support directory, no encryption | Rejected: Android backups / rooted devices and Windows user-profile access still expose the files; RQ-SEC-003 asks for encryption. |
| `flutter_image_compress` | Rejected: no Windows implementation. |

---

## Consequences

- **Easier:** one place to change storage, encryption or layout; consumers only know keys.
- **Harder:** images cannot be shown with `Image.file`; every display decrypts (mitigated by
  thumbnails and the image cache). Pure-Dart AES on Windows is slower than native (acceptable for
  JPEGs of ~0.5-1.5 MB after compression).
- **Constrained:** all paths in tests use an injected `MediaPaths` pointing to a temporary
  directory; the cipher key is injected.
- **New dependencies:** `cryptography`, `cryptography_flutter`, `image` (direct; already a
  transitive dependency).

---

## Diagram

```mermaid
flowchart LR
    P["Picker (camera / gallery / file)"] --> I["MediaStore.importFile"]
    I -->|photo| PP["PhotoProcessor<br/>orient + 2560px + JPEG85<br/>thumbnail 320px"]
    I -->|document| C
    PP --> C["MediaCipher<br/>AES-256-GCM"]
    C --> F[("Support/media/&lt;itemId&gt;/&lt;uuid&gt;.ext(.thumb)")]
    F --> R["MediaStore.read / readThumbnail"]
    R --> IMG["EncryptedMediaImage<br/>(ImageCache)"]
    R --> PDF["PDF / ZIP services"]
    F --> T["exportToTemp -> Temp/flutins_tmp"]
    T --> SH["Share / Open / Save as"]
    subgraph Lifecycle
        D1["DeleteItemsUseCase"] --> F
        D2["MediaEditSession save/discard"] --> F
        D3["Startup: purgeTemp + collectGarbage"] --> F
    end
```
