# ADR-INV-001: Guided room inventory flow

## Status
Accepted

## Context
Capturing a whole room item by item was slow: each item started from the main screen with the "+" button, an
empty form, the room typed again, Save, then back to the main screen. FTR-INV-001 asks for a guided flow:

| Requirement | Need |
|---|---|
| RQ-INV-001 | Start a room inventory from the main screen or a room of the "By room" section (RQ-SCR-011); the form opens with the room pre-filled |
| RQ-INV-002 | While the inventory is in progress, "Save and next" persists the item and opens a new form with the same room |
| RQ-INV-003 | Ending the inventory shows the number of items saved, how many are incomplete (RQ-OBJ-021) and their total declared value, then returns to the main screen |

Existing elements the flow builds on (read in session YOL):
- `ItemFormScreen` (create / edit) and the auto-disposed family `ItemFormController(itemId)` hold the draft, the
  unsaved-changes snapshot (`_initial`, RQ-OBJ-013) and a `MediaEditSession` that deletes unused files on save and
  on dispose (DEC-MED-010). Saving only requires a name (RQ-OBJ-021); `save()` returns `ItemSaveSuccess(savedItem)`.
- The form's Save button and Ctrl+S share `_onSave` (DEC-DET-008); the back gesture is guarded by a `PopScope` and
  the "Discard changes?" dialog (RQ-OBJ-013).
- `Item.value` is the value used for totals: replacement value, else purchase price, else zero (RQ-SCR-006 /
  DEC-NFR-018); `DossierSummary` and `roomSummaries` sum it. `isIncomplete(Item)` is the completeness rule
  (DEC-OBJ-010).
- Routes are constants of `AppRoutes` (DEC-NFR-008); the create route builds a parameterless `ItemFormScreen`.
- The room cards of the "By room" section filter the list on tap (RQ-SCR-011); the home overflow menu holds the
  secondary actions; `showAssignValueDialog` asks a free text with suggestions (DEC-SEL-006).

The choices concern where the inventory state lives, how the form enters the inventory mode, how the next draft
starts, what the summary counts and where the flow starts. Visual values follow the design system ADR-DSN-001
(RQ-DSN-001); texts are localised (RQ-NFR-002), the layout stays usable on narrow Android phones and Windows
windows (RQ-NFR-006).

Requirements motivating the decisions: RQ-INV-001, RQ-INV-002, RQ-INV-003.

## Decision

### DEC-INV-001: Screen-held immutable inventory session
- **Statement**: The item form SHALL hold, for the duration of a room inventory, an immutable `RoomInventorySession` domain value (room, items saved during the inventory, `record(item)`, `summary`) in its widget state, for room inventory progress (RQ-INV-002, RQ-INV-003).
- **Rationale**: The inventory lasts exactly as long as the form screen stays open (DEC-INV-003 keeps one screen for the whole inventory), so a global provider would only add a lifetime to manage and a session that could leak into a later creation; a pure Dart value with the saved `Item` snapshots computes the summary without a database read and is unit-testable.

### DEC-INV-002: Query-parameter inventory route
- **Statement**: The router SHALL expose an `AppRoutes.roomInventory` route carrying the room as a `room` query parameter, built by `AppRoutes.roomInventoryOf(room)`, that opens `ItemFormScreen(inventoryRoom: room)`, for entering the inventory mode (RQ-INV-001).
- **Rationale**: A query parameter accepts any room text (spaces, slashes) through URI encoding, keeps every path string in `AppRoutes` (DEC-NFR-008) and leaves the normal create route and its parameterless form untouched; a missing or blank room falls back to the normal creation form.

### DEC-INV-003: In-place draft reset for chaining
- **Statement**: The `ItemFormController` SHALL take an `initialRoom` family parameter pre-filling the room of a new draft and SHALL expose `startNextDraft()`, which replaces the saved draft by a fresh one with the same room, a new unsaved-changes snapshot and a new media session, for "Save and next" chaining (RQ-INV-001, RQ-INV-002).
- **Rationale**: Replacing the route with the same create form reuses the same auto-disposed provider key while the old page is still mounted during the transition, so the new form could inherit the saved draft and overwrite the same item id; resetting in place gives a new item id deterministically, and keying the form body on the draft id rebuilds every field, the photo prompt and the scroll position. The pre-filled room is part of the snapshot, so it does not count as unsaved input (RQ-OBJ-013).

### DEC-INV-004: Summary dialog on inventory end
- **Statement**: The item form in inventory mode SHALL show a summary dialog with the count of saved items, the count of incomplete ones (`isIncomplete`, DEC-OBJ-010) and the sum of their `Item.value` (DEC-NFR-018) formatted in the settings currency (RQ-LNG-002), then pop back to the main screen, whenever the inventory ends through "Finish", Save or the back gesture, for inventory closure feedback (RQ-INV-003).
- **Rationale**: Reusing `Item.value` keeps the inventory total coherent with the dossier total and the room cards (RQ-SCR-006); ending through Save (the last item) or back is as natural as "Finish"; leaving with unsaved input first asks the existing "Discard changes?" confirmation, so RQ-OBJ-013 still holds.

### DEC-INV-005: Dual main-screen entry points
- **Statement**: The main screen SHALL expose an "Inventory a room" overflow-menu entry asking the room with the existing suggestion dialog (`showAssignValueDialog`, rooms already used as suggestions) and an "Inventory this room" icon button on each "By room" card, both navigating to `AppRoutes.roomInventoryOf(room)`, for starting a room inventory (RQ-INV-001).
- **Rationale**: The overflow menu covers a new or empty room; the card button starts a known room in one tap while the card tap keeps its filter behaviour (RQ-SCR-011); reusing the suggestion dialog keeps one interaction pattern for room input (RQ-OBJ-018, DEC-SEL-006).

## Consequences
- DEC-INV-001: the session ends with the screen; no state survives an app restart (an interrupted inventory keeps its saved items, only its summary is lost).
- DEC-INV-002: one more route and one optional screen parameter; the normal create route, its tests and Ctrl+N are unchanged.
- DEC-INV-003: the controller's `build` registers the dispose clean-up on the current media session rather than the first one; the form's custom-properties key is recreated per draft so no pending row survives.
- DEC-INV-003 (TASK-NFR-015): `startNextDraft` closes the previous media session; an import still running for the saved item has its file deleted and throws `MediaImportDiscardedException`, which `guardImport` keeps silent; a batch of external files stops at once, so no file is orphaned or attached to the next draft (RQ-MED-006).
- DEC-INV-004: in inventory mode the back gesture always goes through the summary; Ctrl+S keeps running the Save button handler (DEC-DET-008), which in inventory mode saves the last item and ends the inventory.
- DEC-INV-005: `showAssignValueDialog` gains an optional confirm label (default "Apply" unchanged).

| Decision | Risk | Mitigation |
|---|---|---|
| DEC-INV-001 | Summary lost if the app is killed mid-inventory | Items are persisted at each save; only the feedback is lost |
| DEC-INV-003 | Stale field state after the reset | Form body keyed on the draft id; widget test checks the empty name field |
| DEC-INV-004 | User leaves by mistake | Unsaved input asks the discard confirmation first |
| DEC-INV-005 | Card button competes with the card tap | Separate icon button with a tooltip; card tap unchanged |

## Alternatives Considered
- Keep-alive Riverpod provider holding the session (suggested at planning): rejected, the session would outlive the form unless cleaned on every exit path, for no reader other than the form itself.
- `pushReplacement` of a new create route for "Save and next": rejected, see DEC-INV-003 rationale (provider key shared during the transition).
- Path parameter `/inventory/:room`: rejected, room texts with a slash would need custom encoding.
- Total from the purchase price only: rejected, incoherent with the dossier total rule (RQ-SCR-006 / DEC-NFR-018).
- Long-press on a room card to start an inventory: rejected, not discoverable and conflicts with Windows secondary-tap habits.

## Diagram

```mermaid
classDiagram
    class RoomInventorySession {
      +String room
      +List~Item~ items
      +record(Item item) RoomInventorySession
      +summary RoomInventorySummary
    }
    class RoomInventorySummary {
      +int itemCount
      +int incompleteCount
      +Money totalValue
      +of(Iterable~Item~ items)$
    }
    class ItemFormScreen {
      +String? itemId
      +String? inventoryRoom
      -RoomInventorySession? _inventory
    }
    class ItemFormController {
      +build(itemId, initialRoom)
      +save() ItemSaveResult
      +startNextDraft()
    }
    class AppRoutes {
      +roomInventory
      +roomInventoryOf(String room)$
    }
    ItemFormScreen --> ItemFormController : itemFormControllerProvider(initialRoom)
    ItemFormScreen *-- RoomInventorySession : DEC-INV-001
    RoomInventorySession --> RoomInventorySummary : summary
    RoomInventorySummary ..> Item : isIncomplete, value
    HomeOverflowMenu ..> AppRoutes : DEC-INV-005
    RoomCard ..> AppRoutes : DEC-INV-005
```

```mermaid
sequenceDiagram
    actor User
    participant Home as Main screen
    participant Form as ItemFormScreen (inventory)
    participant Ctl as ItemFormController
    participant Repo as ItemRepository
    User->>Home: "Inventory this room" on Kitchen
    Home->>Form: push /inventory?room=Kitchen
    Form->>Ctl: build(itemId: null, initialRoom: Kitchen)
    User->>Form: name "Kettle", Save and next
    Form->>Ctl: save()
    Ctl->>Repo: saveItem(Kettle, room Kitchen)
    Ctl-->>Form: ItemSaveSuccess(Kettle)
    Form->>Form: session = session.record(Kettle)
    Form->>Ctl: startNextDraft()
    Ctl-->>Form: fresh draft, room Kitchen
    User->>Form: Finish
    alt unsaved input
        Form->>User: Discard changes?
    end
    Form->>User: Summary (count, incomplete, total)
    User->>Form: OK
    Form->>Home: pop
```

```mermaid
stateDiagram-v2
    [*] --> Capturing: start inventory (room)
    Capturing --> Capturing: Save and next
    Capturing --> Summary: Save (last item)
    Capturing --> Guard: Finish or back with unsaved input
    Capturing --> Summary: Finish or back, no unsaved input
    Guard --> Capturing: Keep editing
    Guard --> Summary: Discard
    Summary --> [*]: OK, main screen
```
