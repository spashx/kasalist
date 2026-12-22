# ADR-SCR-001: Text search

## Status
Accepted

## Context
The home screen displayed a sorted item list (RQ-SCR-001, RQ-SCR-003) and supported multi-selection (ADR-SEL-001), but offered no way to filter items by text. RQ-SCR-004 requires a text search bar on the main screen filtering items by the searched fields below (list made explicit in RQ-SCR-004 by RQ-MIG-008).

The searched fields are:

| Field | Type | Source |
|---|---|---|
| `name` | `String` | `Item.name` |
| `category` | `String` | `Item.category` |
| `serialNumber` | `String?` | `Item.serialNumber` |
| `customProperties` | `Map<String, String>` | keys and values |
| tag names | `String` | resolved from `Item.tagIds` through `TagRepository` |

`acquisitionDate`, `createdAt` and `updatedAt` are excluded: dates have no meaningful free-text form and are better served by a dedicated date-range filter.

Existing state: `ItemListNotifier` (DEC-OBJ-002) streams the sorted items, fully loaded in memory (no pagination); `SelectionNotifier` (DEC-SEL-001) replaces the app bar in selection mode (DEC-SEL-002); `Item` holds only tag ids, so tag names must be resolved from `TagRepository.watchTags()`.

Requirements motivating the decisions: RQ-SCR-004.

Design system: the visual values of the search field follow the design-system ADR ADR-NFR-003, whose palette, typography and shapes are now defined by DEC-DOS-004 (ADR-DOS-001). Design system since PLAN-MIG-005: ADR-DSN-001 (FTR-DSN-001, RQ-DSN-001), which takes its global values from DEC-DOS-004.

## Decision

### DEC-SCR-001: Dedicated search query notifier
- **Statement**: The home screen SHALL use a dedicated synchronous `@riverpod` `SearchNotifier` holding the query string, with `setQuery` and `clear`, for search query state (RQ-SCR-004).
- **Rationale**: Instant state updates without I/O; separate from `ItemListNotifier` (sorted list) and from `SelectionNotifier` (searching and selecting are orthogonal intents), following single responsibility.

### DEC-SCR-002: Always-visible search field
- **Statement**: The home screen SHALL expose an always-visible search text field above the item list, with a search prefix icon, a clear suffix icon shown only for a non-empty query and `onChanged` updating the query on each keystroke, hidden during selection mode with the query preserved, for discoverable text filtering (RQ-SCR-004).
- **Rationale**: The requirement asks to display a search bar, which an always-visible field satisfies directly; placing it in the body avoids complicating the conditional app bar; no debounce is needed because client-side filtering under 1000 items is effectively instant.

### DEC-SCR-003: Pure client-side match function
- **Statement**: The home screen SHALL use a pure function `itemMatchesQuery(item, lowerQuery, tagNamesByIdLower)` in `lib/presentation/home/item_search_filter.dart`, fed by a reactive `tagListProvider`, for case-insensitive substring matching over name, category, serial number, custom property keys and values, and tag names (RQ-SCR-004).
- **Rationale**: A pure function is unit-testable without `WidgetRef`; O(n x k) client-side filtering is sub-millisecond for under 1000 items; the tag stream provider makes results follow tag renames automatically; a dedicated file keeps `home_screen.dart` focused on composition.

## Consequences
- DEC-SCR-001: `HomeScreen` watches the search notifier in addition to the list and selection providers, and filters before rendering.
- DEC-SCR-002: the body becomes a column (search field, then list); the empty state distinguishes "no items at all" from "no item matches the query". The query persists across selection mode, so filtering resumes after cancel. In the current code the field is the `HomeSearchField` widget (owning its text controller; focusable with Ctrl+F per DEC-SCR-011) and is hidden while the inventory is empty (RQ-SCR-009).
- DEC-SCR-003: two new files, `item_search_filter.dart` and `tag_list_provider.dart`; the tag stream provider is reused by later tag features. The function is now called by the combined filter `applyInventoryFilters` (DEC-SCR-006), which also applies the category, room and tag filters of RQ-SCR-007.

| Decision | Risk | Mitigation |
|---|---|---|
| DEC-SCR-001 | Third provider watched by `HomeScreen` | Lightweight providers; Riverpod limits rebuild scope |
| DEC-SCR-002 | Vertical space on small screens | Single-line field (about 56 dp) |
| DEC-SCR-002 | Search context hidden during selection | Query persists; filtering resumes after selection |
| DEC-SCR-003 | Slow on very large lists | Sub-millisecond under 1000 items; SQL `LIKE` later if needed |
| DEC-SCR-003 | Extra provider and stream subscription | Reusable by tag features; negligible overhead |

## Alternatives Considered
- Dedicated `SearchNotifier` with a pure client-side filter function: accepted (DEC-SCR-001, DEC-SCR-003).
- Search query field added to `ItemListNotifier`: rejected, a second reason to change (single responsibility) and search coupled to the stream lifecycle.
- Server-side filtering with Drift `LIKE` queries: rejected, the list is already in memory, SQL complexity is premature under 1000 items, and tag-name search would need a JOIN.
- Search state merged into `SelectionNotifier`: rejected, search and selection are orthogonal; coupling causes confusing transitions.

## Diagram

Static view: search types (`lib/presentation/home/`).

```mermaid
classDiagram
    class SearchNotifier {
        +build() String
        +setQuery(query)
        +clear()
    }
    class HomeSearchField {
        +FocusNode focusNode
    }
    class itemMatchesQuery {
        <<function>>
        +call(item, lowerQuery, tagNamesByIdLower) bool
    }
    class tagListProvider {
        <<provider>>
        +Stream~List~Tag~~
    }
    class Item
    class Tag
    class TagRepository {
        <<interface>>
        +watchTags() Stream
    }
    HomeSearchField ..> SearchNotifier : setQuery, clear
    itemMatchesQuery ..> Item
    tagListProvider ..> TagRepository
    tagListProvider ..> Tag
```

Dynamic view: search lifecycle, reused from the decision record.

```mermaid
sequenceDiagram
    actor U as User
    participant SB as Search field
    participant SN as SearchNotifier
    participant HS as HomeScreen
    participant ILN as ItemListNotifier
    participant TLP as tagListProvider
    participant ISF as itemMatchesQuery
    U->>SB: Types "camera"
    SB->>SN: setQuery("camera")
    SN-->>HS: rebuild (query changed)
    HS->>ILN: read sorted items
    HS->>TLP: read tag names
    HS->>ISF: filter(items, "camera", tagMap)
    ISF-->>HS: matching items
    HS-->>U: Filtered list
    U->>SB: Taps clear icon
    SB->>SN: clear()
    SN-->>HS: rebuild (query empty)
    HS-->>U: Full sorted list
```

Legacy: ADR-008 (D-32..D-34)
