# FTR-DSN-001: Design system

## Overview
Single machine-readable source of truth for every visual decision of the application (colours, typography,
spacing, radii, strokes, elevation, icon sizes, durations), consumed by code as tokens, as required by
MANDATORY DESIGN SYSTEM. It formalises the "Sérénité" identity of RQ-NFR-006 and DEC-DOS-004 (sand ground,
sage accent, bundled Manrope, soft rounded components, light and dark themes) into three token tiers.
Instantiated from the `agnos-design-system` template (TASK-MIG-028, PLAN-MIG-005). Decisions: ADR-DSN-001.
State on 2026-12-17 (PLAN-MIG-006): the three tiers are coded in `lib/core/theme/design_tokens.dart`;
every visual constant of `lib/core/`, `lib/main.dart` and `lib/presentation/` aliases a token, and the check test
`test/core/theme/design_system_check_test.dart` (RQ-DSN-002) passes on that scope.

## Stakeholders
- **Owner**: Project stakeholder
- **Consumers**: Every screen and widget of `lib/presentation/`; the light and dark themes; developers and AI agents changing UI code

---

## Non-Functional Requirements

### RQ-DSN-001: Single visual token source
- **Category**: Non-Functional
- **NFR Type**: Maintainability
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL declare every visual value (colour, font family, font size, font weight, spacing, corner radius, stroke width, elevation, icon size, animation duration) in the token module `lib/core/theme/`, organised in global, semantic and component tiers where a component token aliases a semantic token and a semantic token aliases a global token.
- **Metric**: Number of visual values declared outside `lib/core/theme/` = 0; number of component or semantic tokens holding a raw value = 0
- **Measurement Method**: Raw-literal check test of RQ-DSN-002 and review of the token module against §2 of this document
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the token module
  - When a semantic or component token is read
  - Then its value is a reference to a token of the tier below it
  - Given any widget of `lib/presentation/`
  - When it needs a colour, size, radius, stroke, elevation or duration
  - Then it reads a token of `lib/core/theme/`
- **Dependencies**: RQ-NFR-002, RQ-NFR-006, ADR-DSN-001, ADR-DOS-001 (DEC-DOS-004)

### RQ-DSN-002: Raw visual literal absence
- **Category**: Non-Functional
- **NFR Type**: Maintainability
- **EARS Type**: Unwanted-behavior
- **Statement**: IF a Dart file of `lib/` outside `lib/core/theme/` contains a raw colour literal, a raw numeric font size, corner radius, stroke width, padding, gap, icon size or animation duration, THEN the design-system check test SHALL fail and name the file and line.
- **Metric**: Raw visual literals outside the token module reported by the check test = 0
- **Measurement Method**: Unit test parsing `lib/` (generated files excluded) run by `flutter test`
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a widget file outside `lib/core/theme/` containing `Color(0xFF000000)` or `SizedBox(height: 8)`
  - When the design-system check test runs
  - Then it fails and reports that file and line
  - Given no raw visual literal outside the token module
  - When the check test runs
  - Then it passes
- **Dependencies**: RQ-DSN-001, ADR-DSN-001

### RQ-DSN-003: Theme value parity
- **Category**: Non-Functional
- **NFR Type**: Usability
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL give every semantic colour token one light value and one dark value, each text colour meeting a 4.5:1 contrast ratio on the surface it is used on.
- **Metric**: Semantic colour tokens without a light or a dark value = 0; text/surface pairs below 4.5:1 = 0
- **Measurement Method**: Unit test of the semantic colour table in both themes (extends `test/core/theme/app_theme_test.dart`)
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the semantic colour tokens
  - When the light and the dark themes are built
  - Then each token resolves to a global colour in each theme
  - And each text token reaches at least 4.5:1 on its surface token
- **Dependencies**: RQ-NFR-006, RQ-DSN-001, ADR-DSN-001

---

# Design system document (template instance)

## 0. Agent Operating Rules (read this first)

An agent making ANY change that touches colour, size, spacing, radius, stroke, elevation, duration or
component state SHALL resolve the value through the token chain, never skipping a tier (RQ-DSN-001):

```
Need a visual value for new or changed UI code
  1. A COMPONENT token (§4) already names it?      -> use it.
  2. A SEMANTIC token (§2) fits the role?           -> use it (or add a component token aliasing it).
  3. No token fits:
       reusable role  -> add a SEMANTIC token row to §2 in the same change, then use it;
       truly one-off  -> add a COMPONENT token to §4 aliasing a semantic token; a second
                         one-off with the same value proves it is a semantic token.
  4. NEVER add a GLOBAL palette or scale entry while implementing a component: stop and ask.
```

Hard rules (RQ-DSN-002, checked by the design-system check test; a violation is a defect):
1. No `Color(0x...)`, `Color.fromARGB`, `Color.fromRGBO` or `Colors.<name>` outside `lib/core/theme/`.
2. No raw numeric font size, radius, stroke, padding, gap, icon size or duration outside `lib/core/theme/`,
   including in local named constants: a local constant MAY alias a token, never hold a raw value.
3. Component tokens alias semantic tokens; semantic tokens alias global tokens; only global tokens hold values.
4. Two components needing the same-looking thing share one token.
5. A state visual rule not in §3 is either already decided (look it up) or new (add it to §3 first).

When blocked (no token, not one-off, not a clear semantic role): stop and ask the user.

## 1. Purpose & Principles

- **Calm ground**: surfaces use the warm sand / night ground pair; saturated colour is reserved for the sage
  accent and the warm attention colour (RQ-NFR-006).
- **Readable first**: every text token reaches 4.5:1 on its surface in both themes (RQ-DSN-003).
- **Soft, not sharp**: interactive containers are rounded (cards 20, controls 16); no square corner on a
  touchable surface.
- **Offline identity**: the typeface is bundled; no visual resource is downloaded at run time (RQ-NFR-006).
- **One place to change**: re-theming is a token-module edit, never a call-site edit (RQ-DSN-001).

## 2. Foundations — Design Tokens

Three tiers in `lib/core/theme/` (§7.1): global (raw values) <- semantic (roles) <- component (usages).

### Naming grammar

| Tier | Pattern | Example | Dart identifier |
|---|---|---|---|
| Global | `<category>.<family>.<step>` | `colour.sage.500`, `size.space.4` | `GlobalTokens.colourSage500`, `GlobalTokens.space4` |
| Semantic | `<category>.<role>.<variant?>` | `colour.text.secondary`, `space.small` | `SemanticColors.light.textSecondary`, `SemanticTokens.spaceSmall` |
| Component | `<component>.<part>.<state?>` | `photoTile.corner` | `ComponentTokens.photoTileCorner` |

Transliteration: dots removed, lowerCamelCase, class per tier (DEC-DSN-001); theme-dependent semantic colours
are fields of `SemanticColors.light` / `SemanticColors.dark`, every other semantic token is a static of `SemanticTokens`.

### 2.1 Colour

**Global palette** (the only place hex values appear; current names in `AppPalette`):

| Global token | Hex | Current constant |
|---|---|---|
| `colour.sand.100` | `#F3EFE8` | `AppPalette.sand` |
| `colour.white` | `#FFFFFF` | `AppPalette.card` |
| `colour.sand.300` | `#E3DDD2` | `AppPalette.outline` |
| `colour.sage.600` | `#3E6B57` | `AppPalette.sage` |
| `colour.sage.300` | `#8FC2A8` | `AppPalette.nightSage` |
| `colour.ink.900` | `#26302B` | `AppPalette.ink` |
| `colour.ink.600` | `#5F6B64` | `AppPalette.inkMuted` |
| `colour.ink.100` | `#E7ECE9` | `AppPalette.nightInk` |
| `colour.ink.300` | `#AEB8B2` | `AppPalette.nightInkMuted` |
| `colour.night.950` | `#151A17` | `AppPalette.nightGround` |
| `colour.night.900` | `#1E2520` | `AppPalette.nightCard` |
| `colour.night.800` | `#2F3833` | `AppPalette.nightOutline` |
| `colour.peach.100` | `#FBEBDD` | `AppPalette.warmContainer` |
| `colour.peach.900` | `#6B3A16` | `AppPalette.onWarmContainer` |
| `colour.peach.800` | `#3A2A1E` | `AppPalette.nightWarmContainer` |
| `colour.peach.200` | `#F6D3B6` | `AppPalette.nightOnWarmContainer` |
| `colour.black` | `#000000` | `GlobalTokens.colourBlack` (photo viewer) |

**Semantic roles** (light / dark):

| Semantic token | Light | Dark | Flutter binding |
|---|---|---|---|
| `colour.surface.base` | `colour.sand.100` | `colour.night.950` | `ColorScheme.surface` |
| `colour.surface.elevated` | `colour.white` | `colour.night.900` | cards, dialogs, inputs, chips |
| `colour.surface.immersive` | `colour.black` | `colour.black` | `SemanticTokens.surfaceImmersive` (photo viewer ground) |
| `colour.border.default` | `colour.sand.300` | `colour.night.800` | `ColorScheme.outlineVariant` |
| `colour.text.primary` | `colour.ink.900` | `colour.ink.100` | `ColorScheme.onSurface` |
| `colour.text.secondary` | `colour.ink.600` | `colour.ink.300` | `ColorScheme.onSurfaceVariant` |
| `colour.text.onAccent` | `colour.white` | `colour.night.950` | `ColorScheme.onPrimary` |
| `colour.text.onImmersive` | `colour.white` | `colour.white` | `SemanticTokens.textOnImmersive` (photo viewer text and icons) |
| `colour.accent.default` | `colour.sage.600` | `colour.sage.300` | `ColorScheme.primary` |
| `colour.attention.container` | `colour.peach.100` | `colour.peach.800` | `WarmColors.container` |
| `colour.attention.onContainer` | `colour.peach.900` | `colour.peach.200` | `WarmColors.onContainer` |

- **Theming**: light and dark; each semantic token has one global value per theme (RQ-DSN-003); component
  tokens are theme-independent and always alias the semantic tier. Other `ColorScheme` roles come from
  `ColorScheme.fromSeed(seedColor: SemanticTokens.colourSeed)` (= `colour.sage.600`). The Dart field of each role
  drops the category: `colour.surface.base` -> `surfaceBase`, `colour.attention.onContainer` -> `attentionOnContainer`.
- **User-overridable colours**: none; the theme follows the operating system mode (DEC-NFR-015), with no user setting.

### 2.2 Typography

- **Font family**: Manrope (weights 400 to 800, bundled under `assets/fonts/`, SIL OFL 1.1); fallback: the
  platform default sans-serif. Token: `SemanticTokens.fontFamily` -> `GlobalTokens.fontManrope`.
- **Type scale**: Material 3 text theme roles (`displayLarge` .. `labelSmall`) with the Manrope family;
  app bar title: `SemanticTokens.textAppBarTitleSize` (22) and `textAppBarTitleWeight` (w800).
- **Dynamic-fit bounds**: no text is programmatically shrunk; long text is ellipsised by max-lines constants.
- **Printed report type scale** (PDF points, Manrope 400/700/800 embedded, RQ-EXP-010, DEC-EXP-017): globals
  `fontSize8`, `fontSize9`, `fontSize10`, `fontSize12`, `fontSize18`, `fontSize30` (new, report only) and
  `fontSize22`; semantic `reportTextCaption` 8, `reportTextTable` 9, `reportTextBody` 10, `reportTextSubtitle` 12,
  `reportTextHeading` 18, `reportTextFigure` 22, `reportTextDisplay` 30. Rationale: an A4 document read on paper
  or full-screen needs its own point scale; the Material text theme does not apply to the `pdf` package.

### 2.3 Spacing & Layout Grid

- **Base unit**: 4 logical pixels.
- **Spacing scale** (`SemanticTokens`): `spaceNone` 0, `spaceHairline` 2, `spaceTight` 4, `spaceCompact` 6,
  `spaceSmall` 8, `spaceSnug` 10, `spaceMedium` 12, `spaceDefault` 16, `spaceLoose` 24 (globals `space0` ..
  `space24`). `spaceCompact` (6, settings fields) and `spaceSnug` (10, grid chip padding and dossier thumbnail
  overlap) are off-scale steps kept to preserve the rendering in place before PLAN-MIG-006; the stakeholder
  may round them to the 4 grid later.
- **Canvas/DPI scaling model**: Flutter logical pixels; no custom canvas scaling.
- **Layout tokens** (`SemanticTokens`): `layoutBreakpointCompact` 600, `layoutBreakpointMasterDetail` 840,
  `layoutContentMaxWidth` 720, `layoutTextMaxWidth` 420, `layoutGridMaxExtent` 220, `layoutFabClearance` 88,
  `layoutPopupMaxHeight` 240, `layoutLabelWidth` 140, `layoutStripCardWidth` 156, `layoutStripHeight` 124,
  `layoutRowCompact` 40.
- **Media and indicator boxes** (`SemanticTokens`): `indicatorSmall` 20, `iconBox` 36, `thumbnailSmall` 40,
  `thumbnailMedium` 56, `thumbnailLarge` 72, `indicatorRing` 76, `mediaPlaceholderHeight` 160,
  `mediaPreviewMaxHeight` 360.
- **Printed report boxes** (`SemanticTokens`, PDF points, RQ-EXP-010): `reportPageMargin` 40 (size40),
  `reportPhotoFrameWidth` 240 (size240), `reportPhotoFrameHeight` 220 (size220), `reportPhotoTileHeight` 124
  (size124); existing globals reused, no new value.

### 2.4 Geometry

- **Corner radius scale** (`SemanticTokens`): `radiusSmall` 8 (form photo tiles, item thumbnails; non-card under
  RQ-NFR-006), `radiusMedium` 12 (chips, thumbnails, icon boxes, detail photos), `radiusControl` 16 (buttons,
  inputs, snack bars), `radiusCard` 20 (cards, dialogs; RQ-NFR-006 range 20 to 24); stadium shapes for chips and
  the FAB come from Material `StadiumBorder`.
- **Stroke/border width scale**: `strokeHairline` 1 (dividers), `strokeEmphasis` 2 (selected border, thumbnail
  border, progress indicators), `strokeRing` 8 (dossier completeness ring).
- **Elevation/shadow model**: `elevationFlat` 0 (dark cards, app bar), `elevationSoft` 1 (light cards),
  `elevationRaised` 4 (autocomplete options popup); `shadowAlpha` 18/255 on `textPrimary` for the card shadow;
  dark cards use a `borderDefault` outline instead of a shadow. `attentionTintAlpha` 30/255 tints with the
  attention text colour.

### 2.5 Iconography & Imagery

- **Style**: Material Icons, outlined variants where available.
- **Format & sizing**: vector icon font; icon scale (`SemanticTokens`): `iconSmall` 16, `iconMedium` 18,
  `iconLarge` 32, `iconXLarge` 36, `iconHeroSmall` 48, `iconHero` 72, `iconHeroLarge` 96; other icons keep the
  Material default size (24).
- **Sourcing policy**: no illustration assets; user photos are raster, displayed through decrypted
  thumbnails and kept at their stored resolution (RQ-MED-007).

### 2.6 Motion & Timing

- **Duration scale**: `SemanticTokens.motionPage` 250 ms (photo viewer page change); Material defaults elsewhere.
- **Easing**: Material default curves.
- **When not to animate**: list filtering and search results update without animation.

## 3. Component Interaction States

| State | Trigger | Visual rule (token reference) | Notes |
|---|---|---|---|
| Idle/default | no interaction | component base tokens | |
| Hover | pointer over (Windows) | Material 3 state layer on `colour.accent.default` | no hover on touch |
| Active/pressed | pointer or touch down | Material 3 state layer (pressed) | |
| Focused | keyboard focus | Material 3 focus indicator | visible without pointer (RQ-NFR-004) |
| Disabled | control inactive | Material 3 disabled opacity | |
| Selected | item in selection mode (RQ-SEL-001) | `stroke.emphasis` border in `colour.accent.default` plus check icon | never colour alone |
| Error/invalid | failed validation | `ColorScheme.error` text under the field | form validation only |

## 4. Component Catalogue

Component tokens coded in `ComponentTokens`: `cardCorner` -> `radiusCard`, `controlCorner` -> `radiusControl`,
`photoTileCorner` -> `radiusSmall`. Other components reference semantic tokens directly (FTR-DSN-001 §2, tier
rule) through local alias constants.

### Card
| Field | Value |
|---|---|
| Anatomy | container, outline (dark) |
| States implemented | Idle, Pressed, Selected |
| Tokens used | `ComponentTokens.cardCorner`, `surfaceElevated`, `elevationSoft` / `elevationFlat`, `shadowAlpha`, `borderDefault` (dark) |
| Behaviour owner | RQ-SCR-012, RQ-DOS-002 |

### Control (buttons, inputs, snack bar)
| Field | Value |
|---|---|
| Anatomy | container, border |
| States implemented | Idle, Hover, Pressed, Focused, Disabled, Error (inputs) |
| Tokens used | `ComponentTokens.controlCorner`, `surfaceElevated` (input fill), `borderDefault` (input border) |
| Behaviour owner | RQ-OBJ-001, RQ-SET-002 |

### Photo tile (item form)
| Field | Value |
|---|---|
| Anatomy | image, overlay actions, placeholder |
| States implemented | Idle, Pressed |
| Tokens used | `ComponentTokens.photoTileCorner` (via `AppConstants.photoTileRadius`), `mediaPlaceholderHeight`, `iconHeroSmall` / `iconLarge` (broken image) |
| Behaviour owner | RQ-MED-001, RQ-MED-009 |

### Photo viewer
| Field | Value |
|---|---|
| Anatomy | immersive ground, app bar, page indicator |
| States implemented | Idle |
| Tokens used | `surfaceImmersive`, `textOnImmersive`, `motionPage` |
| Behaviour owner | RQ-DET-002 |

### Completeness ring (dossier)
| Field | Value |
|---|---|
| Anatomy | track, value arc, label |
| States implemented | Idle |
| Tokens used | `indicatorRing` (box), `strokeRing` (arc), `accentDefault` (value) |
| Behaviour owner | RQ-DOS-002 |

### Printed report (PDF)
| Field | Value |
|---|---|
| Anatomy | cover band, info cards, key figures, running header, footer, section title, table (header row, zebra rows, subtotal and total rows), property grid, photo frame and tiles, annex badge and framed invoice page |
| States implemented | Idle (print) |
| Tokens used | `SemanticColors.light` roles only (`accentDefault` band, header rows, grand total, rules; `textOnAccent`; `surfaceBase` zebra rows, cards, frames; `borderDefault` rules and subtotal rows; `textPrimary`; `textSecondary` labels), report type scale and boxes (§2.2, §2.3), `spaceHairline`..`spaceLoose`, `radiusSmall`, `strokeHairline`, `strokeEmphasis`, `iconBox` (annex badge, page number column) |
| Behaviour owner | RQ-EXP-010, RQ-EXP-011, RQ-EXP-013 (DEC-EXP-018) |

### Grid card chip (home)
| Field | Value |
|---|---|
| Anatomy | chip container, label |
| States implemented | Idle |
| Tokens used | `radiusMedium`, `spaceSnug` (horizontal padding), `spaceTight` (vertical padding) |
| Behaviour owner | RQ-SCR-012 |

## 5. Layout Patterns

- **Adaptive master-detail**: list and detail side by side from `layout.masterDetail` (840) wide, single
  pane below (RQ-NFR-003).
- **Centred reading column**: forms and settings limited to `layout.maxContentWidth` (720), padded by
  `space.default`.
- **Responsive grid**: item grid with max cross-axis extent `layout.gridMaxExtent` (220).

## 6. Accessibility & Ergonomics

- **Contrast**: 4.5:1 for every text/surface semantic pair in both themes (RQ-DSN-003, RQ-NFR-006).
- **Minimum hit target size**: 48 x 48 logical pixels (Material default); not lowered by any token.
- **Resizability**: content reflows with the window; master-detail from 840 wide (RQ-NFR-003).
- **Never colour-alone**: selection adds a check icon; attention colour is paired with an icon and a label.

## 7. Framework Binding

### 7.1 Token module
`lib/core/theme/design_tokens.dart`, no dependency on a `BuildContext`, testable headlessly. Classes
`GlobalTokens` (raw values), `SemanticColors` (`light` and `dark` instances), `SemanticTokens`
(theme-independent roles) and `ComponentTokens` (DEC-DSN-001); the former `AppPalette` and `AppShape` were
removed in TASK-MIG-030. Spec name -> identifier: drop dots, lowerCamelCase.

### 7.2 Rendering integration
`buildLightTheme()` / `buildDarkTheme()` map semantic tokens onto `ThemeData`, `ColorScheme` and component
themes; colours not covered by `ColorScheme` go through `ThemeExtension` classes (today `WarmColors`).
Widgets read `Theme.of(context)` or component tokens, never global tokens (DEC-DSN-002).

### 7.3 State-to-code mapping
Material 3 `WidgetState` (hovered, pressed, focused, disabled, selected, error) through the component themes
of `ThemeData`.

### 7.4 Prototyping / mockup sync
No external mockup tool. Reference mockups, if any, are mirrored by hand into §2 with a rationale note for any
deviation, reviewed at each UI task (DoD item "UI change consumes design-system tokens").

## 8. Testability

- **Headless verification**: token resolution, theme parity and contrast (`test/core/theme/app_theme_test.dart`,
  RQ-DSN-003); visual appearance checked manually on Windows and Android.
- **Regression check**: design-system check test (RQ-DSN-002, DEC-DSN-003) run by `flutter test`.

## 9. Governance

- **Adding a token**: add the row to this document (tier, name per grammar, value or alias) and the constant
  in the same change; migrate call sites in that change.
- **Changing a token's value**: never requires a call-site edit; if it does, the token structure is defective.
- **Deprecating a token**: remove only after a grep finds zero references.
- **Drift prevention**: §0 rules and the check test of RQ-DSN-002.
- **Document ownership**: project stakeholder approves new global tokens; agents may add semantic and
  component tokens per §0.

## 10. Non-Goals

- Does not define application behaviour, owned by the functional requirements.
- Does not define the PDF report layout (owned by RQ-EXP-010 and ADR-EXP-004); since DEC-EXP-018 the report
  (`lib/data/services/report/`) consumes the §2 tokens and its files are in the scope of the check test.
- Does not define the localised texts (FTR-LNG-001).

---

## Appendix: Good / Bad Examples

| Bad | Good | Why |
|---|---|---|
| `const SizedBox(height: 8)` in a widget | `SizedBox(height: SemanticTokens.spaceSmall)` | Raw literal vs token (§0 rule 2) |
| `static const double _radius = 8;` in a widget | `ComponentTokens.photoTileCorner` aliasing `radius.small` | A local constant may alias, never hold a value |
| `backgroundColor: Colors.black` in the photo viewer | `viewer.ground` -> `colour.surface.immersive` | Raw colour outside the token module (§0 rule 1) |
| Two widgets each defining `_gap = 16` | Both use `space.default` | Same value, different names (§0 rule 4) |
