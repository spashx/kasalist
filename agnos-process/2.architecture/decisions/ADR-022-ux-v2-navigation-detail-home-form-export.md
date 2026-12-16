<!-- Generated with Claude Code -->

# ADR-022: UX v2 -- Navigation, Detail View, Main Screen, Item Form, Export Flow and Desktop Adaptation (RQ-OBJ-009 amended, RQ-DET-001..003, RQ-OBJ-012..020, RQ-SCR-002, RQ-SCR-005..009, RQ-SEL-004, RQ-SEL-005, RQ-MED-008..010, RQ-TAG-005, RQ-TAG-006, RQ-EXP-004..006, RQ-NFR-003, RQ-NFR-004, RQ-SET-001, RQ-BCK-004)

## Status

Accepted

---

## Context

The v1.0 UI is functional but basic (audit section 4): tap opens the edit form directly, there is
no way to view a photo full screen or open a document, the form is a single long column with the
Save button at the very bottom, the main screen shows only name and category, sorting is
unreachable, selection by filter replaces the selection, and the export flow lands on a screen
showing a raw file path. Windows users get a phone layout and long-press as the only way to select.

---

## Decision

### D-100 -- Route map

| Path | Screen | Notes |
|---|---|---|
| `/` | `HomeScreen` | Adaptive (D-101) |
| `/item/new` | `ItemFormScreen(itemId: null)` | declared before `/item/:id` |
| `/item/:id` | `ItemDetailScreen` | RQ-DET-001 (narrow layout only) |
| `/item/:id/edit` | `ItemFormScreen(itemId)` | RQ-OBJ-009 amended |
| `/item/:id/photos/:index` | `PhotoViewerScreen` | RQ-DET-002 |
| `/tags` | `TagManagementScreen` | |
| `/settings` | `SettingsScreen` | RQ-SET-001, hosts lock and backup entries |
| `/settings/backup` | `BackupScreen` | RQ-BCK-001/002 |

The v1.0 `/export` route and `ExportScreen` are removed (replaced by D-104).

### D-101 -- Adaptive master-detail (RQ-NFR-003)

`HomeScreen` uses `LayoutBuilder`. Width `>= 840` (`AppBreakpoints.masterDetail`, the Material 3
"expanded" window class): `Row(list pane (flex 2), VerticalDivider, ItemDetailPane (flex 3))`; a
tap sets `selectedItemIdProvider` instead of pushing a route. Width `< 840`: a tap pushes
`/item/:id`. `ItemDetailPane` is the body of `ItemDetailScreen`, reused in both layouts.

### D-102 -- Main screen composition

Top to bottom:
1. App bar: title, search field (`SearchBar`, Material 3), sort menu (`PopupMenuButton` listing the
   RQ-SCR-002 fields + direction toggle), layout toggle (list / grid, RQ-SCR-008), overflow menu
   (Tags, Settings, About).
2. `BackupReminderBanner` (RQ-BCK-004, D-95).
3. `InventorySummaryHeader`: "N items -- total <money>" for the displayed items (RQ-SCR-006).
4. `FilterChipsBar`: three `FilterChip` dropdowns -- Category, Room, Tag -- each opening a
   multi-choice sheet; active filters shown as chips with a clear action (RQ-SCR-007).
5. Body: `ItemListView` (ListTile with 56 px rounded thumbnail, name, category -- room, value,
   warranty badge RQ-OBJ-020) or `ItemGridView` (cards with thumbnail ratio 4:3, name, value);
   `EmptyInventoryView` (RQ-SCR-009) or "no result" view.
6. FAB extended "Add item" (narrow) / regular FAB (wide).

Filtering is a pure function `applyInventoryFilters(items, query, filters, tagNames)` in
`presentation/home/inventory_filter.dart`, unit-tested. Sorting is a pure comparator
`compareItems(a, b, SortOption)` implementing D-69 (missing values last). The sort option and
layout are read from and written to `AppSettings` (RQ-SCR-005, RQ-SCR-008).

### D-103 -- Selection

- Long-press (RQ-SEL-001) or secondary tap on Windows (RQ-SEL-005, `onSecondaryTap`) enters
  selection mode.
- Selection app bar actions with tooltips: Select by... (RQ-SEL-003/004 -- applies to displayed
  items, adds to selection), Export, Delete.
- `SelectionNotifier.addAll(ids)` replaces `selectAll(ids)` semantics (union).

### D-104 -- Export flow v2 (RQ-EXP-004..006)

1. Export action -> `ExportFormatSheet` (PDF report / ZIP archive with proofs).
2. Modal progress dialog while generating.
3. `ExportResultSheet`: file name and size, actions **Share**, **Save as**, **Open**; selection
   mode is exited.
4. *Save as*: Windows -> `FilePicker.saveFile` returns a path, the file is copied there;
   Android -> `FilePicker.saveFile(bytes: ...)` (fixes ISS-004). *Open*: ADR-016 D-71 opener.
5. ZIP export generates its own PDF first (no dependency on a previously generated PDF, unlike
   v1.0 `_lastPdfPath`). ZIP entry names use `/` and are made unique per item folder by appending
   ` (2)`, ` (3)`... (RQ-EXP-005).

### D-105 -- Detail view (RQ-DET-001..003, RQ-OBJ-016, RQ-OBJ-017)

`ItemDetailPane`: hero main photo (tap -> viewer), horizontal strip of additional photos,
sections as Material 3 cards: *Identification* (category, brand, model, serial), *Purchase and
value* (date, place, price, replacement value, condition, warranty with badge), *Location and
tags* (room, tag chips), *Documents* (icon by type + type label, tap -> open), *Custom properties*,
*Notes*. App bar actions: Edit, Duplicate, Export (single-item PDF/ZIP via D-104), Delete (with
confirmation, RQ-OBJ-016).

`PhotoViewerScreen`: black background, `PageView` over the item's photos, each page an
`InteractiveViewer` (pinch and mouse-wheel zoom, max scale 5), arrows and keyboard left/right on
Windows, counter "3 / 7".

### D-106 -- Item form v2 (RQ-OBJ-012..015, RQ-OBJ-018..019, RQ-MED-008..010)

- Save is a `FilledButton` in the app bar (always visible, always enabled, RQ-OBJ-012).
- `PopScope(canPop: !isDirty)` + discard confirmation dialog (RQ-OBJ-013). `isDirty` compares the
  current form state with the initial state.
- Sections (cards), ordered for capture-first use: **Photos** (main photo + gallery, multi-pick,
  "set as main" action RQ-MED-009) -> **Identification** (name*, category* with `Autocomplete`
  RQ-OBJ-018, brand, model, serial) -> **Purchase and value** (acquisition date*, place, purchase
  price, replacement value -- `MoneyFormField` with RQ-OBJ-019 validation, condition dropdown,
  warranty end date with clear button) -> **Location and tags** (room `Autocomplete`, tag chips)
  -> **Documents** (multi-pick, type dropdown per document RQ-MED-010) -> **Custom properties**
  (editable key and value, duplicate-key validation RQ-OBJ-014, pending row committed on save
  RQ-OBJ-015) -> **Notes** (multi-line).
- Field errors are shown when `touchedFields.contains(field) || submitAttempted` (RQ-OBJ-012).
- Autofocus on the name only when creating.
- New item on a device with a camera: the form opens and immediately proposes the photo source
  sheet for the main photo (capture-first); the user may dismiss it.

### D-107 -- Desktop shortcuts (RQ-NFR-004)

`CallbackShortcuts` on the home screen: Ctrl+N -> `/item/new`; Ctrl+F -> focus search;
Escape -> cancel selection; Delete -> delete selection (confirmation). Shortcut activators are
named constants in `lib/core/constants/app_shortcuts.dart`.

### D-108 -- Tags screen (RQ-TAG-005, RQ-TAG-006)

Each tile shows the item count (`TagRepository.watchTagUsage()` -> `Map<tagId, count>` from one
grouped query). Create/rename dialogs validate uniqueness through a pure function
`isTagNameAvailable(name, tags, {excludeId})`, also used by the tag picker of the form.

---

## Consequences

- **Easier:** consistent read/edit separation; desktop users get a two-pane layout and shortcuts.
- **Harder:** more screens and widgets to test; `HomeScreen` must be split into small widgets
  (one file per widget under `presentation/home/widgets/`).
- **Constrained:** all user-visible text goes through ARB (ADR-018); all images through
  `EncryptedMediaImage` (ADR-019).

---

## Diagram

```mermaid
flowchart TB
    H["/ HomeScreen"] -->|tap (narrow)| D["/item/:id ItemDetailScreen"]
    H -->|tap (wide >= 840)| DP["ItemDetailPane (right pane)"]
    H -->|FAB / Ctrl+N| N["/item/new ItemFormScreen"]
    D --> E["/item/:id/edit ItemFormScreen"]
    DP --> E
    D --> V["/item/:id/photos/:index PhotoViewerScreen"]
    D -->|Duplicate| E
    D -->|Export| X["ExportFormatSheet -> progress -> ExportResultSheet"]
    H -->|selection: Export| X
    H -->|menu| T["/tags TagManagementScreen"]
    H -->|menu| S["/settings SettingsScreen"]
    S --> B["/settings/backup BackupScreen"]
    H -->|reminder banner| B
```
