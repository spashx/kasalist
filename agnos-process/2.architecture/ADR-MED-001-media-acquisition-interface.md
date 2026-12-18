# ADR-MED-001: Media acquisition interface

## Status
Accepted

## Context
The media attachment data layer was implemented and tested (ADR-DAT-001, ADR-DAT-002): `MediaAttachment` entity and `MediaType` enum, `MediaRepository` interface, `MediaAttachments` Drift table, `MediaDao`, `MediaAttachmentMapper`, `MediaRepositoryImpl`, and the controller methods `addMediaAttachment()` / `removeMediaAttachment()`. The main photo section of the item form was still a stub. Four pending requirements form one interaction flow around capturing, displaying and managing media on the item form:

| Requirement | Need |
|---|---|
| RQ-MED-001 | Add a photo through the camera or the file system (defaulting to the OS image directory) |
| RQ-MED-002 | Hide the "take a photo" option when no camera is detected (baseline DEC-NFR-004) |
| RQ-MED-003 | Add a document through the file system only (OS documents directory, no camera option) |
| RQ-MED-004 | Individual media deletion (v1.1 checkbox edit mode replaced, see DEC-MED-006 consequence) |

Platform notes:
- Windows: Flutter has no built-in camera API; `image_picker` delegates to file selection on desktop, so the camera is never detected and RQ-MED-002 hides the option naturally.
- Android: `image_picker` supports camera and gallery intents; availability is checked with `ImagePicker.supportsImageSource`.

Package evaluation:

| Package | Evaluation | Outcome |
|---|---|---|
| `image_picker` (first-party, flutter.dev) | Stable, Flutter-team maintained; camera and gallery on Android, file selection on desktop; `supportsImageSource(ImageSource.camera)` serves RQ-MED-002 | Accepted for photos |
| `file_picker` | Cross-platform file selection with directory defaults and extension filtering; handles documents (PDF and others) | Accepted for documents |
| `image_picker` for documents | Filters for images; unsuitable for arbitrary document types (PDF, DOCX) | Rejected |
| Custom platform channel | Reinvents maintained packages; disproportionate effort | Rejected |

Requirements motivating the decisions: RQ-MED-001, RQ-MED-002, RQ-MED-003, RQ-MED-004, RQ-OBJ-001 (mandatory main photo).

Design system: the visual values of the photo sheet and gallery follow the design-system ADR ADR-NFR-003, whose palette, typography and shapes are now defined by DEC-DOS-004 (ADR-DOS-001). Design system since PLAN-MIG-005: ADR-DSN-001 (FTR-DSN-001, RQ-DSN-001), which takes its global values from DEC-DOS-004.

## Decision

### DEC-MED-001: Third-party media picker packages
- **Statement**: The application SHALL use the `image_picker` package for photos and the `file_picker` package for documents as its platform media pickers (RQ-MED-001, RQ-MED-003).
- **Rationale**: `image_picker` is the Flutter team's official camera and gallery package; `file_picker` is the de-facto standard for cross-platform file selection with extension filtering and initial directory support; both are null-safe, maintained and platform-aware.

### DEC-MED-002: Picker service interface
- **Statement**: The item form SHALL use a `MediaPickerService` interface (`isCameraAvailable`, camera, gallery and document pick methods returning `PickedFile`) with a `MediaPickerServiceImpl` over `ImagePicker` and `FilePicker`, exposed by a Riverpod provider, for testable media picking (RQ-MED-001, RQ-MED-002, RQ-MED-003).
- **Rationale**: Hides third-party packages behind an interface (dependency inversion); form logic is unit-testable without real pickers; permission handling and error recovery are centralised.

### DEC-MED-003: Camera-aware photo source sheet
- **Statement**: The "add photo" action SHALL use a `showPhotoSourceSheet` modal bottom sheet offering "take a photo" only when `isCameraAvailable()` is true and "choose from gallery" always, opening the gallery directly when it would be the only option, for photo source selection (RQ-MED-001, RQ-MED-002).
- **Rationale**: A bottom sheet with conditional options is the standard Material pattern (WhatsApp, Google Drive); skipping a single-option sheet removes a pointless tap.

### DEC-MED-004: App-storage copy of picked photo
- **Statement**: The main photo section SHALL apply a copy of each picked file into the application documents directory under `media/<itemId>/<uuid>.<ext>`, displayed with `Image.file` and attached through `addMediaAttachment` with `isMainPhoto: true`, for persistent media independent of the picker source (RQ-MED-001).
- **Rationale**: Reuses the existing attachment flow; the copy survives gallery cleanup or temporary directory purges; `Image.file` thumbnails need no dependency and work on all platforms.

### DEC-MED-005: Inline media gallery grid
- **Statement**: The item form SHALL expose an inline media gallery below the main photo, with a three-column photo thumbnail grid plus an "add photo" card and a document list plus an "add document" button that offers no camera option, for additional media (RQ-MED-001, RQ-MED-003).
- **Rationale**: A grid is compact and natural for thumbnails; a list suits documents, which have no meaningful thumbnail; both share the controller's add and remove methods.

### DEC-MED-006: Checkbox edit mode for gallery deletion
- **Statement**: The media gallery SHALL apply a local edit mode with a checkbox per photo and document, a "delete selected" action confirmed by a dialog, and exclusion of the main photo, for batch media deletion (RQ-MED-004).
- **Rationale**: Local widget state fits an ephemeral toggle that no other widget reads; reusing the confirmation pattern of DEC-SEL-003 keeps consistency; protecting the main photo enforces the mandatory-photo invariant (RQ-OBJ-001) at UI level.

## Consequences
- DEC-MED-001: adds native transitive dependencies (Android activity result API, Windows file dialog COM interop); Android camera and storage permissions come through manifest merging.
- DEC-MED-002: the service lives in `lib/presentation/item_form/services/media_picker_service.dart` with `mediaPickerServiceProvider`. In the current code it also offers multi-selection (`pickPhotosFromGallery`, `pickDocuments`) for RQ-MED-008.
- DEC-MED-003: implemented in `lib/presentation/item_form/widgets/photo_source_sheet.dart` and used by the main photo and gallery add actions; if detection fails, only the file picker is shown.
- DEC-MED-004: superseded by DEC-MED-007 and DEC-MED-009 (ADR-MED-002) and DEC-DAT-011 (ADR-DAT-004): picked files are imported, compressed and encrypted by the `MediaStore` under a relative storage key, and images are displayed through `EncryptedMediaImage` instead of `Image.file`; `ItemFormController.importPickedMedia` performs the import.
- DEC-MED-005: superseded by DEC-SCR-010 (ADR-SCR-002): the gallery became the `PhotosSection` and `DocumentsSection` cards of item form v2 (`MediaGallerySection` no longer exists in `lib/`).
- DEC-MED-006: superseded by DEC-SCR-010: the checkbox edit mode is not present in the current code; each photo or document is deleted individually after `confirmMediaDeletion` (RQ-MED-004 is still cited by those widgets).

| Decision | Risk | Mitigation |
|---|---|---|
| DEC-MED-001 | App size, breaking updates | Stable, widely used packages; pinned versions |
| DEC-MED-002 | Extra indirection | Minimal interface; enables tests |
| DEC-MED-003 | Camera detection may fail | Fallback to file picker only |
| DEC-MED-004 | Disk space usage | Bounded media count in a personal inventory |
| DEC-MED-005 | Long form with many media | Compact grid; scrollable form |
| DEC-MED-006 | Edit state lost on rebuild | Edit mode is brief and intentional |

## Alternatives Considered
- Package choices: see the package evaluation in Context.
- Separate full-screen gallery page (DEC-MED-005): rejected, breaks the single-form experience and loses form context.
- Expandable bottom-sheet gallery (DEC-MED-005): rejected, awkward on desktop; inline is simpler and consistent.
- Riverpod notifier for gallery edit mode (DEC-MED-006): rejected, the state is ephemeral and local to one section.

## Diagram

Static view: picker and media types in the current code (`lib/presentation/item_form/`, `lib/domain/entities/`).

```mermaid
classDiagram
    class MediaPickerService {
        <<interface>>
        +isCameraAvailable() Future~bool~
        +pickPhotoFromCamera() Future~PickedFile~
        +pickPhotoFromGallery() Future~PickedFile~
        +pickPhotosFromGallery() Future~List~
        +pickDocuments() Future~List~
    }
    class MediaPickerServiceImpl
    class PickedFile {
        +String fileName
        +String filePath
    }
    class PhotosSection
    class DocumentsSection
    class ItemFormController {
        +importPickedMedia(picked, type, isMainPhoto) Future~MediaAttachment~
        +addMediaAttachment(attachment)
        +replaceMainPhoto(photo)
        +removeMediaAttachment(attachmentId)
    }
    class MediaAttachment {
        +MediaType type
        +bool isMainPhoto
        +String storageKey
    }
    class MediaType {
        <<enumeration>>
        photo
        document
    }
    MediaPickerServiceImpl ..|> MediaPickerService
    MediaPickerService ..> PickedFile
    PhotosSection --> MediaPickerService
    DocumentsSection --> MediaPickerService
    PhotosSection --> ItemFormController
    DocumentsSection --> ItemFormController
    ItemFormController ..> MediaAttachment
    MediaAttachment --> MediaType
```

Dynamic view: adding the main photo, built from the current code (`showPhotoSourceSheet`, `importPickedMedia`).

```mermaid
sequenceDiagram
    actor U as User
    participant PS as PhotosSection
    participant SH as showPhotoSourceSheet
    participant SVC as MediaPickerService
    participant IFC as ItemFormController
    U->>PS: Tap main photo placeholder
    PS->>SH: showPhotoSourceSheet(context, service)
    SH->>SVC: isCameraAvailable()
    alt No camera
        SH->>SVC: pickPhotoFromGallery()
    else Camera available
        SH->>U: Sheet with camera and gallery
        U->>SH: Choose source
        SH->>SVC: pickPhotoFromCamera() or pickPhotoFromGallery()
    end
    SVC-->>SH: PickedFile
    SH-->>PS: picked files
    PS->>IFC: importPickedMedia(file, photo, isMainPhoto)
    IFC-->>PS: MediaAttachment
    PS->>IFC: replaceMainPhoto(attachment)
```

Legacy: ADR-009 (D-35..D-40)
