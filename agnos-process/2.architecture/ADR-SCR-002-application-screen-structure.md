# ADR-SCR-002: Application screen structure

## Status
Accepted

## Context
Motivating requirements: RQ-OBJ-009 amended (tap opens the detail view), RQ-DET-001, RQ-DET-002, RQ-DET-003
(detail view, photo viewer, document opening), RQ-OBJ-012 to RQ-OBJ-020 (item form v2, duplicate, delete from
detail, warranty badge), RQ-SCR-002, RQ-SCR-005 to RQ-SCR-009 (sorting, summary, filters, grid, empty state),
RQ-SEL-004, RQ-SEL-005 (selection consistency, secondary click), RQ-MED-008 to RQ-MED-010 (multi-pick, main photo,
typed documents), RQ-TAG-005, RQ-TAG-006 (tag usage, uniqueness), RQ-EXP-004 to RQ-EXP-006 (export flow v2),
RQ-NFR-003 (adaptive layout), RQ-NFR-004 (desktop shortcuts), RQ-SET-001 (settings screen), RQ-BCK-004 (reminder).
UI-affecting: every screen follows the design system of ADR-NFR-003 and, since v3, DEC-DOS-004; texts come from
ADR-LNG-001 and images from DEC-MED-009. Design system since PLAN-MIG-005: ADR-DSN-001 (FTR-DSN-001, RQ-DSN-001), which takes its global values from DEC-DOS-004.

The v1.0 UI was functional but basic (v1.0 audit, section 4): a tap opened the edit form directly, there was no
way to view a photo full screen or open a document, the form was a single long column with Save at the very
bottom, the main screen showed only name and category, sorting was unreachable, selection by filter replaced the
selection, and the export flow ended on a screen showing a raw file path. Windows users got a phone layout and
long-press as the only way to select.

RQ-DET-006 (detail screen on narrow width), written from the code by PLAN-MIG-002 (RQ-MIG-008), states the requirement behind the narrow-width detail route decided here.

## Decision

### DEC-SCR-004: go_router v2 route map
- **Statement**: The router SHALL expose the routes `/`, `/item/new` (declared before `/item/:id`), `/item/:id`, `/item/:id/edit`, `/item/:id/photos/:index`, `/tags`, `/settings` and `/settings/backup` for v2.0 navigation.
- **Rationale**: Separates reading (detail) from editing (form) (RQ-OBJ-009 amended, RQ-DET-001, RQ-DET-002); the v1.0 `/export` route and `ExportScreen` (DEC-EXP-006) are removed, replaced by DEC-SCR-008.

### DEC-SCR-005: Width-based master-detail layout
- **Statement**: The home screen SHALL apply a `LayoutBuilder` master-detail layout at width >= `AppBreakpoints.masterDetail` (840, Material 3 "expanded" class), showing the list pane and `ItemDetailPane` side by side and selecting through `selectedItemIdProvider`, for adaptive desktop display (RQ-NFR-003).
- **Rationale**: Below 840 a tap pushes `/item/:id`; `ItemDetailPane` is the body of `ItemDetailScreen`, reused in both layouts.

### DEC-SCR-006: Layered main screen composition
- **Statement**: The home screen SHALL apply a fixed composition (app bar with search, sort menu, layout toggle and overflow menu; backup reminder; inventory summary header; filter chips bar; list or grid body with empty state; adaptive FAB), with pure filtering `applyInventoryFilters` and sort settings persisted in `AppSettings`, for the main inventory view (RQ-SCR-002, RQ-SCR-005 to RQ-SCR-009).
- **Rationale**: Makes sorting reachable, shows totals (DEC-NFR-018) and filters by category, room and tag; filtering and sorting (DEC-NFR-019) are pure, unit-tested functions; the overflow menu holds Tags, Settings and About (DEC-ABT-001).

### DEC-SCR-007: Additive multi-trigger selection
- **Statement**: The home screen SHALL apply selection entry by long-press or secondary tap, selection app bar actions (Select by..., Export, Delete) and additive `SelectionNotifier` semantics on displayed items, for multi-selection (RQ-SEL-001, RQ-SEL-003 to RQ-SEL-005).
- **Rationale**: Select by... adds to the current selection instead of replacing it (RQ-SEL-004); Windows users select with right-click (RQ-SEL-005).

### DEC-SCR-008: Sheet-based export flow
- **Statement**: The export action SHALL apply a format sheet (PDF report or ZIP archive), a modal progress dialog and a result sheet offering Share, Save as and Open, for exporting items (RQ-EXP-004 to RQ-EXP-006).
- **Rationale**: Save as uses `FilePicker.saveFile` returning a path on Windows and `FilePicker.saveFile(bytes:)` on Android, fixing the Android save failure recorded in ADR-NFR-004; Open uses DEC-NFR-021; the ZIP export generates its own PDF and makes entry names unique per item folder with ` (2)`, ` (3)`... (RQ-EXP-005); selection mode is exited after generation.

### DEC-SCR-009: Card-sectioned detail pane
- **Statement**: The detail view SHALL apply an `ItemDetailPane` with hero main photo, additional photo strip and Material 3 section cards, app bar actions Edit, Duplicate, Export and Delete, and a `PhotoViewerScreen` built on `PageView` and `InteractiveViewer`, for reading an item (RQ-DET-001 to RQ-DET-003, RQ-OBJ-016, RQ-OBJ-017).
- **Rationale**: Sections are Identification, Purchase and value, Location and tags, Documents (tap opens), Custom properties, Notes; the viewer has a black background, pinch and wheel zoom (max scale 5), arrows and keyboard on Windows and a "3 / 7" counter; delete asks for confirmation (RQ-OBJ-016).

### DEC-SCR-010: Sectioned capture-first item form
- **Statement**: The item form SHALL apply an always-enabled app bar Save button, a `PopScope` discard confirmation when dirty, and section cards ordered Photos, Identification, Purchase and value, Location and tags, Documents, Custom properties, Notes, for item capture (RQ-OBJ-012 to RQ-OBJ-015, RQ-OBJ-018, RQ-OBJ-019, RQ-MED-008 to RQ-MED-010).
- **Rationale**: Errors show for touched fields or after a submit attempt; category and room use `Autocomplete` (RQ-OBJ-018); amounts use `MoneyFormField` (RQ-OBJ-019); duplicate custom keys are rejected and a pending row is committed on save (RQ-OBJ-014, RQ-OBJ-015); the name is autofocused only on creation; a new item on a device with a camera immediately proposes the photo source sheet.

### DEC-SCR-011: Home keyboard shortcut bindings
- **Statement**: The home screen SHALL apply `CallbackShortcuts` (Ctrl+N new item, Ctrl+F focus search, Escape cancel selection, Delete delete selection with confirmation), with activators named in `lib/core/constants/app_shortcuts.dart`, for any physical keyboard, on every platform (RQ-NFR-004).
- **Rationale**: Common desktop conventions; named constants avoid duplicated literals.

### DEC-SCR-012: Usage-count tag list
- **Statement**: The tag screen SHALL expose per-tag item counts from `TagRepository.watchTagUsage()` (one grouped query) and validate names through the pure function `isTagNameAvailable(name, tags, excludeId)`, shared with the form tag picker, for tag integrity (RQ-TAG-005, RQ-TAG-006).
- **Rationale**: One grouped query avoids one count per tile; one uniqueness rule for both entry points.

## Consequences
- Easier: consistent read and edit separation; desktop users get a two-pane layout and shortcuts.
- Harder: more screens and widgets to test; `HomeScreen` is split into small widgets (one file per widget under
  `presentation/home/widgets/`).
- Constrained: all user-visible text goes through ARB (ADR-LNG-001); all images through `EncryptedMediaImage`
  (DEC-MED-009).
- Supersedes for the v1.0 interface: DEC-ABT-003 (About moves to the overflow menu), DEC-EXP-006 (export screen).
  ADR-TAG-001 is extended by DEC-SCR-012. Later amended by ADR-DET-001 (detail app bar, photo height, grid rows)
  and ADR-DOS-001 (dashboard header, photo grid card).
- As implemented: the additive semantics are kept under the name `SelectionNotifier.selectAll(ids)` (union of the
  current and given ids); the comparator is `SortOption.compare`; the reminder widget is `BackupReminderCard`; the
  flow entry point is `startExportFlow` with `ExportFormatSheet` and `ExportResultSheet`.

## Alternatives Considered
- Not recorded in legacy documents for this ADR. The v1.0 behaviours listed in Context are the replaced options.

## Diagram

```mermaid
classDiagram
    class HomeScreen {
        +build(context, ref) Widget
    }
    class ItemCollectionView
    class InventorySummaryHeader
    class FilterChipsBar
    class BackupReminderCard
    class HomeOverflowMenu
    class ItemDetailScreen
    class ItemDetailPane
    class ItemDetailActions
    class PhotoViewerScreen
    class ItemFormScreen
    class SelectionNotifier {
        +enterSelectionMode(String itemId) void
        +toggleItem(String itemId) void
        +selectAll(Iterable ids) void
        +cancel() void
    }
    class selectedItemIdProvider
    class ExportFormatSheet
    class ExportResultSheet
    class ExportNotifier {
        +exportPdf(itemIds, texts) Future~void~
        +exportZip(itemIds, texts) Future~void~
        +share() Future~void~
        +saveAs() Future~String~
        +open() Future~void~
    }
    HomeScreen *-- ItemCollectionView
    HomeScreen *-- InventorySummaryHeader
    HomeScreen *-- FilterChipsBar
    HomeScreen *-- BackupReminderCard
    HomeScreen *-- HomeOverflowMenu
    HomeScreen --> ItemDetailPane : wide layout
    HomeScreen --> selectedItemIdProvider
    HomeScreen --> SelectionNotifier
    ItemDetailScreen *-- ItemDetailPane
    ItemDetailScreen *-- ItemDetailActions
    ItemDetailPane --> PhotoViewerScreen : tap photo
    ItemDetailActions --> ItemFormScreen : edit, duplicate
    ExportFormatSheet ..> ExportNotifier
    ExportResultSheet ..> ExportNotifier
```

```mermaid
sequenceDiagram
    participant U as User
    participant H as HomeScreen
    participant F as startExportFlow
    participant N as ExportNotifier
    participant S as SelectionNotifier
    U->>H: long-press or right-click item
    H->>S: enterSelectionMode(id)
    U->>H: Export action
    H->>F: startExportFlow(ids)
    F->>U: ExportFormatSheet
    U-->>F: PDF or ZIP
    F->>N: exportPdf / exportZip(ids, texts)
    N-->>F: ExportReady (path, name, size)
    F->>S: cancel()
    F->>U: ExportResultSheet
    alt Share
        U->>N: share()
    else Save as
        U->>N: saveAs()
    else Open
        U->>N: open()
    end
```

```mermaid
flowchart TB
    H["/ HomeScreen"] -->|"tap, narrow"| D["/item/:id ItemDetailScreen"]
    H -->|"tap, wide >= 840"| DP["ItemDetailPane"]
    H -->|"FAB or Ctrl+N"| N["/item/new ItemFormScreen"]
    D --> E["/item/:id/edit ItemFormScreen"]
    DP --> E
    D --> V["/item/:id/photos/:index PhotoViewerScreen"]
    H -->|menu| T["/tags TagManagementScreen"]
    H -->|menu| S["/settings SettingsScreen"]
    S --> B["/settings/backup BackupScreen"]
```

Legacy: ADR-022 (D-100..D-108)
