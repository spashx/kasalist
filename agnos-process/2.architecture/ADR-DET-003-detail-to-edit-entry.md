# ADR-DET-003: Detail-to-edit entry

## Status
Accepted

## Context
UX proposal 1 retained in session UXE: entering the edit screen requires finding the pen of the detail app
bar. The user shall enter it by double-tapping the displayed information, and land on the section concerned.

| Requirement | Need |
|---|---|
| RQ-DET-008 | A double tap on a section of the detail view (photos, identification, purchase and value, location, documents, custom properties, notes) opens the edit screen with that section visible |
| RQ-DET-002 / RQ-DET-003 | A single tap on a photo still opens it full screen, on a document still opens it |
| RQ-OBJ-024 | The Complete action of the missing-information panel opens the edit screen at a given section |

State before this ADR:
- `ItemDetailPane` (`lib/presentation/item_detail/item_detail_pane.dart`) builds one card per section
  (`_PhotoHeader`, `_FieldsCard`, `_SectionCard`); photos use `InkWell.onTap`, documents `ListTile.onTap`.
- The edit route is `/item/:id/edit` (`AppRoutes.itemEditOf`), built by `ItemFormScreen(itemId:)`, whose body
  is one `SingleChildScrollView` holding the sections in the same order as the detail view.
- The stakeholder chose (session UXE) that the double tap also applies to photos and documents, accepting that
  their single tap waits for the double-tap timeout.

Requirements motivating the decisions: RQ-DET-008, RQ-DET-002, RQ-DET-003, RQ-OBJ-009, RQ-OBJ-024.

Design system: no new visual value; the pane and the form keep their ADR-DSN-001 (RQ-DSN-001) tokens.

## Decision

### DEC-DET-009: Section-level double-tap detector
- **Statement**: The `ItemDetailPane` SHALL wrap each section card in a `GestureDetector` whose `onDoubleTap` opens the edit screen for that section, for the double-tap edit opening (RQ-DET-008).
- **Rationale**: One detector per section gives the target section without hit-testing fields; the gesture arena holds the inner photo and document taps until the double tap is rejected (`kDoubleTapTimeout`, 300 ms), so single taps keep working (RQ-DET-002, RQ-DET-003) with that delay, as the stakeholder accepted.

### DEC-DET-010: Section query parameter on edit route
- **Statement**: The edit route SHALL accept an optional `section` query parameter naming an `ItemFormSection`, which `ItemFormScreen` SHALL scroll into view once after the first build, for section-targeted edit entry (RQ-DET-008, RQ-OBJ-024).
- **Rationale**: A query parameter keeps `/item/:id/edit` unchanged for existing callers (pen, shortcut, dossier next action), survives route restoration like the path, and an unknown value simply falls back to the top; `Scrollable.ensureVisible` on a `GlobalKey` per section needs no change in the section widgets.

## Consequences
- DEC-DET-009: a single tap on a photo or a document in the detail view opens it about 300 ms later than before.
- DEC-DET-009: the double tap is also active in the master-detail pane of the wide layout.
- DEC-DET-010: `AppRoutes.itemEditOf` gains an optional `section` argument; `ItemFormScreen` gains `initialSection`.
- DEC-DET-010: the shared enum `ItemFormSection` lives in the presentation layer next to the form; the mapping from `IncompleteField` to section is owned by the missing-information sheet (DEC-OBJ-016).

| Decision | Risk | Mitigation |
|---|---|---|
| DEC-DET-009 | Double tap on a photo zooms in other apps' habits | The full-screen viewer (single tap) keeps its own zoom |
| DEC-DET-010 | Section not built yet when scrolling | Scroll after the first frame where the form state is loaded; no-op if the key has no context |

## Alternatives Considered
- Long press to edit: rejected, the stakeholder asked for a double tap; long press is used for selection in the list.
- Double tap on single fields with field focus: rejected, the stakeholder chose the section as target; focusing a field opens the keyboard unexpectedly.
- Exclude photos and documents from the double tap: rejected by the stakeholder (session UXE).
- Path segment `/item/:id/edit/:section`: rejected, needs a second route and breaks the `itemCreate` ordering rule.

## Diagram

Static view: entry points and route.

```mermaid
classDiagram
    class ItemDetailPane
    class SectionDoubleTap {
        +ItemFormSection section
        +onDoubleTap()
    }
    class ItemFormSection {
        <<enumeration>>
        photos
        identification
        purchase
        location
        documents
        custom
        notes
    }
    class AppRoutes {
        +itemEditOf(id, section) String
    }
    class ItemFormScreen {
        +String itemId
        +ItemFormSection initialSection
    }
    ItemDetailPane *-- SectionDoubleTap
    SectionDoubleTap --> ItemFormSection
    SectionDoubleTap ..> AppRoutes
    AppRoutes ..> ItemFormScreen : section query parameter
    ItemFormScreen --> ItemFormSection
```

Dynamic view: double tap on the purchase section.

```mermaid
sequenceDiagram
    actor User
    participant P as ItemDetailPane
    participant R as GoRouter
    participant F as ItemFormScreen
    User->>P: double tap "Purchase and value"
    P->>R: push /item/42/edit?section=purchase
    R->>F: ItemFormScreen(itemId 42, initialSection purchase)
    F->>F: first frame with loaded state
    F->>F: Scrollable.ensureVisible(purchase key)
    F-->>User: edit screen, purchase section visible
```
