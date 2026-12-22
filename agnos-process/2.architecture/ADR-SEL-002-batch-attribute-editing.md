# ADR-SEL-002: Batch attribute editing

## Status
Accepted

## Context
RQ-SEL-006 (FTR-SEL-001, UX proposal 3 of session YOL) asks that, in multi-selection mode, the user can assign a room, a category or a tag to every selected item at once: the room or category replaces the current value, the tag is added to the existing tags, and every other property stays unchanged. Before this decision the selection app bar (DEC-SEL-002, amended by DEC-SCR-007) only offered cancel, select by, export and delete, so a common room had to be set item by item through the edit form (RQ-OBJ-009).

Forces:

| Force | Source |
|---|---|
| `ItemRepository` has no batch update: only `saveItem(Item)` (one transaction per item: row, properties, tags, media) and `deleteItems(ids)` | `lib/domain/repositories/item_repository.dart`, `lib/data/repositories/item_repository_impl.dart` |
| Six test fakes implement `ItemRepository` directly: a new interface method would force edits in five unrelated test files | `test/` (grep `implements ItemRepository`) |
| The edit form refreshes `updatedAt` to `DateTime.now().toUtc()` on every save and keeps `createdAt` (DEC-OBJ-006) | `ItemFormState.toItem` |
| Room and category suggestions already exist in the form (RQ-OBJ-018, `AutocompleteTextField`, distinct sorted values) | `lib/presentation/item_form/` |
| Tag choice and inline tag creation already exist (`TagPicker`, RQ-OBJ-008) | `lib/presentation/item_form/widgets/tag_picker.dart` |
| Selection actions must keep the design-system tokens and localised texts | RQ-DSN-001, ADR-DSN-001, RQ-NFR-002, RQ-NFR-006 |

Requirements motivating the decisions: RQ-SEL-006, with RQ-SEL-001, RQ-SEL-003, RQ-OBJ-001, RQ-OBJ-002, RQ-OBJ-018. Design system: ADR-DSN-001 (RQ-DSN-001).

## Decision

### DEC-SEL-005: Assignment use case over per-item saves
- **Statement**: The domain layer SHALL expose an `AssignItemsAttributeUseCase` that applies a sealed `ItemAttributeAssignment` (room, category or tag) to each selected item read with `getItemById`, refreshes its `updatedAt`, and persists it with the existing `saveItem`, for batch attribute assignment (RQ-SEL-006).
- **Rationale**: Reusing `saveItem` keeps one persistence path and its per-item transaction, so an edited item is stored exactly as a form save would store it; no repository, DAO or test-fake change is needed (evidence: `ItemRepository` exposes only `saveItem` and `deleteItems`; five test fakes implement the interface). A personal inventory selection is small, so N sequential transactions are acceptable.

### DEC-SEL-006: Edit selection menu in selection app bar
- **Statement**: The selection app bar SHALL expose an "Edit selection" popup menu offering Assign a room, Assign a category and Add a tag, each opening a dialog that reuses `AutocompleteTextField` (suggestions from the existing values) or `TagPicker`, then running the use case, leaving selection mode and showing a localised snackbar with the number of updated items, for batch editing from the selection (RQ-SEL-006, RQ-OBJ-018).
- **Rationale**: One menu keeps the app bar within its width on phones (three new icons would crowd it); reusing the form widgets keeps the same suggestion and tag-creation behaviour; the confirmation snackbar mirrors the deletion feedback of DEC-OBJ-014.

## Consequences
- DEC-SEL-005: the batch is not atomic: if a save fails mid-way, the items saved before the failure keep the new value and an error snackbar is shown; the item list stream emits once per saved item. An item deleted meanwhile (null from `getItemById`) is skipped and not counted.
- DEC-SEL-005 (TASK-NFR-015): `AssignItemsAttributeUseCase.call` takes an `isPendingDeletion` predicate (default: none), checked after each read; the selection action passes the ids of `PendingDeletionNotifier` (DEC-OBJ-012), so an item whose deferred deletion is scheduled or running is skipped and never re-inserted by a late save (RQ-OBJ-022).
- DEC-SEL-005: a tag already present on an item is not added twice; a room or category equal to the current value still refreshes `updatedAt`.
- DEC-SEL-006: `ItemFormController.distinctSorted` becomes public so the dialogs share the suggestion rule of RQ-OBJ-018; the confirm button stays disabled while the value is blank (the category is mandatory, RQ-OBJ-001).

| Decision | Risk | Mitigation |
|---|---|---|
| DEC-SEL-005 | Partial update on a storage failure | Error snackbar; the user can repeat the assignment (idempotent) |
| DEC-SEL-005 | Many stream emissions on a large selection | Personal inventory sizes; batch API can be added later behind the same use case |
| DEC-SEL-006 | Feature hidden behind a menu | Tooltip and edit icon on the menu button |

## Alternatives Considered
- New `ItemRepository.saveItems(List<Item>)` in one Drift transaction: rejected for now; atomic and one stream emission, but a public API change touching the DAO and five unrelated test fakes for a gain invisible at personal-inventory sizes. The use case keeps the option open.
- Opening the edit form for several items: rejected, the form is built for one item (media session, validation) and would blur which fields are applied.
- Three separate app bar icons: rejected, they overflow the selection app bar on phone widths.

## Diagram

Static view: batch assignment types.

```mermaid
classDiagram
    class ItemAttributeAssignment {
        <<sealed>>
        +applyTo(Item item) Item
    }
    class RoomAssignment {
        +String room
    }
    class CategoryAssignment {
        +String category
    }
    class TagAssignment {
        +String tagId
    }
    class AssignItemsAttributeUseCase {
        +call(ids, assignment) Future~int~
    }
    class ItemRepository {
        <<interface>>
        +getItemById(id) Future~Item?~
        +saveItem(item) Future
    }
    class SelectionAppBar
    class BatchEditDialogs
    ItemAttributeAssignment <|-- RoomAssignment
    ItemAttributeAssignment <|-- CategoryAssignment
    ItemAttributeAssignment <|-- TagAssignment
    AssignItemsAttributeUseCase --> ItemRepository
    AssignItemsAttributeUseCase ..> ItemAttributeAssignment
    SelectionAppBar ..> BatchEditDialogs : Edit selection menu
    SelectionAppBar ..> AssignItemsAttributeUseCase : via assignToSelection
```

Dynamic view: assigning a room to the selection.

```mermaid
sequenceDiagram
    actor User
    participant Bar as SelectionAppBar
    participant Dialog as Assign room dialog
    participant UC as AssignItemsAttributeUseCase
    participant Repo as ItemRepository
    participant Sel as SelectionNotifier
    User->>Bar: Edit selection > Assign a room
    Bar->>Dialog: open with existing rooms
    User->>Dialog: type "Office", Apply
    Dialog-->>Bar: "Office"
    Bar->>UC: call(selectedIds, RoomAssignment("Office"))
    loop each selected id
        UC->>Repo: getItemById(id)
        UC->>Repo: saveItem(item with room, updatedAt now)
    end
    UC-->>Bar: updated count
    Bar->>Sel: cancel()
    Bar-->>User: snackbar "3 items updated"
```
