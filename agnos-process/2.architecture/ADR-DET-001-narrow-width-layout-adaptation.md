# ADR-DET-001: Narrow-width layout adaptation

## Status
Accepted

## Context
Motivating requirements: RQ-DET-004 (readable detail title on phones), RQ-DET-005 (properties visible on large
windows), RQ-SCR-010 (grid card height follows content). UI-affecting: the corrections apply the design system of
ADR-NFR-003 and DEC-DOS-004 (breakpoints, component metrics) and amend DEC-SCR-005, DEC-SCR-006 and DEC-SCR-009. Design system since PLAN-MIG-005: ADR-DSN-001 (FTR-DSN-001, RQ-DSN-001), which takes its global values from DEC-DOS-004.

The visual review of the v2.0 captures (`test_screens/captures/demo_*.png`, 20 demo items) showed three defects.
Each was a contained change; this ADR records the design choices because they fix layout rules that other screens
reuse.

| # | Observation | Cause in code |
|---|---|---|
| 1 | Detail title truncated on phones ("Bague solit...") | `ItemDetailScreen` put four `IconButton`s (4 x 48 px) in the app bar actions; with the back button only about 150 px remained for the title. |
| 2 | Detail photo took the whole right pane on a 1280x800 window and pushed all properties below the fold | `_PhotoHeader` used `AspectRatio(4/3)` on the full pane width (688 px wide, 516 px high). |
| 3 | Grid cards had a large empty band under the price | `SliverGridDelegateWithMaxCrossAxisExtent.mainAxisExtent` was a fixed `thumbnail + 96 px` for text, while most cards have two short lines. |

## Decision

### DEC-DET-001: Compact overflow menu for detail actions
- **Statement**: The detail screen SHALL apply a `compact` mode of `ItemDetailActions` below `AppBreakpoints.compactActions` (600 dp), keeping Edit as an icon and moving Duplicate, Export and Delete into a `PopupMenuButton` (`Icons.more_vert`, tooltip `commonMore`), with a two-line title, for readable titles on phones (RQ-DET-004).
- **Rationale**: Material guidance allows at most 2-3 visible actions on compact windows; no behaviour change, same callbacks. The wide pane keeps the full icon row.

### DEC-DET-002: Window-relative photo height cap
- **Statement**: The detail pane SHALL apply a `ConstrainedBox(maxHeight: min(0.4 x windowHeight, 360))` around the centred main photo, keeping `BoxFit.cover` in its `AspectRatio`, for keeping properties visible on large windows (RQ-DET-005).
- **Rationale**: The photo stays dominant on phones (412 px wide, 309 px high, under the cap) while on large windows the cards remain visible. Constants `maxPhotoHeightFraction = 0.4` and `maxPhotoHeight = 360`.

### DEC-DET-003: Intrinsic-height grid rows
- **Statement**: The item collection SHALL use a `ListView.builder` of rows, each an `IntrinsicHeight(Row(crossAxisAlignment: stretch))` of N `Expanded` cards with N = ceil((width - padding) / maxExtent) and empty cells for missing items, for content-sized grid rows (RQ-SCR-010).
- **Rationale**: A `SliverGrid` imposes one main-axis extent for every row, which reserved the warranty-badge line for all cards as soon as one item had a badge (first implementation, rejected after visual review). Each row is exactly as tall as its tallest card, at any text scale, with no dependency and no text-measuring code.

## Consequences
- Easier: names are readable on phones; large windows show properties immediately; the grid is denser.
- Harder: `ItemCollectionView` depends on text metrics (text-scaler aware, which is also more correct for
  accessibility font sizes).
- Tests: Gherkin widget tests per requirement at 412x915 and 1280x800 surfaces, plus a text-scale test for the grid.
- DEC-DET-003 is kept by the photo-first grid card of DEC-DOS-003; the optional list header of DEC-DOS-002 is
  rendered as the first element of the same `ListView.builder`.

## Alternatives Considered
- Hide Duplicate, Export and Delete on phones: rejected, removes features.
- `flutter_staggered_grid_view`: rejected, new dependency, staggered look, selection overlay rework.
- Fixed `mainAxisExtent` derived from the set content: tried first, rejected, one badge anywhere reserves the badge
  line for every card.

## Diagram

```mermaid
classDiagram
    class AppBreakpoints {
        +double masterDetail$
        +double compactActions$
    }
    class ItemDetailScreen
    class ItemDetailActions {
        +bool compact
    }
    class ItemDetailPane
    class PhotoHeader {
        <<private _PhotoHeader>>
    }
    class PaneLayout {
        <<private _Layout>>
        +double maxPhotoHeightFraction$
        +double maxPhotoHeight$
    }
    class ItemCollectionView {
        +Widget? header
    }
    class ItemGridCard
    ItemDetailScreen --> AppBreakpoints : compactActions
    ItemDetailScreen *-- ItemDetailActions
    ItemDetailPane *-- PhotoHeader
    PhotoHeader --> PaneLayout : height cap
    ItemCollectionView *-- ItemGridCard : rows of N
```

```mermaid
sequenceDiagram
    participant L as LayoutBuilder
    participant V as ItemCollectionView
    participant R as Row builder
    participant C as ItemGridCard
    L->>V: constraints.maxWidth
    V->>V: columns = max(1, ceil((usable + spacing) / (maxExtent + spacing)))
    V->>V: rowCount = ceil(items / columns)
    loop each visible row
        V->>R: build row index
        R->>C: Expanded(card) x columns, empty cell when no item
        R-->>V: IntrinsicHeight(Row) sized by the tallest card
    end
```

```mermaid
flowchart LR
    W["Window width"] -->|"< 600 dp"| C["Edit icon + overflow menu"]
    W -->|">= 600 dp"| F["Four action icons"]
    H["Window height"] --> P["Photo max height = min(40% of height, 360 dp)"]
```

Legacy: ADR-024 (D-112..D-114)
