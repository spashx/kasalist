<!-- Generated with Claude Code -->

# ADR-024: UI Review Fixes -- Detail App Bar, Wide-Window Photo and Grid Card Height (RQ-DET-004, RQ-DET-005, RQ-SCR-010)

## Status

Accepted

---

## Context

The visual review of the v2.0 captures (`test_screens/captures/demo_*.png`, 20 demo items) showed
three defects. Each is a contained change (Tier M); this short ADR records the design choices
because they fix layout rules that other screens reuse.

| # | Observation | Cause in code |
|---|---|---|
| 1 | Detail title truncated on phones ("Bague solit...") | `ItemDetailScreen` puts four `IconButton`s (4 x 48 px) in the app bar actions; with the back button only ~150 px remain for the title. |
| 2 | Detail photo takes the whole right pane on a 1280x800 window and pushes all properties below the fold | `_PhotoHeader` uses `AspectRatio(4/3)` on the full pane width (688 px wide -> 516 px high). |
| 3 | Grid cards have a large empty band under the price | `SliverGridDelegateWithMaxCrossAxisExtent.mainAxisExtent` is a fixed `thumbnail + 96 px` for text, while most cards have two short lines. |

---

## Decision

| ID | Decision | Rationale |
|---|---|---|
| D-112 | **Detail app bar actions collapse by width.** `ItemDetailActions` gets a `compact` mode used by `ItemDetailScreen` when `MediaQuery` width < `AppBreakpoints.compactActions` (600 dp): Edit stays an icon; Duplicate, Export and Delete go in a `PopupMenuButton` (`Icons.more_vert`, tooltip `commonMore`). The title is allowed two lines (`maxLines: 2`, smaller `titleTextStyle` height). The wide pane (`showActions: true`) keeps the full icon row. | Material guidance: at most 2-3 visible actions on compact windows; no behaviour change, same callbacks. |
| D-113 | **Photo height cap.** The main photo of `_PhotoHeader` is wrapped in `ConstrainedBox(maxHeight: min(0.4 * windowHeight, 360))` and centred; the image keeps `BoxFit.cover` inside its `AspectRatio`, so the box is `min(paneWidth / (4/3), maxHeight)` high. Constants: `maxPhotoHeightFraction = 0.4`, `maxPhotoHeight = 360`. | The photo stays dominant on phones (412 px wide -> 309 px high, under the cap) while on large windows the cards remain visible (RQ-DET-005). |
| D-114 | **Per-row content-sized grid.** A `SliverGrid` imposes one main-axis extent for every row, which reserves the warranty-badge line for all cards as soon as one item has a badge (first implementation, rejected after visual review). The grid is therefore a `ListView.builder` whose items are rows: `IntrinsicHeight(Row(crossAxisAlignment: stretch, children: [Expanded(card) x N]))`, N = `ceil((width - padding) / maxExtent)`, missing cells replaced by empty `Expanded`s. Each row is exactly as tall as its tallest card; rows without badge are compact. | Row height follows the real content (any text scale, any badge combination) with no dependency and no text measuring code. |

### Alternatives considered

| Option | Outcome |
|---|---|
| Hide Duplicate/Export/Delete on phones | Rejected: removes features. |
| `flutter_staggered_grid_view` | Rejected: new dependency, staggered look, selection overlay rework. |
| Fixed `mainAxisExtent` from the set content | Tried first, rejected: one badge anywhere reserves the badge line for every card. |

---

## Consequences

- **Easier:** names are readable on phones; large windows show properties immediately; the grid is denser (more items per screen).
- **Harder:** `ItemCollectionView` now depends on text metrics (textScaler aware, which is also more correct for accessibility font sizes).
- **Tests:** Gherkin widget tests per requirement at 412x915 and 1280x800 surfaces, plus a text-scale test for the grid.

---

## Diagram

```mermaid
flowchart LR
    W["Window width"] -->|"< 600 dp"| C["Detail app bar: Edit + overflow menu (Duplicate, Export, Delete)"]
    W -->|">= 600 dp"| F["Detail app bar: 4 icons"]
    H["Window height"] --> P["Photo max height = min(40% of height, 360 dp)"]
    I["Grid row of N cards"] --> R["IntrinsicHeight: row height = tallest card"]
    R --> G1["Row with a badge: thumb + 3 text lines"]
    R --> G2["Row without badge: thumb + 2 text lines"]
```
