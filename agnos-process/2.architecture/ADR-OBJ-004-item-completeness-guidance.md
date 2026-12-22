# ADR-OBJ-004: Item completeness guidance

## Status
Accepted

## Context
UX proposal 2 retained in session UXE: the "Incomplet" indicator does not say why an item is incomplete nor
what to do about it.

| Requirement | Need |
|---|---|
| RQ-OBJ-023 | An item is complete when it has a category, a main photo, a proof document and a declared value (RQ-DOS-001); the indicator shows the number of criteria met out of four |
| RQ-OBJ-024 | A tap on the indicator (list, grid, detail) lists each criterion as met or missing with the count, and a Complete action opens the edit screen at the section of the first missing criterion |
| RQ-OBJ-021 (amended) | The indicator is shown until every completeness criterion is met |

State before this ADR:
- `incompleteFieldsOf` / `isIncomplete` (`lib/domain/validation/item_completeness.dart`, DEC-OBJ-010) checked
  only the category and the main photo.
- `missingProofOf` (`lib/domain/dossier/dossier.dart`, DEC-DOS-001) already computes the missing proof
  document and declared value of RQ-DOS-001.
- `IncompleteBadge` (DEC-OBJ-011) named the missing fields only in a `Tooltip`, which needs a long press on
  touch screens; the badge itself had no tap action.
- `isIncomplete` also feeds the incomplete filter (RQ-SCR-013, `dossier_status_filter.dart`) and the room
  inventory summary (RQ-INV-003, `room_inventory.dart`); the stakeholder chose (session UXE) that both follow
  the four-criterion rule.

Requirements motivating the decisions: RQ-OBJ-021, RQ-OBJ-023, RQ-OBJ-024, RQ-DOS-001, RQ-SCR-013, RQ-INV-003.
The section targeting of the Complete action is decided in ADR-DET-003 (DEC-DET-010).

Design system: the panel and the badge take their visual values from ADR-DSN-001 (RQ-DSN-001) tokens and the
theme colour scheme.

## Decision

### DEC-OBJ-015: Four-criterion completeness predicate
- **Statement**: The `incompleteFieldsOf` function SHALL apply the four criteria `category`, `mainPhoto`, `proofDocument` and `declaredValue`, the last two derived from `missingProofOf`, for the single completeness rule of the application (RQ-OBJ-023).
- **Rationale**: Reusing `missingProofOf` keeps one definition of a proof document and a declared value (RQ-DOS-001); extending the existing function changes the badge, the filter (RQ-SCR-013) and the room summary (RQ-INV-003) at once, as the stakeholder asked, without a schema change.

### DEC-OBJ-016: Missing-information bottom sheet
- **Statement**: The `IncompleteBadge` SHALL show its met count out of four and SHALL open, on tap, a modal bottom sheet listing the four criteria with a met or missing icon, a progress bar and a Complete button, for the missing-information explanation (RQ-OBJ-024, ADR-DSN-001).
- **Rationale**: A tap is discoverable on every platform, unlike the tooltip; a bottom sheet is the Material pattern for a short contextual panel with one action and works the same from the list, the grid and the detail view; listing the met criteria too tells the user what "complete" means.

## Consequences
- DEC-OBJ-015: many existing items become incomplete (all items without a proof document or a value); the incomplete filter now includes every unjustified item, and the room inventory summary counts more incomplete items. Tests built on the two-criterion rule are updated to the new expected behaviour.
- DEC-OBJ-015: `lib/domain/validation` imports `lib/domain/dossier` (both pure Dart domain code).
- DEC-OBJ-016: the badge tap is handled before the list tile or grid card tap that opens the detail view; the tooltip is kept for mouse hover; the strings `incompleteMissingCategory`, `incompleteMissingMainPhoto` and `incompleteMissingBoth` are replaced by criterion labels (en, fr).

| Decision | Risk | Mitigation |
|---|---|---|
| DEC-OBJ-015 | Badge shown on most items of an old inventory | The count x/4 and the panel make the indicator actionable; the dossier ring already reports the same gap |
| DEC-OBJ-016 | Tap on the small grid icon opens the sheet instead of the detail | Icon keeps its current size and position; the rest of the card still opens the detail |

## Alternatives Considered
- Keep the two-criterion rule for the badge and add the proof criteria only to the panel: rejected, the stakeholder chose one rule everywhere and the count would contradict the indicator.
- Show a percentage instead of x/4: rejected, with four criteria "2/4" is exact and shorter than "50 %".
- Inline expansion of the chip in the detail view: rejected, not available in the list and the grid.
- Dialog instead of bottom sheet: rejected, a dialog interrupts more and is less reachable with one thumb on a phone.

## Diagram

Static view: completeness types.

```mermaid
classDiagram
    class Item
    class IncompleteField {
        <<enumeration>>
        category
        mainPhoto
        proofDocument
        declaredValue
    }
    class ItemCompleteness {
        <<functions>>
        +incompleteFieldsOf(Item) Set~IncompleteField~
        +isIncomplete(Item) bool
        +metCriteriaOf(Item) int
    }
    class Dossier {
        <<functions>>
        +missingProofOf(Item) Set~MissingProof~
    }
    class IncompleteBadge {
        +Item item
        +bool compact
    }
    class MissingInfoSheet {
        +show(context, Item)
    }
    ItemCompleteness ..> Item
    ItemCompleteness ..> Dossier : proof criteria
    ItemCompleteness --> IncompleteField
    IncompleteBadge ..> ItemCompleteness
    IncompleteBadge ..> MissingInfoSheet : on tap
    MissingInfoSheet ..> ItemCompleteness
```

Dynamic view: from the indicator to the edit screen.

```mermaid
sequenceDiagram
    actor User
    participant B as IncompleteBadge
    participant S as MissingInfoSheet
    participant C as ItemCompleteness
    participant R as Router
    User->>B: tap "Incomplet 2/4"
    B->>S: show(item)
    S->>C: incompleteFieldsOf(item)
    C-->>S: {mainPhoto, proofDocument}
    S-->>User: criteria met / missing, 2/4
    User->>S: Complete
    S->>R: itemEditOf(id, section of first missing) (DEC-DET-010)
    R-->>User: edit screen, photos section visible
```
