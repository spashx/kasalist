<!-- Generated with Claude Code -->

# ADR-018: Internationalisation -- French and English User Interface (RQ-LNG-001, RQ-LNG-002, RQ-SET-002)

## Status

Accepted

---

## Context

v1.0 hard-codes about 200 English strings in private `_Strings` classes spread over 20 files,
plus English validation messages inside the domain layer (`ItemValidator`). Dates are rendered
as ISO `yyyy-MM-dd`. RQ-LNG-001 requires a complete French and English UI with a user override
(RQ-SET-002); RQ-LNG-002 requires locale-aware dates and amounts.

---

## Decision

### D-81 -- Flutter `gen-l10n` with ARB files

- Dependencies: `flutter_localizations` (SDK) and `intl` (version pinned by the Flutter SDK).
- `l10n.yaml`: `arb-dir: lib/l10n`, `template-arb-file: app_en.arb`,
  `output-dir: lib/l10n/generated`, `output-class: AppLocalizations`, `nullable-getter: false`.
- `pubspec.yaml`: `flutter: generate: true`.
- Files: `lib/l10n/app_en.arb` (template, with `@key` descriptions) and `lib/l10n/app_fr.arb`.
- Generated Dart files are **committed** (same policy as the committed `*.g.dart` files of v1.0),
  so the project builds without a code-generation step.
- Key naming: `<screen><Element>` in lowerCamelCase (e.g. `homeSearchHint`,
  `itemFormLabelName`). ICU plurals for counts (`{count, plural, =1{...} other{...}}`).

### D-82 -- `_Strings` classes are replaced by ARB keys

The "no duplicated literal" rule is now satisfied by the ARB catalogue: user-visible strings are
removed from Dart code. Non-user-visible constants (file names, keys, routes) stay in Dart
constants.

### D-83 -- Domain returns codes, presentation translates

`ItemValidator.validate()` returns `Map<String, ItemValidationError>` (enum:
`nameRequired`, `categoryRequired`, `mainPhotoRequired`, `invalidAmount`, `duplicatePropertyKey`, ...).
A presentation helper `ItemValidationErrorL10n.message(AppLocalizations)` maps codes to text.
The domain layer stays free of Flutter and of any language.

### D-84 -- Locale resolution and formatting

- `localeProvider` derives a `Locale?` from `AppSettings.languageCode` (`null` -> system).
- `MaterialApp.router(locale: ..., supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates)`; Flutter falls back to the
  first supported locale (`en`) when the system locale is unsupported (RQ-LNG-001).
- `AppFormatters` (presentation/core): `date(DateTime, Locale)` uses `DateFormat.yMMMd`,
  `money(Money, currencyCode, Locale)` uses `NumberFormat.currency(locale, name: currencyCode)`.
- Non-widget code that needs strings (PDF report, ADR-023) receives an `AppLocalizations` instance
  obtained with `lookupAppLocalizations(locale)`.

### Alternatives considered

| Option | Outcome |
|---|---|
| `easy_localization` / `slang` | Rejected: extra dependency; `gen-l10n` is the Flutter-team standard and type-safe. |
| Keep `_Strings` and add a French copy per file | Rejected: no locale switching, translation scattered. |

---

## Consequences

- **Easier:** adding a language = adding one ARB file; translations are reviewable in one place.
- **Harder:** every widget test must wrap the widget under test with the localization delegates;
  a shared helper `test/helpers/pump_app.dart` provides it.
- **Constrained:** strings must never be concatenated to build sentences; placeholders are used.

---

## Diagram

```mermaid
flowchart TB
    subgraph Build
        A["lib/l10n/app_en.arb (template)"] --> G["flutter gen-l10n"]
        B["lib/l10n/app_fr.arb"] --> G
        G --> C["lib/l10n/generated/app_localizations*.dart"]
    end
    subgraph Runtime
        S["AppSettings.languageCode"] --> L["localeProvider"]
        L --> M["MaterialApp.router(locale)"]
        M --> W["Widgets: AppLocalizations.of(context)"]
        L --> P["PDF report: lookupAppLocalizations(locale)"]
        V["Domain ItemValidator -> error codes"] --> X["ItemValidationErrorL10n"] --> W
    end
    C --> W
    C --> P
```
