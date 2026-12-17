# ADR-EXP-001: Export pipeline

## Status
Accepted

## Context
The user needs to justify possessions to insurance providers; export and share are the final delivery mechanism (baseline DEC-NFR-003). A PDF report assembles all item data in a human-readable form, a ZIP archive bundles the PDF with the raw media for archival, and native OS sharing sends the output to email or messaging applications. The three requirements form a dependency chain:

| Requirement | Need | Depends on |
|---|---|---|
| RQ-EXP-001 | Export selected items as a PDF report with photos and all properties | Selection (RQ-SEL-001, RQ-SEL-002, RQ-SEL-003) |
| RQ-EXP-002 | Export a ZIP archive containing the PDF and all associated media | RQ-EXP-001 |
| RQ-EXP-003 | Share the PDF or ZIP through the native OS share mechanism | RQ-EXP-001 or RQ-EXP-002 |

Multi-selection (ADR-SEL-001) provides the selected ids in `SelectionState.selectedIds`; export is reached from selection mode, with items already selected. `AppRoutes.export = '/export'` was declared but not routed.

Platform notes: on Windows and Android files are written with `dart:io` to `getApplicationDocumentsDirectory()` (`path_provider`); Android sharing needs the OS intent for RQ-EXP-003.

PDF content (RQ-EXP-001): cover page (application name, export date, item count), then one section per item with name, category, acquisition date, serial number, tags, custom properties, the main photo at full width, additional photos as grid thumbnails, and document file names (listed, not embedded).

Package evaluation:

| Package | Evaluation | Outcome |
|---|---|---|
| `pdf` | Dart-native generation, no native dependency, rich layout API (text, images, tables), all platforms without FFI | Accepted for RQ-EXP-001 |
| `printing` | Print, share and preview over `pdf`; its `pdfium` native build fails in CMake on Windows | Attempted, rejected (build failure) |
| `share_plus` | Platform-channel share plugin (`Share.shareXFiles()`), no CMake build, Windows and Android | Accepted for RQ-EXP-003 |
| `syncfusion_flutter_pdf` | Feature-rich, licence required for commercial use | Rejected (licence cost) |
| HTML-to-PDF through a WebView | Poor fidelity on desktop, extra WebView dependency | Rejected |
| `archive` | Pure Dart ZIP creation and extraction | Accepted for RQ-EXP-002 |
| `flutter_archive` | Plugin over native zlib, native build complexity | Rejected |

Requirements motivating the decisions: RQ-EXP-001, RQ-EXP-002, RQ-EXP-003, RQ-SEL-001, RQ-SEL-002, RQ-SEL-003.

Design system: the visual values of the export UI follow the design-system ADR ADR-NFR-003, whose palette, typography and shapes are now defined by DEC-DOS-004 (ADR-DOS-001). Design system since PLAN-MIG-005: ADR-DSN-001 (FTR-DSN-001, RQ-DSN-001), which takes its global values from DEC-DOS-004.

## Decision

### DEC-EXP-001: Third-party export packages
- **Statement**: The data layer SHALL use the pure-Dart `pdf` and `archive` packages and the platform-channel `share_plus` package for report generation, archive creation and native sharing (RQ-EXP-001, RQ-EXP-002, RQ-EXP-003).
- **Rationale**: `pdf` and `archive` have no native dependency on Windows; `share_plus` needs no CMake native build and works on Windows and Android; `printing` was tried first and removed because its `pdfium` dependency breaks the Windows build.

### DEC-EXP-002: Domain PDF export service interface
- **Statement**: The domain layer SHALL expose a `PdfExportService` interface, implemented by `PdfExportServiceImpl` in `lib/data/services/`, for PDF report generation without infrastructure imports in the domain (RQ-EXP-001).
- **Rationale**: The interface keeps the domain free of the `pdf` package; the implementation owns all `pdf` imports; injection through Riverpod enables mocking in unit tests.

### DEC-EXP-003: Keep-alive export service provider
- **Statement**: The data layer SHALL expose `pdfExportServiceProvider` as a `@Riverpod(keepAlive: true)` provider of `PdfExportService` in `lib/data/providers/export_providers.dart` for injecting the export service (RQ-EXP-001).
- **Rationale**: The export notifier reads the provider and tests override it with a mock; keep-alive matches other stateless service singletons.

### DEC-EXP-004: Async export notifier
- **Statement**: The presentation SHALL use a `@riverpod` `ExportNotifier` in `lib/presentation/export/export_notifier.dart` that loads the items and tags from the repositories, calls the export services and holds the idle, in-progress, completed (file path) or error state, for export orchestration (RQ-EXP-001, RQ-EXP-002).
- **Rationale**: Owning the state lets the UI show progress and react to success or error without polling; loading items in the notifier keeps the widget thin and testable.

### DEC-EXP-005: Selection app bar export action
- **Statement**: The selection app bar SHALL expose a PDF export icon (`Icons.picture_as_pdf_outlined`), visible while items are selected, that starts `exportPdf` on the selected ids, reports the result and exits selection mode on success, for starting the export (RQ-EXP-001).
- **Rationale**: Consistent with the Delete action of DEC-SEL-002; the trigger stays next to the selection state, with no extra navigation.

### DEC-EXP-006: Dedicated export result screen
- **Statement**: The presentation SHALL use an `ExportScreen` routed at `AppRoutes.export` for export progress and post-export actions (open, share, export ZIP) (RQ-EXP-001, RQ-EXP-002, RQ-EXP-003).
- **Rationale**: A dedicated screen hosts long-running generation and follow-up actions; scaffolding it with the first phase avoided a later cross-cutting router change.

## Consequences
- DEC-EXP-001: adding `share_plus` replaced the removed `printing` dependency; large documents with many images may be slow, mitigated by resizing grid photos before embedding (200 px maximum width per grid photo in version 1.0).
- DEC-EXP-002: files `pdf_export_service.dart`, `pdf_export_service_impl.dart`, `export_providers.dart`. The ZIP and share services follow the same pattern (`ZipExportService`, `ShareService` interfaces with data-layer implementations and providers). Amended by DEC-EXP-014 (ADR-EXP-003): `exportToPdf` takes a single `PdfReportRequest`, and the output goes to the temporary export directory (DEC-MED-011) instead of the documents directory.
- DEC-EXP-003: `saveLocationServiceProvider` and the ZIP and share providers live in the same file (ADR-EXP-002).
- DEC-EXP-004: items are loaded at export time, not taken from the selection screen state (acceptable for an infrequent, user-initiated operation). Amended by DEC-SCR-008 (ADR-SCR-002): the state is now the sealed `ExportState` (`ExportIdle`, `ExportGenerating`, `ExportReady`, `ExportError`), the ZIP export generates its own PDF, and the notifier exposes `share`, `saveAs` and `open`.
- DEC-EXP-005: superseded by DEC-SCR-008: the selection app bar Export action opens a format choice sheet (PDF or ZIP), a progress dialog and a result sheet.
- DEC-EXP-006: superseded by DEC-SCR-008 and DEC-SCR-004: the `/export` route and `ExportScreen` were removed (no `ExportScreen` in `lib/`); results are shown in `ExportResultSheet`.

| Decision | Risk | Mitigation |
|---|---|---|
| DEC-EXP-001 | Slow document with many images | Images resized before embedding |
| DEC-EXP-002 | Extra indirection | Full unit testing without file I/O |
| DEC-EXP-004 | Items loaded at export time | Infrequent, user-initiated operation |
| DEC-EXP-005 | Crowded app bar (delete, filter, export) | Three icons within Material app bar capacity |
| DEC-EXP-006 | Unused screen at first | Minimal; consolidates router changes in one phase |

## Alternatives Considered
- Packages: see the package evaluation in Context.
- Entry point: a dedicated export screen reached from history rejected (forces re-selection, breaks the select-then-export flow); a long-tap context menu on single items rejected (does not cover multi-selection, inconsistent).
- State management: triggering export directly from the widget through the service provider rejected (no progress state, no error surfacing, logic untestable in the widget layer).

## Diagram

Static view: export services and orchestration in the current code (`lib/domain/services/`, `lib/data/services/`, `lib/presentation/export/`).

```mermaid
classDiagram
    class PdfExportService {
        <<interface>>
        +exportToPdf(request) Future~String~
    }
    class ZipExportService {
        <<interface>>
        +exportToZip(pdfPath, items) Future~String~
    }
    class ShareService {
        <<interface>>
        +shareFile(filePath, subject) Future
    }
    class PdfExportServiceImpl
    class ZipExportServiceImpl
    class ShareServiceImpl
    class ExportNotifier {
        +exportPdf(itemIds, texts) Future
        +exportZip(itemIds, texts) Future
        +share(subject) Future
    }
    class ExportState {
        <<sealed>>
    }
    class ExportIdle
    class ExportGenerating
    class ExportReady
    class ExportError
    PdfExportServiceImpl ..|> PdfExportService
    ZipExportServiceImpl ..|> ZipExportService
    ShareServiceImpl ..|> ShareService
    ExportNotifier --> ExportState
    ExportIdle --|> ExportState
    ExportGenerating --|> ExportState
    ExportReady --|> ExportState
    ExportError --|> ExportState
    ExportNotifier ..> PdfExportService
    ExportNotifier ..> ZipExportService
    ExportNotifier ..> ShareService
```

Dynamic view: export states, built from the current `ExportNotifier` (`_generate`).

```mermaid
stateDiagram-v2
    [*] --> ExportIdle
    ExportIdle --> ExportGenerating : exportPdf or exportZip
    ExportGenerating --> ExportReady : PDF written (format pdf)
    ExportGenerating --> ExportReady : ZIP written, temporary PDF deleted
    ExportGenerating --> ExportError : exception
    ExportReady --> ExportReady : share, saveAs, open
    ExportReady --> ExportIdle : reset
    ExportError --> ExportIdle : reset
```

Legacy: ADR-011 (D-47..D-52)
