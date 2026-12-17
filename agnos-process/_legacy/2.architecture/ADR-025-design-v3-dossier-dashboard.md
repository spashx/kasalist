<!-- Generated with Claude Code -->

# ADR-025: Design v3 -- Insurance Dossier Dashboard, Photo Grid and "Sérénité" Identity (RQ-DOS-001..004, RQ-SCR-011, RQ-SCR-012, RQ-NFR-006)

## Status

Accepted (stakeholder choice 2026-12-13: direction C "Sérénité" + direction B "Galerie")

---

## Context

The design exploration produced three directions. The stakeholder chose the recommendation:
C's dashboard (the inventory becomes a dossier that progresses) with B's photo grid, and asked
that the proof figures shown in the mock-up ("18 / 20 justified", "90 %") be computed for real.
v2 has no notion of a "justified" item, no room summary and a default Material 3 look with Roboto.

---

## Decision

### D-115 -- Dossier rules are pure domain functions

`lib/domain/dossier/dossier.dart`:

| Function | Rule |
|---|---|
| `isJustified(Item)` | >= 1 document of type `invoice` or `certificate` AND `purchasePrice != null || replacementValue != null` (RQ-DOS-001). |
| `missingProofOf(Item)` | `{proof, value}` subset of what is missing (empty = justified). |
| `DossierSummary.of(items)` | total value (D-68), `justifiedCount`, `itemCount`, `ratio` (0 when no item), `nextAction` = unjustified item of highest value, ties by name (RQ-DOS-003). |
| `nextWarrantyAlert(items, now)` | item whose warranty end is closest to today among those ending in `[-30 d, +30 d]` (RQ-DOS-004). |
| `roomSummaries(items)` | per non-blank room (case-insensitive grouping, first spelling kept): count, total value, up to 3 items with a main photo for thumbnails, sorted by total value desc (RQ-SCR-011). |

No persistence change: everything derives from existing fields (schema v2 unchanged).

### D-116 -- Dashboard as the list header

`ItemCollectionView` gains an optional `header` widget rendered as the first element of the
scrollable (list and grid). `HomeScreen` passes `DossierHeader` (greeting, ring, figures, next
action, warranty alert, "By room" cards) only while no search, filter or selection is active
(RQ-DOS-002, RQ-SCR-011). The search field, filter chips and sort/layout controls stay as in v2.
Tapping a room card sets `InventoryFilters.rooms = {room}`; the next action pushes
`AppRoutes.itemEditOf(id)`; the alert pushes `itemDetailOf(id)` (or selects it in the wide layout).

### D-117 -- Photo-first grid card (direction B)

`ItemGridCard`: square photo (`AspectRatio(1)`), value chip bottom-left on the photo, warranty
chip top-right on the photo, name under the photo (max 2 lines), selection = check overlay on the
photo + tinted border. Rows keep D-114 (per-row `IntrinsicHeight`).

### D-118 -- "Sérénité" theme

`lib/core/theme/app_theme.dart` replaces the theme functions of `main.dart`:

| Token | Light | Dark |
|---|---|---|
| Background / surface | `#F3EFE8` / `#FFFFFF` | `#151A17` / `#1E2520` |
| Primary (sage) | `#3E6B57` | `#8FC2A8` |
| Text | `#26302B` (11.9:1 on sand) | `#E7ECE9` |
| Secondary text | `#5F6B64` (4.86:1 on sand, 5.56:1 on white) | `#AEB8B2` |
| Warm alert container | `#FBEBDD` with text `#6B3A16` (8.04:1) | `#3A2A1E` / `#F6D3B6` |

`ColorScheme.fromSeed(seedColor: sage)` then the overrides above; Manrope 400-800 bundled under
`assets/fonts/` (SIL OFL 1.1, licence file shipped) as `fontFamily: 'Manrope'`; cards radius 20,
elevation 0 + 1 px outline in dark / soft shadow in light; buttons and inputs radius 16; chips
stadium. Seed values are named constants (`AppPalette`).

### Alternatives considered

| Option | Outcome |
|---|---|
| Bottom navigation bar of direction C | Deferred: the app has one main destination; Tags, Settings and Backup stay in the overflow menu (no route restructuring in v3). |
| `google_fonts` package | Rejected: downloads fonts at runtime (network, privacy); bundling is deterministic and offline. |
| Store a "justified" flag | Rejected: derived data would go stale; computed on each emission (O(n), n = items). |

---

## Consequences

- **Easier:** the home screen tells the user what to do next to make the dossier complete; the
  figures shown are always consistent with the data and the PDF.
- **Harder:** the home list's first element is a header; scroll-to-item code must offset by one.
- **Tests:** dossier rules unit-tested (boundaries of the 30-day window, ties, empty inventory);
  header visibility (search/filter/selection), room tap applies the filter, next action and alert
  navigation; grid card overlays; contrast ratios of the palette asserted in a unit test.

---

## Diagram

```mermaid
flowchart TB
    I["Items stream"] --> S["DossierSummary.of (D-115)"]
    I --> W["nextWarrantyAlert"]
    I --> R["roomSummaries"]
    S --> H["DossierHeader: greeting, ring N/M, next action"]
    W --> A["Warranty alert card"]
    R --> C["By-room cards -> room filter"]
    H & A & C --> L["ItemCollectionView header (only without search / filter / selection)"]
    L --> G["Photo grid (D-117) or list"]
```
