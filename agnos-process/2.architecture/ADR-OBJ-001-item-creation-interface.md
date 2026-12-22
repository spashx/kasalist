# ADR-OBJ-001: Item creation interface

## Status
Accepted

## Context
The data layer (ADR-DAT-001, ADR-DAT-002) persists, validates (`ItemValidator`, DEC-DAT-008) and exposes items, tags and media through typed repository interfaces. The next deliverable was the presentation layer for item creation. Four requirements had to be addressed together because they share state:

- RQ-OBJ-005: a creation form for all item properties.
- RQ-OBJ-006: mandatory-field validation gates the Save action.
- RQ-OBJ-007: after save, the item appears at the correct position in the sorted list, which needs a sort-aware list state shared by the home screen and the post-save navigation.
- RQ-OBJ-008: the form lets the user pick an existing tag or create one inline.

The list sort contract also serves RQ-SCR-001, RQ-SCR-002 and RQ-SCR-003 (default sort). Stream-based Drift queries do not re-sort automatically when a field changes.

Requirements motivating the decisions: RQ-OBJ-005, RQ-OBJ-006, RQ-OBJ-007, RQ-OBJ-008, RQ-SCR-001, RQ-SCR-002, RQ-SCR-003.

Design system: the visual values of these screens follow the design-system ADR ADR-NFR-003, whose palette, typography and shapes are now defined by DEC-DOS-004 (ADR-DOS-001). Design system since PLAN-MIG-005: ADR-DSN-001 (FTR-DSN-001, RQ-DSN-001), which takes its global values from DEC-DOS-004.

## Decision

### DEC-OBJ-001: SortOption domain value object
- **Statement**: The domain layer SHALL expose a `SortOption` value object (sort field `ItemSortField` plus direction) in `lib/domain/value_objects/sort_option.dart`, applied in the presentation provider rather than in Drift queries, for an ORM-independent sort contract (RQ-OBJ-007, RQ-SCR-002, RQ-SCR-003).
- **Rationale**: A presentation-layer sort over `watchItems()` keeps domain and data free of sort knowledge; a domain value object can be reused by export or filter requirements without referencing Flutter.

### DEC-OBJ-002: Stream-backed list notifier
- **Statement**: The home screen SHALL use `ItemListNotifier`, a code-generated `@riverpod` async notifier that watches `ItemRepository.watchItems()` and applies the active `SortOption` before emitting, for the sorted item list (RQ-OBJ-007, RQ-SCR-001).
- **Rationale**: An async notifier models the loading, data and error states of a stream-backed list without manual state handling; sorting in the notifier lets the user change the sort without reopening a database cursor.

### DEC-OBJ-003: Typed-setter draft form notifier
- **Statement**: The item form SHALL use `ItemFormController`, a code-generated `@riverpod` notifier exposing typed mutation methods (`setName`, `setCategory`, `setAcquisitionDate`, `setSerialNumber`, `addTag`, `removeTag`, `setCustomProperty`, `removeCustomProperty`) and a `save()` returning a sealed `ItemSaveResult`, for the draft item state (RQ-OBJ-005, RQ-OBJ-006).
- **Rationale**: The initial draft is built synchronously; typed setters, rather than one `updateDraft(Item)`, prevent the form from overwriting unrelated fields; a sealed result (`ItemSaveSuccess` / `ItemSaveFailure`) lets the UI navigate or report errors without exception coupling.

### DEC-OBJ-004: TagPicker chips with inline creation
- **Statement**: The item form SHALL use a `TagPicker` consumer widget showing every existing tag as a toggle chip plus a "New tag" chip that opens an inline dialog, for tag selection and creation within the form (RQ-OBJ-008).
- **Rationale**: An inline dialog keeps the user in the create or edit flow without back navigation; watching the tag stream shows a newly created tag immediately.

## Consequences
- DEC-OBJ-001: the default sort is name ascending (RQ-SCR-003). Amended by DEC-NFR-019 (items lacking the sort key placed last, ties by name) and by DEC-SCR-006 (sort menu on the home screen, sort option persisted in `AppSettings` for RQ-SCR-005).
- DEC-OBJ-002: the notifier owns the current `SortOption` and exposes `setSort`; it re-sorts on every stream emission or sort change (O(n log n), acceptable for home catalogues under 10 000 items). In the current code the initial sort is loaded from the settings repository and `setSort` persists the choice (RQ-SCR-005).
- DEC-OBJ-003: errors are derived live from the draft and the Save button reads them (RQ-OBJ-006); the controller is auto-disposed, so each form navigation gets a fresh draft. Superseded by DEC-OBJ-005 (ADR-OBJ-002): the controller became an async notifier family keyed by item id; the typed-setter API was kept.
- DEC-OBJ-004: tag creation calls `TagRepository.saveTag` with a new UUID; the dialog requires a non-empty name. Amended by DEC-SCR-012: tag-name uniqueness is checked with `isTagNameAvailable`, shared with the tag administration screen.
- A save failure is surfaced with a `SnackBar` on `ItemSaveFailure`.

| Decision | Risk | Mitigation |
|---|---|---|
| DEC-OBJ-001 | Re-sort on every stream emission | Acceptable under 10 000 items; revisit for large sets |
| DEC-OBJ-002 | Error state must reach the user | `SnackBar` on `ItemSaveFailure` |
| DEC-OBJ-003 | More boilerplate than one `copyWith` call | Explicit API prevents state drift |
| DEC-OBJ-004 | Dialog blocks form interaction | Intentional; keeps the flow focused |

## Alternatives Considered
- Sorting in Drift queries (DEC-OBJ-001): rejected, streams do not re-sort on field changes and the domain would depend on the ORM for its sort contract.
- A single `updateDraft(Item)` mutation (DEC-OBJ-003): rejected, risk of overwriting unrelated fields.
- Full navigation push to create a tag (DEC-OBJ-004): rejected, forces back navigation out of the form.

## Diagram

Static view: list, sort and form types (`lib/domain/value_objects/`, `lib/presentation/home/`, `lib/presentation/item_form/`).

```mermaid
classDiagram
    class SortOption {
        +ItemSortField field
        +SortDirection direction
        +sorted(items) List~Item~
    }
    class ItemSortField {
        <<enumeration>>
    }
    class SortDirection {
        <<enumeration>>
    }
    class ItemListNotifier {
        +build() Stream~ItemListState~
        +setSort(sort) Future
    }
    class ItemListState {
        +List~Item~ items
        +SortOption sort
    }
    class ItemFormController {
        +setName(value)
        +setCategory(value)
        +addTag(tagId)
        +save() Future~ItemSaveResult~
    }
    class ItemSaveResult {
        <<sealed>>
    }
    class ItemSaveSuccess
    class ItemSaveFailure
    class TagPicker
    class ItemRepository {
        <<interface>>
    }
    class TagRepository {
        <<interface>>
    }
    SortOption --> ItemSortField
    SortOption --> SortDirection
    ItemListNotifier --> ItemListState
    ItemListState --> SortOption
    ItemListNotifier ..> ItemRepository : watchItems
    ItemFormController ..> ItemRepository : saveItem
    ItemFormController ..> ItemSaveResult
    ItemSaveSuccess --|> ItemSaveResult
    ItemSaveFailure --|> ItemSaveResult
    TagPicker ..> TagRepository : watchTags, saveTag
```

Dynamic view: creating an item and seeing it in the sorted list (RQ-OBJ-006, RQ-OBJ-007).

```mermaid
sequenceDiagram
    actor U as User
    participant F as ItemFormScreen
    participant C as ItemFormController
    participant V as ItemValidator
    participant R as ItemRepository
    participant L as ItemListNotifier
    U->>F: Fill fields, tap Save
    F->>C: save()
    C->>V: validate(draft)
    alt Errors present
        V-->>C: errors
        C-->>F: ItemSaveFailure
    else Valid
        C->>R: saveItem(draft)
        R-->>L: watchItems() emits
        L->>L: apply SortOption
        C-->>F: ItemSaveSuccess
        F-->>U: Back to sorted list
    end
```

Legacy: ADR-005 (D-20..D-23)
