# ADR-OBJ-002: Item edit interface

## Status
Accepted

## Context
The item creation interface (ADR-OBJ-001) was implemented and tested. The next critical-path requirement was RQ-OBJ-009: when the user taps an item in the list, the system displays an edit screen allowing the user to modify all item properties. The home screen already navigated to `AppRoutes.itemEdit` on tap, but no route was registered and no screen handled the edit path.

The creation form (`ItemFormScreen`) and its controller (`ItemFormController`, DEC-OBJ-003) already hold the fields, validation, mutations and save logic needed for editing. Only four aspects differ:

1. Initial state: edit pre-populates from an existing `Item`; create starts blank.
2. App bar title: "Edit item" versus "Add item".
3. Timestamps: edit preserves the original `createdAt` and only refreshes `updatedAt`; create stamps both.
4. Loading: edit needs an async fetch before the form is interactive; create is synchronous.

The repository `saveItem()` is an upsert, usable for both insert and update (DEC-DAT-005).

Requirements motivating the decisions: RQ-OBJ-009.

Design system: the visual values of the form follow the design-system ADR ADR-NFR-003, whose palette, typography and shapes are now defined by DEC-DOS-004 (ADR-DOS-001). Design system since PLAN-MIG-005: ADR-DSN-001 (FTR-DSN-001, RQ-DSN-001), which takes its global values from DEC-DOS-004.

## Decision

### DEC-OBJ-005: Item-id-keyed async notifier family
- **Statement**: The item form SHALL use `ItemFormController` as a code-generated `@riverpod` async notifier family keyed by `String? itemId`, whose `build()` returns a blank state when the id is null and loads the item through `ItemRepository.getItemById` otherwise, for one controller serving create and edit (RQ-OBJ-009).
- **Rationale**: DEC-OBJ-003 anticipated an id-parameterised controller; an async notifier is the Riverpod primitive for a build phase that may perform I/O; auto-dispose gives each edit navigation a fresh controller reloaded from the database; the mutation API stays the same after the mechanical `state = X` to `state = AsyncData(X)` change.

### DEC-OBJ-006: Form state factory from item
- **Statement**: The `ItemFormState` SHALL expose a `fromItem(Item)` factory and carry an immutable optional `createdAt`, used by `toItem()` as `createdAt ?? now`, for preserving the creation timestamp on edit (RQ-OBJ-009).
- **Rationale**: Carrying `createdAt` through the form state is the simplest explicit way to preserve it, with no repository or schema change since `saveItem()` is an upsert.

### DEC-OBJ-007: Single form screen with item-id mode
- **Statement**: The presentation SHALL use one `ItemFormScreen(itemId)` for create and edit, choosing title and provider instance from `itemId` and wrapping the body in `asyncValue.when(loading, error, data)`, for a single form implementation (RQ-OBJ-009).
- **Rationale**: Fields, layout, validation and save flow are identical in both modes; a separate edit screen would duplicate them; the nullable id determines the mode without flags or enums.

### DEC-OBJ-008: Path-parameter edit route
- **Statement**: The router SHALL apply a `GoRoute` for `AppRoutes.itemEdit` that extracts the `id` path parameter and builds `ItemFormScreen(itemId: id)`, declared after the literal `/item/new` route, for edit navigation and deep links (RQ-OBJ-009).
- **Rationale**: The route constant and the tap navigation already existed; only the registration was missing; keeping `/item/new` separate and first prevents the literal `new` from being captured as an id.

## Consequences
- DEC-OBJ-005: controller tests unwrap `AsyncValue`; computed getters `errors` and `isValid` guard on `state.hasValue`; create mode returns an immediate value, so no spinner is visible.
- DEC-OBJ-006: `copyWith` accepts `createdAt` for completeness, but no mutation method changes it.
- DEC-OBJ-007: the edit flow shows a progress indicator until the item is loaded; text controllers are synchronised with the loaded state once, on first data emission, to avoid cursor jumps. Extended by DEC-SCR-010 (ADR-SCR-002): item form v2 with sections, an always-visible Save action and a discard confirmation.
- DEC-OBJ-008: superseded by DEC-SCR-004 (ADR-SCR-002): `/item/:id` now opens the read-only detail view and the edit form moved to `/item/:id/edit` (`AppRoutes.itemEdit`); the literal-before-parameter ordering rule still applies to `/item/new`.

| Decision | Risk | Mitigation |
|---|---|---|
| DEC-OBJ-005 | Missed `AsyncValue` unwrap during migration | Compiler type errors; full test suite |
| DEC-OBJ-006 | None (additive) | Field immutable after construction |
| DEC-OBJ-007 | Cursor jumps from controller sync | One-time sync guarded by a flag |
| DEC-OBJ-008 | `/item/new` versus `/item/:id` ordering | Literal route declared first |

## Alternatives Considered
- Separate `EditItemFormController` duplicating mutations, validation and save: rejected, massive duplication (single responsibility split across two identical controllers, DRY violation).
- Keeping a synchronous notifier plus a `loadItem()` call from `initState()`: rejected, blank-form flash before data arrives, init timing coordinated by the screen, not idiomatic Riverpod.
- Async notifier family keyed by item id: accepted (DEC-OBJ-005).
- Separate `EditItemFormScreen`: rejected, duplicates the form (DEC-OBJ-007).

## Diagram

Static view: form types shared by create and edit (`lib/presentation/item_form/`).

```mermaid
classDiagram
    class ItemFormScreen {
        +String? itemId
    }
    class ItemFormController {
        +build(itemId) Future~ItemFormState~
        +errors Map
        +isValid bool
        +isDirty bool
        +save() Future~ItemSaveResult~
    }
    class ItemFormState {
        +DateTime? createdAt
        +fromItem(item)$ ItemFormState
        +toItem() Item
    }
    class ItemRepository {
        <<interface>>
        +getItemById(id) Future
        +saveItem(item) Future
    }
    class AppRoutes {
        +itemCreate$ String
        +itemEdit$ String
    }
    ItemFormScreen --> ItemFormController : watches family(itemId)
    ItemFormController --> ItemFormState
    ItemFormController ..> ItemRepository
    ItemFormScreen ..> AppRoutes : routed by
```

Dynamic view: edit-mode data flow, reused from the decision record (route path now `/item/:id/edit`, DEC-SCR-004).

```mermaid
sequenceDiagram
    actor U as User
    participant GR as GoRouter
    participant IFS as ItemFormScreen
    participant IFC as ItemFormController
    participant IR as ItemRepository
    participant DB as AppDatabase
    U->>GR: open edit route of item id
    GR->>IFS: ItemFormScreen(itemId: id)
    IFS->>IFC: watch itemFormControllerProvider(itemId: id)
    IFC->>IR: getItemById(id)
    IR->>DB: SELECT item, properties, tags, media
    DB-->>IR: ItemRow and associations
    IR-->>IFC: Item
    IFC-->>IFS: AsyncData(ItemFormState.fromItem(item))
    IFS->>IFS: populate text controllers once
    U->>IFS: Tap Save
    IFS->>IFC: save()
    IFC->>IFC: ItemValidator.validate(draft)
    IFC->>IR: saveItem(updatedItem)
    IR->>DB: UPSERT and replace properties, tags
    IFC-->>IFS: ItemSaveSuccess
    IFS->>GR: pop()
```

Legacy: ADR-006 (D-24..D-27)
