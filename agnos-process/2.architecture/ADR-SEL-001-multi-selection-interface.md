# ADR-SEL-001: Multi-selection interface

## Status
Accepted

## Context
The data layer already supported batch deletion through `ItemRepository.deleteItems(List<String> ids)` (DEC-DAT-005), but the home screen offered no way to select items: tapping an item opened the edit screen (RQ-OBJ-009), with no long-press handler, no selection state and no delete action. Four pending requirements form one interaction flow and had to be addressed together:

| Requirement | Need |
|---|---|
| RQ-SEL-001 | Enter multi-selection mode on long-press |
| RQ-SEL-002 | A cancel button exits multi-selection mode and clears selections |
| RQ-SEL-003 | A filter mechanism selects all items matching criteria (for example a tag) |
| RQ-OBJ-011 | A deletion confirmation dialog shows the count before deleting |

RQ-OBJ-010 (delete one or more items) was implemented at the data layer but had no UI trigger; multi-selection is its prerequisite.

Platform note (Windows): a long-press is emulated by press-and-hold with the mouse; `GestureDetector.onLongPress` fires on desktop, so no platform-specific handling was required.

Requirements motivating the decisions: RQ-SEL-001, RQ-SEL-002, RQ-SEL-003, RQ-OBJ-010, RQ-OBJ-011.

Design system: the visual values of the selection app bar and dialogs follow the design-system ADR ADR-NFR-003, whose palette, typography and shapes are now defined by DEC-DOS-004 (ADR-DOS-001). Design system since PLAN-MIG-005: ADR-DSN-001 (FTR-DSN-001, RQ-DSN-001), which takes its global values from DEC-DOS-004.

## Decision

### DEC-SEL-001: Dedicated selection notifier
- **Statement**: The home screen SHALL use a dedicated synchronous `@riverpod` `SelectionNotifier` owning a `SelectionState` (`selectedIds` set, `isActive` flag) with `enterSelectionMode`, `toggleItem`, `selectAll` and `cancel`, for multi-selection state (RQ-SEL-001, RQ-SEL-002).
- **Rationale**: A pure notifier without I/O gives instant transitions and easy tests; keeping it separate from `ItemListNotifier` means selecting does not re-fetch or re-sort the list; a set gives O(1) lookups for each tile's check state.

### DEC-SEL-002: Contextual selection app bar
- **Statement**: The home screen SHALL expose a selection app bar, shown while `isActive` is true, with an "N selected" title, a leading cancel button, a delete action and a "select by" action on a `primaryContainer` background, for selection-mode controls (RQ-SEL-002, RQ-OBJ-011).
- **Rationale**: Standard Material 3 multi-selection pattern (Gmail, Google Photos, Files): users see how many items are selected and have a clear exit path.

### DEC-SEL-003: Count-bearing deletion confirmation dialog
- **Statement**: The selection delete action SHALL use a `showDeleteConfirmationDialog(context, count)` dialog stating the number of items to delete, with Cancel and an error-coloured Delete action, before calling `ItemRepository.deleteItems(ids)` and cancelling selection, for confirmed batch deletion (RQ-OBJ-010, RQ-OBJ-011).
- **Rationale**: An explicit count prevents accidental mass deletion; the proven `deleteItems` API needs no new data-layer work; Cancel and Delete follow the Material confirmation pattern.

### DEC-SEL-004: Criteria bottom sheet for batch selection
- **Statement**: The selection app bar SHALL expose a "select by" bottom sheet offering select all, select by tag and select by category, computing matching ids client-side from the in-memory list and passing them to `SelectionNotifier.selectAll`, for batch selection by criteria (RQ-SEL-003).
- **Rationale**: The full list is already in memory through `ItemListNotifier`, so a database query would be premature; a bottom sheet is the standard Material pattern for contextual action lists and new criteria can be appended later.

## Consequences
- DEC-SEL-001: `HomeScreen` watches both the item list and the selection; a tile tap toggles the item in selection mode and navigates otherwise; a long-press calls `enterSelectionMode`.
- DEC-SEL-002: the home screen builds one of two app bars (now the `SelectionAppBar` widget in `lib/presentation/home/widgets/`); the add-item FAB is hidden in selection mode. Amended by DEC-SCR-007 (ADR-SCR-002): actions carry tooltips, an Export action is added (DEC-SCR-008), and secondary tap enters selection mode on Windows (RQ-SEL-005).
- DEC-SEL-003: the helper lives in `lib/presentation/home/widgets/delete_confirmation_dialog.dart` and reads the count at call time; the count is visible twice (app bar title and dialog body). Deletion now goes through `DeleteItemsUseCase`, which also deletes the media files (DEC-MED-010).
- DEC-SEL-004: amended by DEC-SCR-007: selection by criteria applies to the displayed items and adds to the current selection (union) instead of replacing it (RQ-SEL-004); `selectAll` keeps its name with union semantics.

| Decision | Risk | Mitigation |
|---|---|---|
| DEC-SEL-001 | Two providers watched by `HomeScreen` | Both lightweight; selectors limit rebuilds |
| DEC-SEL-002 | More complex build method | Default and selection app bars built separately |
| DEC-SEL-003 | User might miss the count | Count in the dialog body and in the app bar title |
| DEC-SEL-004 | Slow on very large lists (1000+) | Acceptable for a personal inventory; indexed queries later if needed |

## Alternatives Considered
- Dedicated `SelectionNotifier`: accepted (DEC-SEL-001).
- Selection fields merged into `ItemListNotifier`: rejected, violates single responsibility (streaming and sorting versus ephemeral UI selection) and rebuilds the list on every selection change.
- Local `StatefulWidget` state in `HomeScreen`: rejected, hard to unit-test and not reachable from the app bar actions without lifting state.

## Diagram

Static view: selection types (`lib/presentation/home/`).

```mermaid
classDiagram
    class SelectionState {
        +Set~String~ selectedIds
        +bool isActive
    }
    class SelectionNotifier {
        +enterSelectionMode(itemId)
        +toggleItem(itemId)
        +selectAll(ids)
        +cancel()
    }
    class SelectionAppBar
    class HomeScreen
    class ItemListNotifier
    class ItemRepository {
        <<interface>>
        +deleteItems(ids) Future
    }
    SelectionNotifier --> SelectionState
    HomeScreen --> SelectionNotifier : watches
    HomeScreen --> ItemListNotifier : watches
    HomeScreen --> SelectionAppBar : when isActive
    SelectionAppBar ..> SelectionNotifier : cancel, selectAll
    SelectionAppBar ..> ItemRepository : delete after confirmation
```

Dynamic view: selection interaction flow, reused from the decision record.

```mermaid
stateDiagram-v2
    [*] --> NormalMode
    NormalMode --> SelectionMode : Long-press (RQ-SEL-001)
    NormalMode --> ItemScreen : Tap item
    state SelectionMode {
        [*] --> ItemSelected
        ItemSelected --> ItemToggled : Toggle item
        ItemToggled --> ItemSelected : selection updated
        ItemSelected --> FilterSelect : Select by (RQ-SEL-003)
        FilterSelect --> ItemSelected : selectAll
    }
    SelectionMode --> ConfirmDialog : Delete (RQ-OBJ-011)
    ConfirmDialog --> NormalMode : Confirm, delete then cancel
    ConfirmDialog --> SelectionMode : Cancel dialog
    SelectionMode --> NormalMode : Cancel button (RQ-SEL-002)
```

Legacy: ADR-007 (D-28..D-31)
