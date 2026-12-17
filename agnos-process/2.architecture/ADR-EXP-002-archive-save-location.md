# ADR-EXP-002: Archive save location

## Status
Superseded by ADR-SCR-002

## Context
RQ-EXP-002 was amended after ADR-EXP-001 was written and partly implemented. The amendment requires the application to ask the user, through the operating system file manager, where to store the archive and, when that is not possible, to save it in the user's documents or home folder depending on the operating system. Two concerns were not covered by ADR-EXP-001:

1. A native save-file dialog shown before writing the archive, so the user controls the destination.
2. A graceful fallback when the dialog is unavailable (user cancels, unsupported platform API, restricted storage on older Android).

The ZIP export of ADR-EXP-001 wrote to a fixed `getApplicationDocumentsDirectory()` path without user interaction. Affected artifacts:

| Artifact | Behaviour then | Required change |
|---|---|---|
| `ZipExportService.exportToZip()` | Resolves the path internally | Accept an explicit `targetPath` |
| `ZipExportServiceImpl._writeFile()` | Always writes to the documents directory | Removed; caller provides the path |
| `ExportNotifier.exportZip()` | Calls the service directly | Obtain a user-chosen or fallback path first |

Platform capabilities:

| Platform | Native save dialog | Availability |
|---|---|---|
| Windows | Win32 `GetSaveFileName` / COM `IFileSaveDialog` | Always available |
| Android 11 and later (API 30) | Storage Access Framework `ACTION_CREATE_DOCUMENT` | Always available |
| Android before 11 | `ACTION_CREATE_DOCUMENT` from API 19, behaviour may vary | May return null; apply fallback |

Package evaluation (`file_picker` was already a dependency, DEC-MED-001):

| Option | Evaluation | Outcome |
|---|---|---|
| `FilePicker.platform.saveFile()` | Platform channel, no CMake build, Windows and Android (SAF), returns `String?` | Accepted |
| `file_selector` (Flutter team) | Good desktop support; Android support limited and not stable as of 2026-03-31 | Rejected |
| Custom platform channel | Full control, significant maintenance | Rejected |

Fallback priority when no dialog path is available: `getApplicationDocumentsDirectory()`, then `getDownloadsDirectory()` (Windows only, if the first throws), then `getTemporaryDirectory()` as a last resort.

The legacy record was left in status "Proposed". Requirements motivating the decisions: RQ-EXP-002.

Design system: the save dialog is native; any application UI around it follows the design-system ADR ADR-NFR-003, whose palette, typography and shapes are now defined by DEC-DOS-004 (ADR-DOS-001). Design system since PLAN-MIG-005: ADR-DSN-001 (FTR-DSN-001, RQ-DSN-001), which takes its global values from DEC-DOS-004.

## Decision

### DEC-EXP-007: Save location domain interface
- **Statement**: The domain layer SHALL expose a `SaveLocationService` interface with `requestSavePath(defaultFileName, extension)` returning a chosen path or null and `getFallbackDirectory()` returning a writable directory, for user-driven archive destination selection (RQ-EXP-002).
- **Rationale**: Keeps `ZipExportService` free of UI and file-picker imports; the interface is mockable, so `exportZip()` tests can inject a fake returning a fixed path without dialogs or file-system access.

### DEC-EXP-008: Native save dialog with directory fallback
- **Statement**: The `SaveLocationServiceImpl` SHALL use `FilePicker.platform.saveFile()` for the destination and a documents, downloads, temporary directory chain from `path_provider` as fallback, for an always-writable archive location (RQ-EXP-002).
- **Rationale**: `file_picker` was already declared; the three-level chain guarantees that the fallback never throws, which satisfies the documents-or-home clause of RQ-EXP-002.

### DEC-EXP-009: Caller-supplied archive target path
- **Statement**: The `ZipExportService` interface SHALL expose `exportToZip(pdfPath, items, targetPath)`, writing directly to the given path, for separating archive assembly from destination choice (RQ-EXP-002).
- **Rationale**: The service becomes a pure ZIP assembler without knowledge of where the output goes; only the notifier call site and its tests change.

### DEC-EXP-010: Notifier-orchestrated save path resolution
- **Statement**: The `ExportNotifier.exportZip()` SHALL apply a dialog, then fallback, then write sequence (load items, build the default file name, request a save path, use the fallback directory when null, call the ZIP service) for archive export orchestration (RQ-EXP-002).
- **Rationale**: The notifier is already the export orchestration layer (DEC-EXP-004); building the file name there keeps the dialog name and the fallback name consistent and keeps dialog concerns out of the domain interface and the service.

### DEC-EXP-011: Keep-alive save location provider
- **Statement**: The data layer SHALL expose `saveLocationServiceProvider` as a `@Riverpod(keepAlive: true)` provider in `lib/data/providers/export_providers.dart` for injecting the save location service (RQ-EXP-002).
- **Rationale**: Consistent with `pdfExportServiceProvider` (DEC-EXP-003); tests override it with a fake through `ProviderContainer(overrides: [...])`.

## Consequences
- The whole record is superseded by DEC-SCR-008 (ADR-SCR-002, export flow v2, RQ-EXP-004): the archive is first written to the temporary export directory (DEC-MED-011), then "Save as" copies it to a user-chosen place. Evidence in the current code:
  - `SaveLocationService` now exposes only `saveCopy(sourcePath, suggestedName)`, returning the saved path or null on cancel (DEC-EXP-007, DEC-EXP-008 replaced; no fallback chain).
  - `ZipExportService.exportToZip(pdfPath, items)` has no `targetPath` parameter and writes to the temporary export directory (DEC-EXP-009 replaced).
  - `ExportNotifier.exportZip()` generates its own PDF and the archive; `saveAs()` calls `saveCopy` (DEC-EXP-010 replaced).
  - `saveLocationServiceProvider` remains a keep-alive provider in `export_providers.dart` (DEC-EXP-011 still holds for the new interface).
- The superseding design also fixes the Android "Save as" defect recorded by ADR-NFR-004: `file_picker` `saveFile()` throws on Android when no bytes are passed.
- While in force, a silent fallback after a cancelled dialog was explicitly permitted by RQ-EXP-002.

| Decision | Risk | Mitigation |
|---|---|---|
| DEC-EXP-007 | Extra indirection | Full unit testing without dialog or file system |
| DEC-EXP-008 | `saveFile()` returns null without SAF support | Fallback chain always yields a writable path |
| DEC-EXP-009 | Breaks the notifier call site | Single call site, updated together |
| DEC-EXP-010 | Fallback after cancel is silent | Permitted by RQ-EXP-002 |
| DEC-EXP-011 | Provider alive for the app lifetime | Low cost; consistent with DEC-EXP-003 |

## Alternatives Considered
- Dialog package: see the package evaluation in Context.
- Injecting `file_picker` directly into `ZipExportServiceImpl`: rejected, couples the file picker to the data service, harder to test, violates dependency inversion.
- Calling `file_picker` from the widget layer: rejected, business logic in the UI, untestable.

## Diagram

Static view: save-location types as decided (the interface members were later replaced, see Consequences).

```mermaid
classDiagram
    class SaveLocationService {
        <<interface>>
        +requestSavePath(defaultFileName, extension) Future
        +getFallbackDirectory() Future~String~
    }
    class SaveLocationServiceImpl
    class ZipExportService {
        <<interface>>
        +exportToZip(pdfPath, items, targetPath) Future~String~
    }
    class ZipExportServiceImpl
    class ExportNotifier {
        +exportZip(itemIds) Future
    }
    class FilePicker {
        <<external>>
    }
    SaveLocationServiceImpl ..|> SaveLocationService
    ZipExportServiceImpl ..|> ZipExportService
    SaveLocationServiceImpl --> FilePicker
    ExportNotifier ..> SaveLocationService
    ExportNotifier ..> ZipExportService
```

Dynamic view: dialog, fallback and write sequence as decided, reused from the decision record.

```mermaid
sequenceDiagram
    participant UI as Export UI
    participant EN as ExportNotifier
    participant SLS as SaveLocationService
    participant ZES as ZipExportService
    participant FS as File system
    UI->>EN: exportZip(itemIds)
    EN->>EN: load items
    EN->>SLS: requestSavePath(defaultFileName, zip)
    alt User picks a location
        SLS-->>EN: chosen path
    else Dialog unavailable or cancelled
        SLS-->>EN: null
        EN->>SLS: getFallbackDirectory()
        SLS-->>EN: documents path
        EN->>EN: targetPath = join(fallbackDir, fileName)
    end
    EN->>ZES: exportToZip(pdfPath, items, targetPath)
    ZES->>FS: write ZIP bytes to targetPath
    ZES-->>EN: targetPath
    EN-->>UI: completed with targetPath
```

Legacy: ADR-012 (D-53..D-57)
