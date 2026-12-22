# ADR-DOS-001: Dossier completeness presentation

## Status
Accepted

## Context
Motivating requirements: RQ-DOS-001 (justified item rule), RQ-DOS-002 (dashboard visibility), RQ-DOS-003 (next
action), RQ-DOS-004 (warranty alert), RQ-SCR-011 (room summaries), RQ-SCR-012 (photo-first grid card), RQ-NFR-006
(visual identity). UI-affecting: this ADR extends the design system ADR-NFR-003 (visual theme) with the v3 identity
DEC-DOS-004, which every later UI artifact references; it amends DEC-SCR-006 and keeps DEC-DET-003. Design system since PLAN-MIG-005: ADR-DSN-001 (FTR-DSN-001, RQ-DSN-001), which takes its global values from DEC-DOS-004.

The design exploration produced three directions. The stakeholder chose (2026-12-13) the recommendation: the
dashboard of direction C "Sérénité" (the inventory becomes a dossier that progresses) with the photo grid of
direction B "Galerie", and asked that the proof figures shown in the mock-up ("18 / 20 justified", "90 %") be
computed for real. v2 had no notion of a "justified" item, no room summary and a default Material 3 look with
Roboto.

## Decision

### DEC-DOS-001: Pure domain dossier functions
- **Statement**: The domain layer SHALL expose pure dossier functions in `lib/domain/dossier/dossier.dart` (`isJustified`, `missingProofOf`, `DossierSummary.of`, `nextWarrantyAlert`, `roomSummaries`) for deriving dossier figures from existing item fields (RQ-DOS-001, RQ-DOS-003, RQ-DOS-004, RQ-SCR-011).
- **Rationale**: An item is justified with at least one `invoice` or `certificate` document and a purchase price or replacement value; the summary gives total value (DEC-NFR-018), justified count, item count, ratio (0 when empty) and the next action (unjustified item of highest value, ties by name); the warranty alert is the item whose warranty end is closest to today within [-30 d, +30 d]; rooms are grouped case-insensitively (first spelling kept) with count, total value and up to 3 photo thumbnails, sorted by total value descending. No persistence change: schema v2 is unchanged.

### DEC-DOS-002: Collection-header dossier dashboard
- **Statement**: The home screen SHALL expose a `DossierHeader` (greeting, progress ring, figures, next action, warranty alert, "By room" cards) as the optional `header` of `ItemCollectionView`, shown only while no search, filter or selection is active, for dossier progress display (RQ-DOS-002, RQ-SCR-011).
- **Rationale**: Search field, filter chips and sort and layout controls stay as in v2 (DEC-SCR-006). Tapping a room card sets the room filter; the next action pushes `AppRoutes.itemEditOf(id)`; the alert pushes `AppRoutes.itemDetailOf(id)` or selects the item in the wide layout (DEC-SCR-005).

### DEC-DOS-003: Photo-first grid card
- **Statement**: The item grid SHALL use an `ItemGridCard` with a square photo (`AspectRatio(1)`), a value chip bottom-left and a warranty chip top-right on the photo, the name under the photo (max 2 lines) and a check overlay with tinted border for selection, for photo-first browsing (RQ-SCR-012).
- **Rationale**: Direction B "Galerie" chosen by the stakeholder; rows keep the per-row `IntrinsicHeight` of DEC-DET-003.

### DEC-DOS-004: Sérénité theme tokens
- **Statement**: The application theme SHALL apply the "Sérénité" tokens of `lib/core/theme/app_theme.dart` (`AppPalette` sage seed with sand, ink and warm-alert overrides in light and dark, bundled Manrope 400-800, card radius 20, control radius 16, stadium chips) for the v3 visual identity (RQ-NFR-006).
- **Rationale**: Contrast is checked: text `#26302B` 11.9:1 on sand `#F3EFE8`; secondary text `#5F6B64` 4.86:1 on sand and 5.56:1 on white; warm alert text `#6B3A16` 8.04:1 on `#FBEBDD`. Dark: background `#151A17`, surface `#1E2520`, primary `#8FC2A8`, text `#E7ECE9`, secondary `#AEB8B2`, warm `#3A2A1E` / `#F6D3B6`. Cards use elevation 0 with a 1 px outline in dark and a soft shadow in light. Manrope is licensed SIL OFL 1.1 (licence file shipped).

## Consequences
- Easier: the home screen tells the user what to do next to complete the dossier; the figures shown are always
  consistent with the data and the PDF report.
- Harder: the first element of the home list is a header; scroll-to-item code must offset by one.
- Tests: dossier rules unit-tested (boundaries of the 30-day window, ties, empty inventory); header visibility
  (search, filter, selection); room tap applies the filter; next action and alert navigation; grid card overlays;
  contrast ratios of the palette asserted in a unit test.
- DEC-DOS-004 replaces the theme functions formerly in `main.dart`: it supersedes the blue-grey seed and Roboto
  typography of ADR-NFR-003 for the application UI (the PDF report keeps Roboto, DEC-EXP-013). `main.dart` still
  calls `buildLightTheme()` and `buildDarkTheme()`, now defined in `app_theme.dart`.
- As implemented: visibility is the provider `dashboardVisibleProvider`; figures come from
  `dossierSummaryProvider`, `warrantyAlertProvider` and `roomSummaryListProvider` with an injectable
  `dossierClockProvider`; the warm colours are a `ThemeExtension` (`WarmColors`).

## Alternatives Considered
- Bottom navigation bar of direction C: deferred, the application has one main destination; Tags, Settings and
  Backup stay in the overflow menu (no route restructuring in v3).
- `google_fonts` package: rejected, downloads fonts at runtime (network, privacy); bundling is deterministic and
  offline.
- Stored "justified" flag: rejected, derived data would go stale; computed on each emission (O(n), n = items).

## Diagram

```mermaid
classDiagram
    class DossierSummary {
        +int itemCount
        +int justifiedCount
        +Money totalValue
        +NextDossierAction? nextAction
        +double ratio
        +of(Iterable items)$ DossierSummary
    }
    class NextDossierAction {
        +Item item
        +Set~MissingProof~ missing
    }
    class MissingProof {
        <<enumeration>>
        document
        value
    }
    class RoomSummary {
        +String room
        +int itemCount
        +Money totalValue
        +List~Item~ thumbnails
    }
    class DossierFunctions {
        <<library dossier.dart>>
        +isJustified(Item item) bool
        +missingProofOf(Item item) Set~MissingProof~
        +nextWarrantyAlert(Iterable items, DateTime now) Item?
        +roomSummaries(Iterable items) List~RoomSummary~
    }
    class DossierHeader
    class ItemCollectionView {
        +Widget? header
    }
    class ItemGridCard
    class AppPalette {
        +Color sand$
        +Color sage$
        +Color ink$
        +Color warmContainer$
    }
    class AppShape {
        +String fontFamily$
        +double cardRadius$
        +double controlRadius$
    }
    DossierSummary --> NextDossierAction
    NextDossierAction --> MissingProof
    DossierFunctions ..> DossierSummary
    DossierFunctions ..> RoomSummary
    DossierHeader --> DossierSummary
    DossierHeader --> RoomSummary
    ItemCollectionView o-- DossierHeader : header
    ItemCollectionView *-- ItemGridCard
    ItemGridCard ..> AppPalette
    ItemGridCard ..> AppShape
```

```mermaid
sequenceDiagram
    participant L as itemListNotifierProvider
    participant P as dossier providers
    participant D as dossier.dart
    participant H as HomeScreen
    participant V as ItemCollectionView
    participant F as InventoryFiltersNotifier
    L-->>P: items emitted
    P->>D: DossierSummary.of(items), nextWarrantyAlert(items, now), roomSummaries(items)
    D-->>P: summary, alert, rooms
    H->>P: dashboardVisible (no search, filter, selection)
    alt visible
        H->>V: header = DossierHeader
    else hidden
        H->>V: header = null
    end
    Note over V: user taps a room card
    V->>F: setRooms({room})
    F-->>H: filters active, dashboard hidden
```

Legacy: ADR-025 (D-115..D-118)
