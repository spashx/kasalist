# ADR-MED-003: External file intake

## Status
Accepted

## Context
Files could only enter an item through the item form pickers (RQ-MED-001, RQ-MED-003, RQ-MED-008): moving an
invoice received by e-mail on Android, or a photo from the Windows file explorer, needed several steps through
the file system. Two requirements of session YOL ask for direct intake:

| Requirement | Need |
|---|---|
| RQ-MED-013 | On Android, receive images and PDF files shared by another application; after unlocking (RQ-SEC-005) let the user choose a new item or an existing item; images become photos (RQ-MED-007), PDF files documents |
| RQ-MED-014 | On Windows, files dropped onto the item form become photos (images) or documents (other files) |

Forces:
- Every stored file must go through the encrypted media store (RQ-SEC-003, ADR-MED-002 DEC-MED-007) and the photo
  normalisation that rejects undecodable images (RQ-MED-007); the files imported by an open form are tracked by
  `MediaEditSession` and deleted when the form is discarded (RQ-MED-006, DEC-MED-010).
- The app lock overlay keeps the navigator mounted but offstage while locked (RQ-SEC-005, DEC-SEC-003): a sheet
  shown while locked would be invisible.
- Recognition is gated by platform through injectable providers (RQ-OCR-007, DEC-OCR-003) so that tests run on
  Linux; the same testability is needed here.
- Flutter is pinned at 3.44 (pubspec.lock `flutter: ">=3.44.0"`): `desktop_drop` 0.9.x needs Flutter >=3.47.7.
- The Android activity is `singleTop` with `taskAffinity=""`; `receive_sharing_intent` documents `singleTask` to
  deliver a new share to the running activity instead of creating a second instance (a second Flutter engine would
  reopen the encrypted database).
- `receive_sharing_intent` copies a shared `content://` file into the application cache directory and returns that
  copy's path (FileDirectory.kt, `File(context.cacheDir, fileName)`): the plaintext copy is the user's own file,
  not a decrypted copy of stored media (RQ-SEC-004 does not govern it), but it should not outlive the import.

Requirements motivating the decisions: RQ-MED-013, RQ-MED-014, with RQ-MED-001, RQ-MED-003, RQ-MED-006, RQ-MED-007,
RQ-MED-008, RQ-SEC-003, RQ-SEC-005. Design system: the sheet, the item picker and the drop highlight take their
visual values from ADR-DSN-001 (RQ-DSN-001).

## Decision

### DEC-MED-013: Platform-bound shared file source
- **Statement**: The application SHALL expose a domain `SharedFileSource` interface (initial files, stream of
  incoming file lists, release of consumed files) bound by a keep-alive Riverpod provider to a
  `receive_sharing_intent` implementation on Android and to an empty implementation elsewhere, for the reception
  of shared files (RQ-MED-013).
- **Rationale**: Mirrors the recognition services (DEC-OCR-003): the presentation layer never touches the plugin,
  tests override the provider with a fake; `receive_sharing_intent` 1.9.0 (2026-06, Flutter >=3.38) is maintained,
  whereas `share_handler` 0.0.25 had no release since 2025-07. The Android implementation deletes, on release, only
  the files located in the application cache directory (copies made by the plugin), never a source file.

### DEC-MED-014: Single-task activity with share intent filters
- **Statement**: The Android main activity SHALL use `launchMode="singleTask"` and declare `ACTION_SEND` and
  `ACTION_SEND_MULTIPLE` intent filters for `image/*` and `application/pdf`, for the delivery of shares to the
  running application (RQ-MED-013).
- **Rationale**: The plugin README requires `singleTask` so that a share reaches `onNewIntent` of the existing
  activity; limiting the MIME types to images and PDF keeps the application out of the share targets of
  unsupported files.

### DEC-MED-015: Unlock-gated intake host above home
- **Statement**: The home route SHALL be wrapped in a `SharedFileIntakeHost` that queues received batches, waits
  for `AppLockState.unlocked`, then asks "new item" or "existing item" (item picker with search) and pushes the
  creation or edit route with the batch as route `extra`, for unlock-gated intake (RQ-MED-013, RQ-SEC-005).
- **Rationale**: Home is the root of every navigation stack (all other routes are pushed), so the host stays
  mounted with a navigator context; listening to the lock state honours RQ-SEC-005 without touching the lock
  machine; opening the form for an existing item instead of writing to the repository reuses validation, the
  discard confirmation and the `MediaEditSession` bookkeeping: nothing is saved until the user taps Save.

### DEC-MED-016: Form-side batch import of external files
- **Statement**: The item form SHALL import an `ExternalFileBatch` (paths classified by extension with a share
  policy, images and PDF, or a drop policy, images and any other file) through
  `ItemFormController.attachExternalFiles`, which uses `importPickedMedia`, makes the first photo the main photo when
  none exists and continues after a failed file, for the attachment of external files (RQ-MED-013, RQ-MED-014).
- **Rationale**: One import path for pickers, shares and drops keeps encryption (RQ-SEC-003), normalisation and
  rejection of undecodable photos (RQ-MED-007) and discard cleanup (RQ-MED-006); the main photo is mandatory
  (RQ-OBJ-012), so a shared photo into a new item must fill it; classification by extension is enough because the
  plugin copies keep the display name and Windows paths keep their extension.

### DEC-MED-017: Windows-only drop zone on item form
- **Statement**: The item form SHALL wrap its body in a `FileDropZone` that builds a `desktop_drop` 0.8.x
  `DropTarget` only when the injectable `fileDropSupportedProvider` is true (Windows), highlights the form with
  design-system tokens while a drag hovers and hands the drop-policy batch to `attachExternalFiles`, for file drop
  attachment (RQ-MED-014).
- **Rationale**: `desktop_drop` is the maintained desktop drop plugin; 0.8.4 (sdk ^3.5) fits the pinned Flutter
  3.44, 0.9.x does not; the provider keeps the drop target off Android and lets widget tests enable it on Linux and
  drive the `DropTarget` callbacks directly.

## Consequences
- DEC-MED-013: new files `lib/domain/services/shared_file_source.dart`,
  `lib/data/sharing/receive_sharing_file_source.dart`, `lib/data/providers/external_file_providers.dart`; the plugin
  is not exercised by tests (fake source). Files shared through a `file://` URI or a resolvable external storage
  path are read in place and never deleted.
  `receive_sharing_intent` 1.9.0 declares `compileSdk 37`, which AGP 8.11.1 cannot resolve against the installed
  `android-37.0` platform (first APK build: "Failed to find target with hash string 'android-37'"):
  `android/build.gradle.kts` compiles that plugin against the application compile SDK 36
  (`flutter.compileSdkVersion`).
- DEC-MED-014: with `singleTask`, launching the application from the launcher always returns to the existing task;
  the back stack of a calling application is no longer mixed with the application's activity.
- DEC-MED-015: a share received while the form is open shows the sheet above it; adding to an existing item needs a
  Save tap (assumption recorded in TASK-MED-014); a cancelled sheet releases the files.
- DEC-MED-016: `ItemFormScreen` gains an `externalFiles` parameter; the capture-first camera prompt (RQ-MED-002) is
  skipped when external files are given; unsupported shared files are ignored with a localised message.
- DEC-MED-016 (TASK-NFR-015): HEIC/HEIF files are classified as photos (`ExternalFileBatch.undecodableImageExtensions`) so that the photo pipeline rejects them with the RQ-MED-007 message, as the risk table states, instead of ignoring them; `ReceiveSharingFileSource` renames a plugin cache copy without a recognised extension with the extension of the MIME type reported by the plugin, or else of its first bytes (`ExternalFileSignature`: JPEG, PNG, GIF, WebP, BMP, TIFF, HEIC, PDF magic numbers); files outside the cache are never renamed. The Windows drop is unchanged (an extension-less file is attached as a document).
- DEC-MED-014 (TASK-NFR-015, no change): analysis, not verified: with `singleTask`, returning through the launcher icon while an external camera or picker activity runs in the application task is expected to finish that activity (clear-top), so its result would arrive cancelled, and `image_picker` lost-data retrieval would not recover it. The only mitigation identified is another launch mode (for example `singleTop`, accepting a second instance for shares), which DEC-MED-014 rejects; a device check is needed.
- DEC-MED-017: the Windows build compiles the `desktop_drop` plugin (generated registrant); the Android APK also
  embeds its unused Android stub. Not verifiable in this Linux container: the real Windows drop (manual test).

| Decision | Risk | Mitigation |
|---|---|---|
| DEC-MED-013 | Plugin copies left in the cache when the application is killed before release | Cache directory is private and purged by the OS; release after each import |
| DEC-MED-014 | `singleTask` changes task behaviour | Only one activity exists; matches the plugin requirement |
| DEC-MED-015 | Share arrives during another dialog | Batches are queued and handled one at a time |
| DEC-MED-016 | A HEIC photo is not decodable | Rejected with the existing RQ-MED-007 message, other files still imported |
| DEC-MED-017 | Drop target active behind a pushed route | Target only exists in the form, disposed with it |

## Alternatives Considered
- `share_handler` instead of `receive_sharing_intent`: rejected, less maintained (last release 2025-07).
- Writing the shared files directly to an existing item through the repository: rejected, bypasses the form
  validation and `MediaEditSession`, and the user could not review the result before saving.
- A global listener in `MaterialApp.builder` using the router navigator key: rejected, needs the navigator
  `currentContext` and is harder to test than a widget inside the home route.
- `desktop_drop` 0.9.x: rejected, requires Flutter >=3.47.7, above the pinned SDK.
- Flutter `DragTarget` alone: rejected, it does not receive operating-system file drops.

## Diagram

Static view: intake types.

```mermaid
classDiagram
    class SharedFileSource {
        <<interface>>
        +initialFiles() Future~List~String~~
        +incomingFiles Stream~List~String~~
        +release(paths) Future
    }
    class ReceiveSharingFileSource
    class NoSharedFileSource
    class ExternalFileBatch {
        +List~String~ photoPaths
        +List~String~ documentPaths
        +int ignoredCount
        +classify(paths, policy)$
    }
    class SharedFileIntakeHost
    class FileDropZone
    class ItemFormScreen
    class ItemFormController {
        +attachExternalFiles(batch) Future
        +importPickedMedia(file, type) Future
    }
    SharedFileSource <|.. ReceiveSharingFileSource
    SharedFileSource <|.. NoSharedFileSource
    SharedFileIntakeHost --> SharedFileSource : listens
    SharedFileIntakeHost ..> ExternalFileBatch : share policy
    SharedFileIntakeHost ..> ItemFormScreen : push with extra
    FileDropZone ..> ExternalFileBatch : drop policy
    ItemFormScreen --> FileDropZone : Windows only
    ItemFormScreen --> ItemFormController
    ItemFormController ..> ExternalFileBatch : imports
```

Dynamic view: share reception on Android (RQ-MED-013).

```mermaid
sequenceDiagram
    participant OS as Android share
    participant Src as SharedFileSource
    participant Host as SharedFileIntakeHost
    participant Lock as AppLockController
    participant Form as ItemFormScreen
    participant Ctl as ItemFormController
    OS->>Src: ACTION_SEND (singleTask, onNewIntent)
    Src-->>Host: incomingFiles [paths]
    Host->>Host: ExternalFileBatch.classify(share)
    Host->>Lock: wait for unlocked
    Host->>Host: sheet new item / existing item
    Host->>Form: push create or edit route (extra = batch)
    Form->>Ctl: attachExternalFiles(batch)
    Ctl->>Ctl: importPickedMedia (encrypted store)
    Form->>Src: release(paths)
```

Dynamic view: drop on Windows (RQ-MED-014).

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Hovering : drag entered
    Hovering --> Idle : drag exited
    Hovering --> Importing : drop done
    Importing --> Idle : attachExternalFiles done
```
