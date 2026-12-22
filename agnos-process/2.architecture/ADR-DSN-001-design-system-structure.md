# ADR-DSN-001: Design system structure

## Status
Accepted

## Context
MANDATORY DESIGN SYSTEM requires a single machine-readable source of truth for visual decisions before UI
work continues. FTR-DSN-001 instantiates it with RQ-DSN-001 (single visual token source in three tiers),
RQ-DSN-002 (raw visual literal absence, checked by a test) and RQ-DSN-003 (light and dark value parity with
4.5:1 contrast). The "Sérénité" identity of RQ-NFR-006 is already decided by DEC-DOS-004; ADR-NFR-003
(DEC-NFR-012..014: blue-grey seed, Roboto, 12 dp shapes) is contradicted by it and, under the precedence order
of RQ-MIG-008 (v3 > v2), DEC-DOS-004 prevails; DEC-NFR-015 (system-driven theme mode) is not contradicted.
State of the code on 2026-12-17: global colours in `AppPalette` and shapes in `AppShape`
(`lib/core/theme/app_theme.dart`), no semantic or component tier, about 91 local constants of
`lib/presentation/` holding raw visual values and 19 raw visual literals (counted by text search,
TASK-MIG-028). Forces: keep Material 3 theming (`ThemeData`, `ColorScheme`, component themes) as the
rendering path; no new dependency; verification must run in `flutter test` without a display.

## Decision

### DEC-DSN-001: Three-tier token classes
- **Statement**: The token module `lib/core/theme/` SHALL expose `GlobalTokens` (raw values), `SemanticTokens` (one light and one dark instance aliasing global tokens) and `ComponentTokens` (aliasing semantic tokens) for the three-tier token chain of RQ-DSN-001 and RQ-DSN-003.
- **Rationale**: Mirrors §2 of FTR-DSN-001 one to one, so a document row maps to one constant; `AppPalette` and `AppShape` become `GlobalTokens` without value change, which keeps the contrast ratios measured for DEC-DOS-004. Plain Dart classes stay readable headlessly (no `BuildContext`).

### DEC-DSN-002: Theme-bound semantic consumption
- **Statement**: Widgets SHALL read visual values through `Theme.of(context)` (`ColorScheme`, component themes, `ThemeExtension` classes built from `SemanticTokens`) or through `ComponentTokens`, never through `GlobalTokens`, for theme-independent widget code (RQ-DSN-001).
- **Rationale**: Material 3 component themes already carry radius, colour and state layers (§3 of FTR-DSN-001); routing semantic colours through `ColorScheme` and `ThemeExtension` (as `WarmColors` does today) makes light/dark switching automatic. Evidence: current `_build` already maps `AppPalette` onto `ColorScheme` and component themes.

### DEC-DSN-003: Raw visual literal check test
- **Statement**: The test suite SHALL include a design-system check test that scans the Dart files of `lib/` outside `lib/core/theme/` (generated files excluded) with the literal patterns of RQ-DSN-002 and fails naming each file and line, for drift prevention (RQ-DSN-002).
- **Rationale**: Runs in `flutter test` with no new dependency (pattern scan with `dart:io` and `RegExp`); patterns: `Color(0x`, `Color.fromARGB`, `Color.fromRGBO`, `Colors.`, numeric arguments of `fontSize`, `BorderRadius.circular`, `EdgeInsets.*`, `SizedBox(width|height)`, `size:` of icons, `Duration(milliseconds|seconds)` in widgets, and `const double|int` declarations holding a raw visual value. A text scan can miss computed values; the DoD item "UI change consumes design-system tokens" covers the rest.

### DEC-DSN-004: Sérénité precedence over the v2 theme
- **Statement**: The design system SHALL take DEC-DOS-004 as the source of its global values and mark DEC-NFR-012, DEC-NFR-013 and DEC-NFR-014 as superseded by DEC-DOS-004, keeping DEC-NFR-015 in force, for a single consistent theme decision (RQ-MIG-008, RQ-NFR-006).
- **Rationale**: RQ-MIG-008 orders v3 requirements before v2; RQ-NFR-006 (v3) fixes sage, sand, Manrope and cards of 20 to 24, which contradict DEC-NFR-012..014; system-driven theme mode (DEC-NFR-015) is compatible with RQ-NFR-006 and in effect: `lib/main.dart` sets `theme` and `darkTheme` and leaves `MaterialApp.themeMode` at its default, `ThemeMode.system`.

## Consequences
- Easier: re-theming or adjusting a value is a single edit in `lib/core/theme/`; a grep of a token name lists all its uses; contrast and parity are testable headlessly (RQ-DSN-003).
- Harder: every new visual value needs a token row in FTR-DSN-001 §2 or §4 first; widgets lose the convenience of local raw constants.
- Constrained: the about 91 local constants and 19 raw literals must be migrated before the check test of DEC-DSN-003 can pass (PLAN-MIG-005, Handoff); until then the test cannot be enabled without failing.
- ADR-NFR-003 stays Accepted for DEC-NFR-015 only; its other decisions are historical.

## Alternatives Considered
- **Keep `AppPalette` / `AppShape` as a flat token set**: rejected, no semantic role names, so light/dark pairs and component reuse stay implicit (violates RQ-DSN-001 tiers).
- **Third-party theming package (`flex_color_scheme`)**: rejected, a new dependency for what `ThemeData` already does; same reason as DEC-NFR-012 history.
- **Generated tokens from a JSON/YAML source (design-token tooling, build_runner)**: rejected for now, one more generator and source format for 16 colours and a few scales; can be revisited if mockup sync (FTR-DSN-001 §7.4) needs it.
- **Custom lint rule via `custom_lint` / analyzer plugin for DEC-DSN-003**: rejected, new dependency and plugin maintenance; the scan test gives the same failing signal in CI.
- **Mark the whole ADR-NFR-003 superseded**: rejected, it would retire DEC-NFR-015, still valid and coded.

## Diagram

Static view: token tiers and their consumers (RQ-DSN-001, DEC-DSN-001, DEC-DSN-002).

```mermaid
classDiagram
    class GlobalTokens {
        +Color colourSand100
        +Color colourSage600
        +double radiusCard
        +double space4
    }
    class SemanticTokens {
        +Color surfaceBase
        +Color textPrimary
        +Color accentDefault
        +double spaceDefault
        +light()
        +dark()
    }
    class ComponentTokens {
        +double photoTileCorner
        +double cardCorner
        +Duration viewerPageDuration
    }
    class ThemeBuilder {
        +buildLightTheme() ThemeData
        +buildDarkTheme() ThemeData
    }
    class Widget
    class DesignSystemCheckTest
    SemanticTokens --> GlobalTokens : aliases
    ComponentTokens --> SemanticTokens : aliases
    ThemeBuilder --> SemanticTokens : maps to ColorScheme and component themes
    Widget --> ThemeBuilder : Theme.of(context)
    Widget --> ComponentTokens : reads
    DesignSystemCheckTest ..> Widget : scans source for raw literals
```

Dynamic view: a widget resolves a value, and the check test guards drift (DEC-DSN-002, DEC-DSN-003).

```mermaid
sequenceDiagram
    participant App as MaterialApp
    participant TB as ThemeBuilder
    participant ST as SemanticTokens
    participant GT as GlobalTokens
    participant W as Widget
    participant CT as DesignSystemCheckTest
    App->>TB: buildLightTheme() / buildDarkTheme()
    TB->>ST: light() / dark()
    ST->>GT: alias global values
    TB-->>App: ThemeData (ColorScheme, component themes, extensions)
    W->>App: Theme.of(context)
    App-->>W: semantic colours, radii, state layers
    W->>W: ComponentTokens.photoTileCorner
    CT->>W: scan lib/ outside lib/core/theme/
    CT-->>CT: fail with file:line on a raw visual literal
```

Theme decision lineage (DEC-DSN-004).

```mermaid
flowchart LR
    N12[DEC-NFR-012 blue-grey seed] -->|superseded by| D4[DEC-DOS-004 Sérénité tokens]
    N13[DEC-NFR-013 Roboto] -->|superseded by| D4
    N14[DEC-NFR-014 12 dp shapes] -->|superseded by| D4
    N15[DEC-NFR-015 system theme mode] -->|kept| DS[ADR-DSN-001 design system]
    D4 -->|global values| DS
```
