# ADR-LNG-001: Interface localisation

## Status
Accepted

## Context
Motivating requirements: RQ-LNG-001 (complete French and English user interface), RQ-LNG-002 (locale-aware dates
and amounts), RQ-SET-002 (user language override). UI-affecting: every visible text follows the design system of
ADR-NFR-003 and DEC-DOS-004 (typography, components); this ADR only decides where texts come from. Design system since PLAN-MIG-005: ADR-DSN-001 (FTR-DSN-001, RQ-DSN-001), which takes its global values from DEC-DOS-004.

v1.0 hard-coded about 200 English strings in private `_Strings` classes spread over 20 files (DEC-ABT-004 is one
of them), plus English validation messages inside the domain layer (`ItemValidator`, DEC-DAT-008). Dates were
rendered as ISO `yyyy-MM-dd`.

## Decision

### DEC-LNG-001: Flutter gen-l10n ARB catalogue
- **Statement**: The application SHALL use Flutter `gen-l10n` with the ARB files `lib/l10n/app_en.arb` (template) and `lib/l10n/app_fr.arb`, generating the committed class `AppLocalizations` into `lib/l10n/generated`, for all user-visible texts.
- **Rationale**: `gen-l10n` is the Flutter-team standard and type-safe; dependencies are `flutter_localizations` (SDK) and `intl` (pinned by the SDK). Generated files are committed, as the `*.g.dart` files, so the project builds without a generation step. Keys follow `<screen><Element>` in lowerCamelCase; counts use ICU plurals.

### DEC-LNG-002: ARB key string externalisation
- **Statement**: The presentation layer SHALL use ARB keys in place of private `_Strings` classes for every user-visible literal, keeping non-visible constants (file names, keys, routes) in Dart constants.
- **Rationale**: The "no duplicated literal" rule is then satisfied by the ARB catalogue; translations are in one place.

### DEC-LNG-003: Presentation-side error code translation
- **Statement**: The domain validator SHALL expose `ItemValidationError` codes (`Map<String, ItemValidationError>`), translated by the presentation extension `ItemValidationErrorL10n`, for validation messages.
- **Rationale**: The domain layer stays free of Flutter and of any language.

### DEC-LNG-004: Settings-driven locale resolution
- **Statement**: The application SHALL apply a `localeProvider` derived from `AppSettings.languageCode` (`null` = system) to `MaterialApp.router`, with `AppFormatters` (`DateFormat.yMMMd`, `NumberFormat.currency`), for locale selection and formatting (RQ-LNG-002).
- **Rationale**: Flutter falls back to the first supported locale (`en`) when the system locale is unsupported (RQ-LNG-001); formatting follows the active locale.

## Consequences
- Easier: adding a language means adding one ARB file; translations are reviewable in one place.
- Harder: every widget test must wrap the widget under test with the localization delegates; the helper
  `test/helpers/pump_app.dart` provides it.
- Constrained: strings must never be concatenated to build sentences; placeholders are used.
- As implemented: the PDF report does not receive an `AppLocalizations` instance; the presentation function
  `buildReportTexts(AppLocalizations)` produces a pure-Dart `ReportTexts` carried by the report request
  (DEC-EXP-014). DEC-ABT-004 is superseded by DEC-LNG-002.

## Alternatives Considered
- `easy_localization` or `slang`: rejected, extra dependency; `gen-l10n` is the Flutter-team standard and type-safe.
- Keep `_Strings` and add a French copy per file: rejected, no locale switching, translations scattered.

## Diagram

```mermaid
classDiagram
    class AppLocalizations {
        <<generated>>
        +supportedLocales$ List~Locale~
        +localizationsDelegates$ List
        +of(BuildContext context)$ AppLocalizations
    }
    class AppSettings {
        +String? languageCode
        +String currencyCode
    }
    class localeProvider {
        <<Provider>>
        +Locale? value
    }
    class AppFormatters {
        +String localeName
        +String currencyCode
        +date(DateTime value) String
        +money(Money value) String
    }
    class ItemValidator {
        +validate(Item item)$ Map~String,ItemValidationError~
    }
    class ItemValidationError {
        <<enumeration>>
        nameRequired
        categoryRequired
        mainPhotoRequired
        invalidAmount
        propertyKeyRequired
        duplicatePropertyKey
    }
    class ItemValidationErrorL10n {
        <<extension>>
        +message(AppLocalizations l10n) String
    }
    localeProvider --> AppSettings : reads
    ItemValidator --> ItemValidationError : returns
    ItemValidationErrorL10n --> ItemValidationError : extends
    ItemValidationErrorL10n --> AppLocalizations : uses
```

```mermaid
sequenceDiagram
    participant S as SettingsScreen
    participant R as SettingsRepository
    participant P as localeProvider
    participant A as MaterialApp.router
    participant W as Widgets
    S->>R: save(languageCode = "fr")
    R-->>P: appSettingsProvider emits
    P-->>A: Locale("fr")
    A->>A: resolve against AppLocalizations.supportedLocales
    A-->>W: rebuild
    W->>W: AppLocalizations.of(context).homeSearchHint
```

Legacy: ADR-018 (D-81..D-84)
