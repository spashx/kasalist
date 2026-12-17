# ADR-TAG-001: Tag administration interface

## Status
Accepted

## Context
The tag data layer was implemented and tested (ADR-DAT-001, ADR-DAT-002): `Tag` entity (id, name), `TagRepository` (`watchTags`, `getItemCountForTag`, `saveTag`, `deleteTag`), `Tags` and `ItemTags` Drift tables with `ON DELETE CASCADE` on `item_tags.tag_id`, `TagsDao`, `TagRepositoryImpl`, and the `tagListProvider` stream used by the home search (DEC-SCR-003). The route constant `AppRoutes.tagManagement = '/tags'` was declared but not registered in the router. Four requirements forming one interaction surface remained pending at the UI layer:

| Requirement | Need |
|---|---|
| RQ-TAG-001 | A tag management screen listing all existing tags |
| RQ-TAG-002 | Create, read, update and delete tags |
| RQ-TAG-003 | Show the number of affected items before a modification or deletion |
| RQ-TAG-004 | Deletion cascades silently (baseline DEC-NFR-005); a confirmation UI is required |

Constraints:
- RQ-TAG-004 is already enforced at database level by the cascade; the UI only confirms (RQ-TAG-003) before calling `deleteTag()`.
- `getItemCountForTag` already exists; no data-layer change is needed.
- The only router change is the registration of `/tags`.
- `tagListProvider` must not be duplicated or replaced.

The legacy record was left in status "Proposed"; the screen, notifier and dialogs exist in `lib/presentation/tag_management/`, so the decision is recorded as Accepted.

Requirements motivating the decisions: RQ-TAG-001, RQ-TAG-002, RQ-TAG-003, RQ-TAG-004.

Design system: the visual values of the screen and dialogs follow the design-system ADR ADR-NFR-003, whose palette, typography and shapes are now defined by DEC-DOS-004 (ADR-DOS-001). Design system since PLAN-MIG-005: ADR-DSN-001 (FTR-DSN-001, RQ-DSN-001), which takes its global values from DEC-DOS-004.

## Decision

### DEC-TAG-001: Separate tag mutation notifier
- **Statement**: The tag screen SHALL use a `@riverpod` `TagManagementNotifier` (async notifier of `void`) exposing `saveTag` and `deleteTag` through `TagRepository`, while the list keeps streaming from `tagListProvider`, for tag mutations with surfaced errors (RQ-TAG-002).
- **Rationale**: An async notifier of `void` maps to operations whose only result is success or error; keeping mutations separate means `tagListProvider` does not rebuild on loading or error states; consistent with the list and selection notifier split; UUID generation stays at the call site so the notifier depends only on the repository abstraction.

### DEC-TAG-002: Dedicated tags route registration
- **Statement**: The router SHALL apply a `GoRoute` for `AppRoutes.tagManagement` building `TagManagementScreen`, with no path parameter, for reaching the tag screen (RQ-TAG-001).
- **Rationale**: The constant already existed; registering the route is the minimum change to make the screen reachable and enables deep links to `/tags`.

### DEC-TAG-003: Home app bar tag icon
- **Statement**: The home screen SHALL expose a tag icon button (`Icons.label_outline`) in its default app bar, hidden in selection mode, navigating to the tag screen, for entry into tag administration (RQ-TAG-001).
- **Rationale**: Tag administration is a global concern, so the home app bar is its natural entry point; consistent with the existing `AppBar.actions` pattern; one constant and one button is the smallest change.

### DEC-TAG-004: Reactive tag list screen
- **Statement**: The presentation SHALL use a `TagManagementScreen` consumer widget rendering `tagListProvider` as a list of tiles (label icon, name, trailing rename and delete buttons), an empty-state message and a create FAB, with item counts shown in the dialogs rather than on tiles, for listing and managing tags (RQ-TAG-001, RQ-TAG-002).
- **Rationale**: RQ-TAG-003 only requires the count before a change; per-tile counts would mean one query per tag on every rebuild; the reactive stream refreshes the list after any create, rename or delete.

### DEC-TAG-005: Modal tag name dialog
- **Statement**: The tag screen SHALL use a `showTagEditDialog` modal dialog with a single name field for create and rename, showing "used by N items" when renaming a used tag, with the count loaded before the dialog opens and Save disabled for an empty trimmed name, for tag naming (RQ-TAG-002, RQ-TAG-003).
- **Rationale**: Loading the count before opening keeps async logic out of the dialog builder; disabling Save gives immediate validation feedback; rename reuses `Tag.copyWith`.

### DEC-TAG-006: Count-aware tag deletion dialog
- **Statement**: The tag screen SHALL use a `showTagDeleteDialog` function that fetches the item count, shows a count-dependent confirmation with an error-coloured Delete action and then calls `TagManagementNotifier.deleteTag`, leaving link removal to the database cascade, for confirmed tag deletion (RQ-TAG-003, RQ-TAG-004).
- **Rationale**: Mirrors the item deletion dialog of DEC-SEL-003 enriched with the tag-specific count; fetching the count inside the function keeps the call site simple; a dedicated file respects single responsibility.

## Consequences
- DEC-TAG-001: new file `tag_management_notifier.dart` (plus generated part); widgets watch `tagListProvider` for the list and the notifier only for errors, surfaced by a `ref.listen` SnackBar in `TagManagementScreen`.
- DEC-TAG-002: the router imports `TagManagementScreen`; `/tags` has no parameter and no conflict with item routes.
- DEC-TAG-003: superseded by DEC-SCR-006 (ADR-SCR-002): the entry point moved to the home overflow menu (`HomeOverflowMenu`, with Settings and About).
- DEC-TAG-004: `_TagTile` stays private to the screen file. Amended by DEC-SCR-012: each tile now shows its item count from one grouped query (`watchTagUsage`, `tagUsageProvider`) for RQ-TAG-006, and tags are sorted by name.
- DEC-TAG-005: the rename handler awaits the count before opening the dialog; the dialog uses local state for the Save button. Amended by DEC-SCR-012: name uniqueness is validated with `isTagNameAvailable` (RQ-TAG-005).
- DEC-TAG-006: the function takes the `WidgetRef` from the calling widget, coupling the dialog to Riverpod as the filter-select sheet of DEC-SEL-004 already does.

| Decision | Risk | Mitigation |
|---|---|---|
| DEC-TAG-001 | Duplicates repository calls | The notifier wraps, does not duplicate |
| DEC-TAG-002 | Item route precedence must be preserved | `/tags` has no parameter |
| DEC-TAG-003 | Icon may clash with future actions | At most two icons in the default app bar |
| DEC-TAG-004 | User sees the impact count only at action time | Required by RQ-TAG-003; common pattern (GitHub label deletion) |
| DEC-TAG-005 | Delay before the rename dialog opens | Local count query under 1 ms |
| DEC-TAG-006 | Dialog coupled to Riverpod | Pattern already used by the filter-select sheet |

## Alternatives Considered
- Entry point (DEC-TAG-003): navigation drawer rejected (global drawer pattern with no other requirement, over-engineering); second FAB rejected (Flutter has one FAB slot, reserved for adding items, RQ-OBJ-005); entry from the item form tag area rejected (buried, low discoverability).
- Tile layout (DEC-TAG-004): swipe-to-delete with long-press rename rejected (bypasses the confirmation of RQ-TAG-003, gestures undiscoverable on desktop); three-dot popup per tile rejected (an extra tap for only two actions).
- Create and rename (DEC-TAG-005): inline tile editing rejected (unclear affordance on desktop, focus handling, hard to show the count); dedicated edit screen rejected (routing complexity for a single-field entity).
- State management (DEC-TAG-001): turning `tagListProvider` into a full notifier with CRUD rejected (complicates the home search consumer); calling the repository from widgets rejected (business logic in widgets, untestable without widget tests).

## Diagram

Static view: tag administration types (`lib/presentation/tag_management/`, `lib/domain/`).

```mermaid
classDiagram
    class Tag {
        +String id
        +String name
    }
    class TagRepository {
        <<interface>>
        +watchTags() Stream
        +watchTagUsage() Stream
        +getItemCountForTag(tagId) Future
        +saveTag(tag) Future
        +deleteTag(tagId) Future
    }
    class TagManagementNotifier {
        +saveTag(tag) Future
        +deleteTag(tagId) Future
    }
    class TagManagementScreen
    class showTagEditDialog {
        <<function>>
    }
    class showTagDeleteDialog {
        <<function>>
    }
    class tagListProvider {
        <<provider>>
    }
    TagManagementScreen --> tagListProvider : watches
    TagManagementScreen --> TagManagementNotifier : listens for errors
    TagManagementScreen ..> showTagEditDialog
    TagManagementScreen ..> showTagDeleteDialog
    TagManagementNotifier ..> TagRepository
    tagListProvider ..> TagRepository
    TagRepository ..> Tag
```

Dynamic view: tag screen interaction flow, reused from the decision record (entry point now the overflow menu, DEC-SCR-006).

```mermaid
stateDiagram-v2
    [*] --> ListTags
    state "Tag list" as ListTags {
        [*] --> EmptyState : no tags
        [*] --> TagItems : tags exist
    }
    TagItems --> CreateDialog : Tap FAB
    TagItems --> RenameDialog : Tap edit icon
    TagItems --> DeleteDialog : Tap delete icon
    state "Create dialog" as CreateDialog {
        [*] --> EnterName
        EnterName --> SaveCreate : Save, name not empty
        EnterName --> [*] : Cancel
    }
    SaveCreate --> ListTags : tag inserted, stream emits
    state "Rename dialog" as RenameDialog {
        [*] --> LoadCount
        LoadCount --> EditName : count loaded (RQ-TAG-003)
        EditName --> SaveRename : Save, name not empty
        EditName --> [*] : Cancel
    }
    SaveRename --> ListTags : tag updated, stream emits
    state "Delete dialog" as DeleteDialog {
        [*] --> LoadCount2
        LoadCount2 --> ShowConfirm : count loaded (RQ-TAG-003)
        ShowConfirm --> ExecuteDelete : Confirm
        ShowConfirm --> [*] : Cancel
    }
    ExecuteDelete --> ListTags : cascade removes item_tags (RQ-TAG-004)
```

Legacy: ADR-010 (D-41..D-46)
