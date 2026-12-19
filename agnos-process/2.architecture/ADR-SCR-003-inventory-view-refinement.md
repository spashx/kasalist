# ADR-SCR-003: Inventory view refinement

## Status
Accepted

## Context
Session YOL retained three main screen proposals that work on the same "displayed items" view (search text and
filters applied, items pending deletion left out by `ItemListNotifier`, DEC-OBJ-013):

| Requirement | Need |
|---|---|
| RQ-SCR-013 | Restrict the list to the items not justified (RQ-DOS-001), showing the warranty indicator (RQ-OBJ-020), without declared value (RQ-OBJ-019) or incomplete (RQ-OBJ-021), combined with the attribute filters (RQ-SCR-007) and the search (RQ-SCR-004) |
| RQ-SCR-014 | Save the current search text and filters under a name in the encrypted settings (RQ-SET-003), list, apply and delete them |
| RQ-EXP-009 | Export all the displayed items without entering multi-selection mode |

Forces observed in the code:
- `InventoryFilters` (`lib/presentation/home/inventory_filter.dart`) holds the category, room and tag criteria;
  values are OR-ed inside a criterion and criteria are AND-ed (DEC-SCR-006). `displayedItemsProvider` applies it with
  the text query; the summary, the dashboard visibility and "Select by..." already work on that list (DEC-SCR-007).
- The dossier rules already exist as pure functions: `missingProofOf` / `isJustified` (`lib/domain/dossier/dossier.dart`),
  `warrantyStatusOf` (`lib/domain/value_objects/warranty_status.dart`, indicator for `expired` and `expiringSoon`),
  `isIncomplete` (`lib/domain/validation/item_completeness.dart`, DEC-OBJ-010).
- Settings are a key/value table in the encrypted database, mapped to the `AppSettings` entity by
  `SettingsRepositoryImpl`; `SettingsDao.replaceAll` deletes every key absent from the saved map (DEC-DAT-013), so a
  value stored outside `AppSettings` would be erased by the next settings change (sort, layout, language...).
- The export flow `startExportFlow(context, ref, itemIds)` (DEC-SCR-008) is reused by the selection app bar and the
  detail view.

Design system: every visual value of the new chip, sheet and dialog comes from ADR-DSN-001 tokens (RQ-DSN-001).

## Decision

### DEC-SCR-013: Dossier status criterion in inventory filters
- **Statement**: The `InventoryFilters` value object SHALL expose a fourth criterion `dossierStatuses` (set of the domain enum `DossierStatusFilter`: notJustified, warranty, withoutValue, incomplete), matched by the pure function `matchesDossierStatus` built on the existing dossier, warranty and completeness rules, OR-ed inside the criterion and AND-ed with the other criteria and the text query, and shown as a fourth multi-select chip of the filter bar, for dossier status filtering (RQ-SCR-013).
- **Rationale**: Reusing DEC-SCR-006 keeps one combination rule, one chip pattern and one "Clear filters" action; the summary, the dashboard visibility and "Select by..." follow automatically because they read the displayed items; the rules stay in the domain (single source of truth with the dashboard).

### DEC-SCR-014: Settings-held saved search list
- **Statement**: The `AppSettings` entity SHALL hold the list of `SavedSearch` value objects (name, query, categories, rooms, tag ids, dossier statuses), encoded by the data layer as one JSON array under the new settings key `saved_searches`, for saved search persistence (RQ-SCR-014, RQ-SET-003).
- **Rationale**: `replaceAll` deletes keys missing from `AppSettings` (DEC-DAT-013), so the list must be part of the entity to survive other settings changes; a JSON value needs no schema migration, is encrypted with the database and travels with the backups, which copy every settings row except the app lock and restore id rows (`backup_service_impl.dart`, RQ-BCK-001).

### DEC-SCR-015: Name-keyed saved search replacement
- **Statement**: The saved search controller SHALL replace, at the same position, a saved search whose trimmed name equals the new one ignoring case, and SHALL refuse a blank name, for duplicate name handling (RQ-SCR-014).
- **Rationale**: Saving again under an existing name is the natural way to update a recurring check; a refusal would need an extra error dialog for no benefit, and two entries with the same label would be indistinguishable in the list.

### DEC-SCR-016: Stored criteria applied unchanged
- **Statement**: The saved search controller SHALL apply the stored query and criteria unchanged, so that a deleted tag or an emptied room simply matches no item and leaves the no-results view with its "Clear filters" action, for stale reference handling (RQ-SCR-014).
- **Rationale**: Silently dropping a stale tag would widen the result and show items the user did not ask for; rooms are free text, so a room without item is not an error; decoding also skips malformed entries and unknown dossier statuses instead of failing the settings load.

### DEC-SCR-017: Saved searches sheet from the search row
- **Statement**: The search row SHALL expose a "Saved searches" icon button after the search field, opening a bottom sheet that saves the current view under a name (enabled when a search text or a filter is active), lists the saved searches, applies one on tap and deletes one with a trailing button, for saved search access on the main screen (RQ-SCR-014).
- **Rationale**: The search field and the filter chips are where the user composes the view, so recalling a view belongs next to them; an icon button takes no extra row (with the dossier chip, the four filter chips already wrap on two rows in a 600 px wide window, observed in `home_screen_test`), and a sheet reuses the existing filter sheet pattern on Android and Windows and scales to any number of entries.

### DEC-SCR-018: Overflow menu export of displayed items
- **Statement**: The home overflow menu SHALL expose an "Export displayed items" entry, disabled while no item is displayed, that calls `startExportFlow` with the ids of `displayedItemsProvider`, for displayed items export (RQ-EXP-009).
- **Rationale**: The displayed items already exclude the search misses, the filtered-out items and the items pending deletion (DEC-OBJ-013); reusing the export flow keeps the format sheet, progress and result sheet identical to the selection export (DEC-SCR-008) without adding a toolbar button on narrow Android screens.

## Consequences
- DEC-SCR-013: `applyInventoryFilters` takes an optional `now` (default: current time) for the warranty rule; the
  warranty filter uses the same `warrantyStatusOf` as the badge, so list badge and filter agree. Activating a dossier
  filter hides the dashboard like any filter (`dashboardVisibleProvider` reads `isActive`).
- DEC-SCR-014: `AppSettings` equality now compares the saved search list; malformed JSON decodes to an empty list,
  never a load failure. The key name SHALL never be renamed (stored databases and backups).
- DEC-SCR-015: the save dialog's Save button is disabled for a blank name; the list keeps insertion order.
- DEC-SCR-016: no reconciliation code when tags are deleted; a saved search may show an active chip count for a tag
  that no longer appears in the tag options until cleared.
- DEC-SCR-017: applying a saved search replaces the query and all criteria at once (search field synchronised by its
  existing listener, DEC-SCR-002).
- DEC-SCR-018: the export flow cancels the selection after success, which is a no-op outside selection mode.

| Decision | Risk | Mitigation |
|---|---|---|
| DEC-SCR-013 | Warranty filter depends on the clock | `now` injectable, tested with a fixed date |
| DEC-SCR-014 | Large JSON value | Personal use: a few dozen entries of short strings |
| DEC-SCR-015 | Unintended overwrite | Replacement is limited to the exact same name (case ignored) |
| DEC-SCR-018 | Export of many items from an unfiltered view | The format sheet shows the item count before generation |

## Alternatives Considered
- Dossier statuses as single-choice chips: rejected, inconsistent with the multi-select criteria of DEC-SCR-006.
- AND inside the dossier criterion: rejected, contradicts DEC-SCR-006 and "not justified" already includes "without value".
- Dedicated saved search table or repository with its own key: rejected, needs a schema migration or a change of
  `replaceAll` semantics that would otherwise erase the key on every settings change.
- Refusing duplicate names: rejected (DEC-SCR-015 rationale).
- Dropping stale tag ids on apply: rejected, widens the result silently (DEC-SCR-016).
- "Saved searches" as a fifth filter chip: rejected, adds a third chip row on narrow windows.
- Horizontally scrolling chip row: rejected, hides the "Clear filters" action off-screen and changes the existing layout.
- Export button in the app bar: rejected, the narrow Android app bar already holds sort, layout and overflow actions.
- Export through "select all" then export: that is the current tedious path the requirement removes.

## Diagram

Static view: view refinement types (`lib/domain/`, `lib/presentation/home/`, `lib/data/repositories/`).

```mermaid
classDiagram
    class DossierStatusFilter {
        <<enumeration>>
        notJustified
        warranty
        withoutValue
        incomplete
    }
    class InventoryFilters {
        +Set~String~ categories
        +Set~String~ rooms
        +Set~String~ tagIds
        +Set~DossierStatusFilter~ dossierStatuses
        +matches(item, now) bool
    }
    class SavedSearch {
        +String name
        +String query
        +Set~String~ categories
        +Set~String~ rooms
        +Set~String~ tagIds
        +Set~DossierStatusFilter~ dossierStatuses
    }
    class AppSettings {
        +List~SavedSearch~ savedSearches
    }
    class SavedSearchController {
        +save(name)
        +apply(search)
        +delete(name)
    }
    class SettingsRepository {
        <<interface>>
        +load() Future~AppSettings~
        +save(settings) Future
    }
    class SavedSearchCodec {
        +encode(list) String
        +decode(json) List~SavedSearch~
    }
    class HomeOverflowMenu
    class HomeSearchField
    HomeSearchField ..> SavedSearchController : saved searches sheet
    class ExportFlow {
        +startExportFlow(context, ref, itemIds)
    }
    InventoryFilters --> DossierStatusFilter
    SavedSearch --> DossierStatusFilter
    AppSettings --> SavedSearch
    SavedSearchController ..> SettingsRepository
    SavedSearchController ..> InventoryFilters : applies
    SettingsRepository <|.. SettingsRepositoryImpl
    SettingsRepositoryImpl ..> SavedSearchCodec
    HomeOverflowMenu ..> ExportFlow : displayed item ids
```

Dynamic view: saving, recalling a view and exporting the displayed items.

```mermaid
sequenceDiagram
    actor User
    participant Bar as HomeSearchField
    participant Ctl as SavedSearchController
    participant Repo as SettingsRepository
    participant Filters as InventoryFiltersNotifier
    participant Search as SearchNotifier
    participant Menu as HomeOverflowMenu
    participant Export as startExportFlow
    User->>Bar: Saved searches, Save current view "Office electronics"
    Bar->>Ctl: save(name)
    Ctl->>Repo: load()
    Ctl->>Repo: save(settings with list, same name replaced)
    User->>Bar: tap "Office electronics"
    Bar->>Ctl: apply(search)
    Ctl->>Search: setQuery(query)
    Ctl->>Filters: replace(filters incl. dossier statuses)
    User->>Menu: Export displayed items
    Menu->>Export: ids of displayedItemsProvider
```
