# ADR-DET-002: Item-to-item detail navigation

## Status
Accepted

## Context
RQ-DET-007 (FTR-DET-001, UX proposal 5 of session YOL) asks that, in the detail view, a horizontal swipe or a previous / next control displays the previous or next item of the displayed list (search, filters and sort applied). RQ-NFR-007 (FTR-NFR-001, UX proposal 8) adds keyboard shortcuts: Ctrl+S saves the item form, Ctrl+E edits and Ctrl+D duplicates the displayed item, Alt+Left and Alt+Right show the previous and next item in the detail view. Both requirements act on the same detail view, and the arrows shortcuts are the keyboard form of RQ-DET-007, so their decisions are recorded together here rather than in a separate NFR record.

Forces:

| Force | Source |
|---|---|
| The detail has two hosts: `ItemDetailScreen` (narrow, route `/item/:id`) and `ItemDetailPane` in the master-detail home (wide, `selectedItemIdProvider`), breakpoint 840 | RQ-NFR-003, DEC-SCR-004, DEC-SCR-005, `AppBreakpoints.masterDetail` |
| `displayedItemsProvider` already yields the displayed order (search, filters, sort; pending deletions excluded) | DEC-SCR-006, DEC-OBJ-012 |
| The detail body shows the main photo and a horizontal thumbnail strip (`ListView` with `Axis.horizontal`); the photo carousel (`PageView`) is on a separate route (`PhotoViewerScreen`) | `item_detail_pane.dart`, `photo_viewer_screen.dart` |
| On phones the detail app bar already collapses its actions so that the two-line title stays readable | RQ-DET-004, DEC-DET-001 |
| Existing shortcuts are `SingleActivator`s with `control: true` in `AppShortcuts`, bound with `CallbackShortcuts` above a `Focus(autofocus: true)`; Escape and Delete are ignored while a text field has the focus | RQ-NFR-004, DEC-SCR-011, `home_screen.dart` |
| In create mode the item form autofocuses the name field | `item_form_screen.dart` (`autofocusName`) |
| Duplicate logic lives in `ItemDetailActions` (RQ-OBJ-017) | `item_detail_actions.dart` |

Requirements motivating the decisions: RQ-DET-007, RQ-NFR-007, with RQ-DET-001, RQ-DET-004, RQ-NFR-003, RQ-NFR-004, RQ-OBJ-009, RQ-OBJ-017. Design system: ADR-DSN-001 (RQ-DSN-001).

## Decision

### DEC-DET-004: Displayed-list neighbour provider
- **Statement**: The detail view SHALL use an `adjacentItemsProvider(itemId)` derived from `displayedItemsProvider`, returning the previous and next item ids (null at the ends or when the item is not displayed), for adjacent item navigation in displayed-list order (RQ-DET-007).
- **Rationale**: The displayed list already applies search, filters, sort and pending deletions, so the order matches what the user sees with no duplicated logic; a pure `adjacentItemsOf` function is unit-testable.

### DEC-DET-005: Host-specific navigation callback
- **Statement**: The detail hosts SHALL pass an `onNavigate(id)` callback that replaces the route with `pushReplacement` on the narrow screen and updates `selectedItemIdProvider` on the wide pane, for moving to an adjacent item without stacking detail pages (RQ-DET-007, RQ-NFR-003).
- **Rationale**: Replacing the route keeps Back returning to the list after any number of moves; on the wide layout the list stays visible and its highlighted row follows the selection.

### DEC-DET-006: Detail previous-next controls
- **Statement**: The detail view SHALL show previous and next icon buttons with tooltips, disabled at the ends of the list, in a bottom bar on the narrow screen and in the action row of the wide pane, for visible adjacent navigation (RQ-DET-007, RQ-DET-004).
- **Rationale**: A bottom bar keeps the narrow app bar width for the two-line title (RQ-DET-004) and is in thumb reach on phones; the wide pane already has an action row above the content. Standard `IconButton`s take their metrics and colours from the theme built on the design tokens (ADR-DSN-001).

### DEC-DET-007: Fling detector around detail body
- **Statement**: The detail body SHALL wrap its content in a horizontal-drag `GestureDetector` that navigates when the fling velocity exceeds `kMinFlingVelocity` (towards the left: next, towards the right: previous), for swipe navigation (RQ-DET-007).
- **Rationale**: The thumbnail strip is a horizontal `Scrollable` deeper in the tree: its drag recognizer joins the gesture arena first and wins drags that start on it, so the strip keeps scrolling; vertical scrolling is unaffected because the detector claims only horizontal drags; the photo `PageView` is on its own route and cannot conflict. Evidence: `item_detail_pane.dart` (horizontal `ListView.separated`), `photo_viewer_screen.dart` (`PageView`).

### DEC-DET-008: Intent-based detail shortcuts
- **Statement**: The detail view SHALL bind Ctrl+E, Ctrl+D, Alt+Left and Alt+Right through `Shortcuts` and an `Action` whose `isEnabled` is false when the command is unavailable (no item, list end, or a text field has the focus for Alt+arrows), and the item form SHALL bind Ctrl+S with `CallbackShortcuts` to the Save button's handler, for keyboard coverage of RQ-NFR-007.
- **Rationale**: A disabled `Action` lets the key event continue to the text field (Alt+arrows move by word on macOS), whereas a `CallbackShortcuts` binding always consumes it; Ctrl+S calling `_onSave` guarantees the same validation and save path as the button (invalid input shows the errors and saves nothing). Activators follow `AppShortcuts` (`control: true`), as for RQ-NFR-004.

## Consequences
- DEC-DET-004: navigation is disabled for an item that is not in the displayed list (for example once an edit makes it fail the active filter).
- DEC-DET-005: on the narrow screen every move is a route transition; the detail screen re-reads its item through `itemDetailProvider(id)`.
- DEC-DET-006: the narrow bottom bar is hidden when both neighbours are null (single displayed item or item not displayed).
- DEC-DET-007: a mouse drag on Windows also triggers the swipe, which matches the touch behaviour.
- DEC-DET-008: shortcuts require the focus inside the host: the narrow detail screen adds a `Focus(autofocus: true)`, the home screen wraps its existing autofocused `Focus` (wide layout only, the item comes from `selectedItemIdProvider`), and the item form adds `Focus(autofocus: true)` only in edit mode so that the name field keeps its autofocus in create mode. Duplication moves to a top-level `duplicateItem` function shared by the button and Ctrl+D.

| Decision | Risk | Mitigation |
|---|---|---|
| DEC-DET-005 | Route animation on each move | Standard transition, signals the change of item |
| DEC-DET-007 | Accidental swipe while scrolling | Horizontal-only detector with a fling-velocity threshold |
| DEC-DET-008 | Focus lost after clicking a non-focusable area | Same limitation as the existing RQ-NFR-004 shortcuts; any focusable widget of the host restores them |

## Alternatives Considered
- `PageView` of all displayed items in the detail: rejected, it builds neighbour pages with their own providers and media, conflicts with the route-per-item model of DEC-SCR-004 and with the thumbnail strip.
- Pushing a new route per move: rejected, Back would walk through every visited item.
- Previous / next buttons in the narrow app bar: rejected, they take the width the two-line title needs (RQ-DET-004).
- `CallbackShortcuts` for all detail shortcuts with an in-callback text-field guard (existing practice): rejected for Alt+arrows, the binding would swallow the key in text fields; kept for Ctrl+S where no text-editing conflict exists.
- A separate ADR-NFR record for the shortcuts: rejected, the shortcuts are the keyboard form of RQ-DET-007 and share its hosts and callbacks.

## Diagram

Static view: navigation and shortcut types.

```mermaid
classDiagram
    class AdjacentItems {
        +String? previousId
        +String? nextId
    }
    class adjacentItemsProvider {
        <<provider>>
        +build(itemId) AdjacentItems
    }
    class displayedItemsProvider {
        <<provider>>
    }
    class AdjacentItemButtons
    class AdjacentItemSwipe
    class ItemDetailShortcuts {
        +String? itemId
        +onNavigate(id)
    }
    class ItemDetailScreen
    class ItemDetailPane
    class HomeScreen
    class ItemFormScreen
    adjacentItemsProvider --> displayedItemsProvider
    adjacentItemsProvider --> AdjacentItems
    AdjacentItemButtons ..> adjacentItemsProvider
    AdjacentItemSwipe ..> adjacentItemsProvider
    ItemDetailShortcuts ..> adjacentItemsProvider
    ItemDetailScreen --> AdjacentItemButtons : bottom bar
    ItemDetailScreen --> ItemDetailShortcuts
    ItemDetailPane --> AdjacentItemSwipe
    ItemDetailPane --> AdjacentItemButtons : wide action row
    HomeScreen --> ItemDetailShortcuts : wide layout
    ItemFormScreen ..> ItemFormScreen : Ctrl+S to onSave
```

Dynamic view: Alt+Right on the narrow and the wide layouts.

```mermaid
sequenceDiagram
    actor User
    participant SC as ItemDetailShortcuts
    participant Adj as adjacentItemsProvider
    participant Host as onNavigate
    participant Router as GoRouter
    participant Sel as selectedItemIdProvider
    User->>SC: Alt+Right
    SC->>Adj: nextId of current item
    alt nextId is null or text field focused
        SC-->>User: action disabled, key passes on
    else narrow screen
        SC->>Host: onNavigate(nextId)
        Host->>Router: pushReplacement(/item/nextId)
    else wide pane
        SC->>Host: onNavigate(nextId)
        Host->>Sel: select(nextId)
    end
```
