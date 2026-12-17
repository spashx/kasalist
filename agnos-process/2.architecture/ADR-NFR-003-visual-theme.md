# ADR-NFR-003: Visual theme

## Status
Accepted

## Context
RQ-NFR-002 establishes a professional-grade user interface across all screens: Material Design 3, a cohesive colour scheme, consistent typography, deliberate component styling, and light and dark modes that follow the operating system preference. The theme in place before this decision was minimal (an indigo seed colour only), with no cohesive typography, component styling or dark mode.

The choice was between native Flutter Material 3 (`ThemeData` plus manual component refinement) and a third-party theme package (for example `flex_color_scheme`). Scope: colour scheme and seed colour, typography (family, sizes, weights), component styling (buttons, input fields, cards, dialogs), dark mode and system theme adaptation.

Package evaluation:

| Option | Evaluation | Outcome |
|---|---|---|
| Native Material 3 (`ThemeData` and manual styling) | Already in Flutter, zero new dependency, full control, sufficient for a professional look | Accepted |
| `flex_color_scheme` | 40+ pre-built schemes, higher abstraction, well maintained, one more dependency | Considered, not selected |
| Material Theme Builder (online tool) | Exports generated `ThemeData` code once, no runtime dependency | Accepted as a design tool guiding the native implementation |

This ADR is the design-system ADR of the project: every UI-affecting ADR references it. ADR-DOS-001 extends it with the v3 "Sérénité" identity (DEC-DOS-004, RQ-NFR-006). The legacy record was left in status "Proposed"; the theme was implemented, then partly replaced by DEC-DOS-004 (see Consequences). Superseded in that role by ADR-DSN-001 (DEC-DSN-004); DEC-NFR-015 stays in force.

Requirements motivating the decisions: RQ-NFR-002 (amended in effect by RQ-NFR-006 through ADR-DOS-001).

## Decision

### DEC-NFR-012: Native Material 3 blue-grey seed scheme
- **Statement**: The application theme SHALL use native Flutter `ThemeData` with `ColorScheme.fromSeed`, a deep blue-grey seed (`0xFF1A5276`) in light mode and a light blue seed (`0xFF5DADE2`) in dark mode, and no theme package, for a cohesive professional colour scheme (RQ-NFR-002).
- **Rationale**: Blue-grey evokes trust and stability for an insurance justification application; a light seed keeps contrast in dark mode; `fromSeed` derives every semantic colour (containers, surface, error) consistently; no dependency keeps the project lean. Superseded by DEC-DOS-004 (RQ-MIG-008, DEC-DSN-004).

### DEC-NFR-013: Default Material 3 Roboto type scale
- **Statement**: The application theme SHALL use the default Material 3 `textTheme` (Roboto, display to label styles) with no bundled font file for consistent typography (RQ-NFR-002).
- **Rationale**: The Material 3 scale is designed for readability and hierarchy; Roboto is ubiquitous on Android and available through Material defaults; no font files reduces bundle size and start-up cost. Superseded by DEC-DOS-004 (RQ-MIG-008, DEC-DSN-004).

### DEC-NFR-014: 12 dp rounded component shapes
- **Statement**: The application theme SHALL apply component themes with a 12 dp corner radius for elevated buttons (24 x 12 padding), outlined input fields, cards (elevation 1) and dialogs for cohesive component styling (RQ-NFR-002).
- **Rationale**: 12 dp corners look modern and approachable while staying professional; subtle Material elevation gives depth and hierarchy; one radius across components gives visual cohesion; shapes and shadows adapt to light and dark contexts. Superseded by DEC-DOS-004 (RQ-MIG-008, DEC-DSN-004).

### DEC-NFR-015: System-driven theme mode
- **Statement**: The application SHALL expose a light theme and a dark theme with `ThemeMode.system` for automatic adaptation to the operating system dark-mode preference (RQ-NFR-002).
- **Rationale**: RQ-NFR-002 explicitly requires OS preference detection; users expect applications to respect display and accessibility settings; no toggle or settings logic is needed.

## Consequences
- All Material components inherit the theme, and every `Theme.of(context)` use reflects it immediately; users with OS dark mode see the dark theme; users cannot override the mode inside the application.
- DEC-NFR-012, DEC-NFR-013 and DEC-NFR-014 are superseded by DEC-DOS-004 (ADR-DOS-001): `lib/core/theme/app_theme.dart` replaces the theme of `main.dart` with the sage palette (`AppPalette`, seed `0xFF3E6B57`, explicit light and dark overrides), the bundled Manrope font (`AppShape.fontFamily`), and radii of 20 (cards, dialogs) and 16 (buttons, inputs, snack bars). The PDF report keeps Roboto (DEC-EXP-013). The `main.dart` comments still cite the blue-grey seed (stale comment, not a behaviour).
- DEC-NFR-015 remains in force: `MaterialApp.router` receives `buildLightTheme()` and `buildDarkTheme()` and sets no `themeMode`, so Flutter's default `ThemeMode.system` applies.
- Design-system gap (MANDATORY DESIGN SYSTEM): this record does not define a token-based design system. It specifies a seed colour and inline `ThemeData` literals, with no token tiers, no machine-readable source of truth and no verification mechanism. The current `app_theme.dart` holds named colour and shape constants (`AppPalette`, `AppShape`, `WarmColors`), with contrast ratios asserted in `test/core/theme/app_theme_test.dart`, but has no spacing, typography-scale or component-metric tokens; widgets keep local spacing constants (for example `_gridSpacing` in `photos_section.dart`). A dedicated design-system requirement and ADR are still to be produced.

| Decision | Benefit | Trade-off |
|---|---|---|
| DEC-NFR-012 | Zero dependency; full control; Material 3 semantic colours | Deliberate design choices instead of pre-built schemes |
| DEC-NFR-013 | No font files; standard readability | Less distinctive typography |
| DEC-NFR-014 | Modern, cohesive appearance | More opinionated Material 3 look |
| DEC-NFR-015 | Respects user settings; zero friction | No in-app theme toggle |

Future enhancements recorded in the legacy document, not decided: in-app theme toggle, custom seed colour picker, accessibility refinements (contrast, button sizes, text scaling), custom font.

## Alternatives Considered
- `flex_color_scheme`: considered, not selected; the native approach is sufficient for the insurance and asset inventory domain and avoids a dependency.
- Material Theme Builder generated code: used as a design tool only, not as a runtime artefact.
- Bundled custom fonts (Google Fonts): not selected in this record (no font files); later adopted by DEC-DOS-004 with a bundled Manrope.

## Diagram

Static view: theme types in the current code (`lib/core/theme/app_theme.dart`, `lib/main.dart`).

```mermaid
classDiagram
    class FlutinsApp
    class ThemeData {
        <<external>>
    }
    class ColorScheme {
        <<external>>
        +fromSeed(seedColor, brightness)$
    }
    class AppPalette {
        +Color sand$
        +Color sage$
        +Color nightGround$
        +Color nightSage$
    }
    class AppShape {
        +String fontFamily$
        +double cardRadius$
        +double controlRadius$
    }
    class WarmColors {
        +Color container
        +Color onContainer
    }
    class buildLightTheme {
        <<function>>
    }
    class buildDarkTheme {
        <<function>>
    }
    FlutinsApp ..> buildLightTheme : theme
    FlutinsApp ..> buildDarkTheme : darkTheme
    buildLightTheme ..> ThemeData
    buildDarkTheme ..> ThemeData
    ThemeData --> ColorScheme
    ColorScheme ..> AppPalette : seed and overrides
    ThemeData ..> AppShape : font, radii
    ThemeData --> WarmColors : extension
```

Dynamic view: theme selection following the OS brightness (DEC-NFR-015).

```mermaid
sequenceDiagram
    participant OS as Operating system
    participant App as MaterialApp.router
    participant T as buildLightTheme / buildDarkTheme
    participant W as Widgets
    App->>T: build light and dark ThemeData at start-up
    OS-->>App: platform brightness (light)
    App->>W: provide light theme
    W->>W: Theme.of(context) styles components
    OS-->>App: brightness changed to dark
    App->>W: provide dark theme (ThemeMode.system)
    W->>W: rebuild with dark colours
```

Legacy: ADR-013 (D-58..D-61)
