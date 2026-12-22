# ADR-OBJ-003: Item capture flexibility

## Status
Accepted

## Context
Two UX proposals retained in session YOL (PLAN-NFR-005) relax how items are captured and removed:

| Requirement | Need |
|---|---|
| RQ-OBJ-006 (amended) | Saving requires only the name and the acquisition date |
| RQ-OBJ-021 | An item without category or main photo is saved and flagged as incomplete in the list, the grid and the detail view |
| RQ-OBJ-022 | A confirmed deletion (RQ-OBJ-011, RQ-OBJ-016) can be undone for 5 seconds; without Undo the item and its media files are deleted (RQ-MED-005) |

State before this ADR:
- `ItemValidator.validate` (`lib/domain/validation/item_validation.dart`) reported `nameRequired`, `categoryRequired` and `mainPhotoRequired`; `ItemFormController.save` refused to persist while any error remained. `acquisitionDate` is a non-nullable `DateTime` that the form initialises to the current date, so it is always present.
- The deferred error display (RQ-OBJ-012) showed the category and main photo errors under their fields after a save attempt.
- Deletion called `DeleteItemsUseCase` (rows then media folders, DEC-MED-010) immediately after the confirmation dialog, from the selection app bar, the Delete shortcut (`deleteSelectedItems`) and the detail view (`ItemDetailActions`). Media files are deleted irreversibly, so an "undo by re-insertion" would have to copy every encrypted file aside first.
- `ScaffoldMessenger` keeps a `SnackBar` that carries an action on screen until dismissed (`persist` defaults to `action != null` in the Flutter 3.44 SDK, `snack_bar.dart`), so an Undo snack bar does not time out by itself.

Requirements motivating the decisions: RQ-OBJ-006, RQ-OBJ-021, RQ-OBJ-022, RQ-OBJ-011, RQ-OBJ-012, RQ-OBJ-016, RQ-MED-005. Later consumers of the completeness rule: RQ-SCR-013 (incomplete filter), RQ-INV-003 (room inventory summary).

Design system: the incomplete indicator and the Undo snack bar take their visual values from ADR-DSN-001 (RQ-DSN-001) tokens and the theme colour scheme.

## Decision

### DEC-OBJ-009: Name-only mandatory save check
- **Statement**: The `ItemValidator` SHALL report the blank name as the only mandatory-field error, so that `ItemFormController.save` persists an item without category or main photo (RQ-OBJ-006, RQ-OBJ-021).
- **Rationale**: The acquisition date is always present by construction, so the name is the only field the user can leave empty that still blocks saving; the codes `categoryRequired` and `mainPhotoRequired` and their messages are removed, which keeps the deferred error display (RQ-OBJ-012) free of non-blocking errors. `ItemMandatoryFields` keeps the four keys: they still name the properties that cannot be removed from the property collection (RQ-OBJ-004).

### DEC-OBJ-010: Pure item completeness predicate
- **Statement**: The domain SHALL expose the pure functions `incompleteFieldsOf(Item)` (set of `IncompleteField.category` and `IncompleteField.mainPhoto`) and `isIncomplete(Item)` in `lib/domain/validation/item_completeness.dart`, for the incomplete state (RQ-OBJ-021).
- **Rationale**: A pure function of existing item fields needs no schema change, is computed on the fly like the dossier rules (DEC-DOS-001), and is reusable by the incomplete filter (RQ-SCR-013) and the room inventory summary (RQ-INV-003). Returning the missing fields lets the indicator tooltip say what to complete.

### DEC-OBJ-011: Incomplete badge widget
- **Statement**: The presentation layer SHALL use one `IncompleteBadge` widget, rendered as a labelled chip in the list tile and the detail view and as an icon in the grid card, with a localised tooltip naming the missing fields, for the incomplete indicator (RQ-OBJ-021, ADR-DSN-001).
- **Rationale**: One widget keeps the three places consistent and mirrors `WarrantyBadge` (DEC-SCR-009); the grid card has no room for a label over the photo, so it shows the icon only and keeps the label in the tooltip and semantics.

### DEC-OBJ-012: Timer-deferred deletion notifier
- **Statement**: The presentation layer SHALL use a keep-alive `PendingDeletionNotifier` that holds the ids of confirmed deletions, starts one timer of `deletionUndoDelay` (5 s) per batch, calls `DeleteItemsUseCase` when the timer ends and drops the batch on `undo`, for undoable deletion (RQ-OBJ-022).
- **Rationale**: Deferring the irreversible step keeps the rows, tags and encrypted media untouched during the Undo window, so Undo restores them exactly without copying files; if the application is closed during the delay the timers are cancelled and the items simply remain (safe failure). Keep-alive lets the deletion finish after the detail screen that started it is closed.

### DEC-OBJ-013: Pending-deletion exclusion in item list
- **Statement**: The `ItemListNotifier` SHALL exclude the ids held by `PendingDeletionNotifier` from its emitted list, for the immediate disappearance of deleted items (RQ-OBJ-022).
- **Rationale**: Every consumer of the item list (displayed items, summaries, dossier dashboard, filter options, selection) is fed by `ItemListNotifier`, so one exclusion point keeps them consistent; the notifier caches the sorted repository list and re-filters on a pending change without re-subscribing to the database stream.

### DEC-OBJ-014: Timed undo snack bar
- **Statement**: The deletion flows SHALL show, through a shared `scheduleUndoableDeletion` helper, a non-persistent `SnackBar` lasting `deletionUndoDelay` with the deleted count and an Undo action that calls `PendingDeletionNotifier.undo`, for the Undo offer (RQ-OBJ-022, ADR-DSN-001).
- **Rationale**: The snack bar is the Material pattern for a transient undo; `persist: false` is required because the SDK keeps action snack bars on screen otherwise; the helper is shared by the home screen (selection app bar and Delete shortcut) and the detail view, and the snack bar is shown on the root messenger so it survives the closing of the detail screen. The confirmation dialog (RQ-OBJ-011) is unchanged.

## Consequences
- DEC-OBJ-009: existing tests expecting the category and main photo errors were updated to the new behaviour; the category label loses its required marker; `PhotosSection` no longer receives an error text from the form.
- DEC-OBJ-010: an item with a blank category shows an empty category in the list subtitle, the PDF report and the ZIP export; `itemSubtitle` omits the empty part instead of printing a leading separator.
- DEC-OBJ-011: new localised strings (label and three tooltips, en and fr).
- DEC-OBJ-012: the deletion only reaches the database 5 s after the confirmation; an export started during the window still sees the items (they are still stored).
- DEC-OBJ-013: `ItemListNotifier` now depends on `PendingDeletionNotifier`; sorting applies to the cached full list.
- DEC-OBJ-014: deletion tests advance the fake clock by the undo delay before checking the repository.
- DEC-OBJ-012 (TASK-NFR-015): a failed deferred delete no longer escapes the timer callback: `PendingDeletionNotifier` catches it, shows the items again and emits the batch size on its `failures` broadcast stream, which the home screen turns into a localised snack bar (`itemsDeletionFailed`, en and fr).
- DEC-OBJ-012 (TASK-NFR-015): a write must not re-insert a deleted item: the edit form save returns `ItemSaveItemDeleted` (localised message `itemFormItemDeleted`, form closed) when its item is gone or pending deletion, checked after the read so that a deletion still running counts; creation is unchanged.

| Decision | Risk | Mitigation |
|---|---|---|
| DEC-OBJ-009 | Many items saved without proof photo | Incomplete indicator (DEC-OBJ-011), incomplete filter (RQ-SCR-013) |
| DEC-OBJ-012 | Application killed during the 5 s window | Items remain stored: no data loss, the user deletes again |
| DEC-OBJ-012 | Undo tapped after the timer fired | `undo` of an unknown batch is a no-op; the snack bar times out with the same delay |
| DEC-OBJ-013 | Detail view still shows a pending item | Detail screen closes, master-detail selection is cleared on delete |

## Alternatives Considered
- Keep category mandatory and only relax the photo: rejected, RQ-OBJ-021 names both fields.
- Persist an `incomplete` column: rejected, a derived value would duplicate item fields and need a migration (DEC-OBJ-010 chosen).
- Immediate deletion with re-insertion on Undo: rejected, media files are deleted by DEC-MED-010 and restoring them would require copying every encrypted file aside before deleting.
- Soft-delete column in the database: rejected, requires a schema migration and filtering in every query for a 5-second window.
- Timer owned by the snack bar (`SnackBar.onVisible` / closed reason): rejected, the snack bar lifetime depends on the UI (route changes, accessibility, messenger queue) and its closing cannot be unit-tested without widgets.

## Diagram

Static view: completeness and deferred deletion types.

```mermaid
classDiagram
    class Item
    class IncompleteField {
        <<enumeration>>
        category
        mainPhoto
    }
    class ItemCompleteness {
        <<functions>>
        +incompleteFieldsOf(Item) Set~IncompleteField~
        +isIncomplete(Item) bool
    }
    class ItemValidator {
        +validate(Item) Map
    }
    class IncompleteBadge {
        +Item item
        +bool compact
    }
    class PendingDeletion {
        +int id
        +List~String~ itemIds
    }
    class PendingDeletionNotifier {
        +Set~String~ state
        +schedule(ids) PendingDeletion
        +undo(PendingDeletion) bool
    }
    class ItemListNotifier
    class DeleteItemsUseCase {
        +call(ids) Future
    }
    ItemCompleteness ..> Item
    ItemCompleteness --> IncompleteField
    IncompleteBadge ..> ItemCompleteness
    ItemValidator ..> Item : name only
    PendingDeletionNotifier --> PendingDeletion
    PendingDeletionNotifier ..> DeleteItemsUseCase : after deletionUndoDelay
    ItemListNotifier ..> PendingDeletionNotifier : excludes pending ids
```

Dynamic view: confirmed deletion with and without Undo.

```mermaid
sequenceDiagram
    actor User
    participant UI as Home or detail view
    participant P as PendingDeletionNotifier
    participant L as ItemListNotifier
    participant U as DeleteItemsUseCase
    User->>UI: Delete, confirm (RQ-OBJ-011)
    UI->>P: schedule(ids)
    P-->>L: pending ids changed
    L-->>UI: list without the items
    UI->>User: SnackBar "N deleted" + Undo (5 s)
    alt Undo within 5 s
        User->>UI: Undo
        UI->>P: undo(batch)
        P-->>L: pending ids cleared
        L-->>UI: items shown again
    else delay elapsed
        P->>U: call(ids)
        U-->>P: rows and media deleted (RQ-MED-005)
        P-->>L: pending ids cleared
    end
```
