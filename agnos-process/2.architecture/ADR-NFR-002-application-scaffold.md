# ADR-NFR-002: Application scaffold

## Status
Accepted

## Context
RQ-NFR-001 mandates that the system be implemented in Flutter, targeting Windows and Android as primary platforms. Before any code was written, the foundational choices had to be locked down to keep the codebase consistent, maintainable and testable:

- Flutter SDK version and channel
- state management solution and dependency injection approach
- navigation and routing strategy
- layered architecture pattern
- minimum OS versions
- application identity (name, package identifier)

All decisions were validated with the project stakeholder on 2026-03-23 and recorded to prevent drift during implementation. The scaffold was implemented and verified on 2026-03-25 (application confirmed running on Windows and Android).

Requirements motivating the decisions: RQ-NFR-001. The layered structure mirrors the baseline architecture of ADR-NFR-001.

## Decision

### DEC-NFR-006: Flutter stable channel SDK
- **Statement**: The project SHALL use the Flutter stable channel at its latest 3.x release for building the Windows and Android application (RQ-NFR-001).
- **Rationale**: The stable channel avoids breaking changes between minor updates during active development; Flutter 3.x introduced first-class Windows support required by RQ-NFR-001; a `>=3.0.0` environment constraint prevents accidental use of a 2.x SDK.

### DEC-NFR-007: Riverpod provider graph
- **Statement**: The application SHALL use Riverpod (`flutter_riverpod`, `riverpod_annotation`, `riverpod_generator`) as the single mechanism for reactive state management and dependency injection across all layers (RQ-NFR-001).
- **Rationale**: Riverpod removes the `BuildContext` dependency of Provider, so it is usable in the domain and data layers; code-generated `@riverpod` providers reduce boilerplate and enforce consistent patterns; one mechanism has a smaller conceptual surface than a service locator (`get_it`) plus a state manager.

### DEC-NFR-008: go_router declarative routing
- **Statement**: The presentation SHALL use go_router with all routes declared in a single router file and named route constants in an `AppRoutes` class for declarative, URL-based navigation (RQ-NFR-001).
- **Rationale**: go_router is maintained by the Flutter team (lower third-party risk); a declarative configuration gives an explicit, inspectable navigation graph; deep-linking readiness comes at no extra cost, which may serve a future share-target integration (RQ-EXP-003).

### DEC-NFR-009: Three-layer clean architecture
- **Statement**: The codebase SHALL apply a three-layer structure (`lib/presentation/`, `lib/domain/`, `lib/data/`) with cross-cutting concerns in `lib/core/`, where presentation and data depend on the domain only, for testability and separation of concerns (RQ-NFR-001).
- **Rationale**: The domain layer can be unit-tested without Flutter widgets or a database; the structure mirrors the baseline architecture of ADR-NFR-001 and allows parallel development across layers.

### DEC-NFR-010: Android 8.0, Windows 10 minimum targets
- **Statement**: The build configuration SHALL use Android minimum SDK 26 (Android 8.0) and Windows 10 (build 1903 or later) as minimum OS targets for platform support (RQ-NFR-001).
- **Rationale**: API 26 covers about 95 % of active Android devices as of 2026-Q1; Android Keystore symmetric key generation needed by DEC-NFR-001 is supported from API 23, and API 26 gives headroom; Windows 10 is the minimum supported by Flutter desktop.

### DEC-NFR-011: com.spashx.flutins application identifier
- **Statement**: The application SHALL use the name "Flutins" and the identifier `com.spashx.flutins` (Android application ID, package identifier; Windows app name `flutins`) for its OS-level identity (RQ-NFR-001).
- **Rationale**: The identifier was confirmed by the stakeholder on 2026-03-23 (corrected from `com.spash.flutins`); one identifier across platforms avoids OS-level collisions.

## Consequences
- DEC-NFR-006: the CI pipeline must pin its own Flutter SDK version to avoid unexpected breakage on update. The SDK constraint is now pinned in `pubspec.yaml` (`sdk: ^3.11.3`).
- DEC-NFR-007: `build_runner` is a dev dependency; annotated provider files are regenerated after changes; developers must distinguish `@riverpod` (auto-dispose) from `@Riverpod(keepAlive: true)` (repository singletons).
- DEC-NFR-008: every route path is an `AppRoutes` constant; shell routes are reserved for persistent navigation elements. Deviation from the decision text: the router lives in `lib/core/router/router.dart` with `lib/core/router/app_routes.dart`, not under the presentation layer. The route map itself is redefined by DEC-SCR-004 (ADR-SCR-002).
- DEC-NFR-009: Data and Presentation never import each other; repository interfaces are in the domain, implementations in the data layer; a lint rule or CI check should verify the import direction (not recorded as implemented in legacy documents).
- DEC-NFR-010: `android/app/build.gradle.kts` sets `minSdk = 26`; no Android API below 26 may be used without a capability check.
- DEC-NFR-011: the identifier is the OS-level anchor of the database and the keystore entries; it must not change after the first install without a migration strategy.

| Decision | Risk | Mitigation |
|---|---|---|
| DEC-NFR-006 | SDK update breaks build | Pin SDK version in CI; test before upgrading |
| DEC-NFR-007 | Code-generation overhead | Run `build_runner` in watch mode during development |
| DEC-NFR-008 | Route refactor cost if deep-link shape changes | Centralised route constants in `AppRoutes` |
| DEC-NFR-009 | Over-engineering for a small team | Thin layers; no abstraction until needed |
| DEC-NFR-010 | Excludes older devices | Accepted; under 5 % of the target market |
| DEC-NFR-011 | Cannot rename after install | Treated as immutable after first release |

## Alternatives Considered
- Provider (DEC-NFR-007): rejected, depends on `BuildContext`, unusable in the domain and data layers.
- A service locator such as `get_it` combined with a separate state manager (DEC-NFR-007): rejected, two mechanisms instead of one.
- No further alternatives for the SDK channel, router, layering, OS targets or identity are recorded in legacy documents.

## Diagram

Static view: layers and the main component types of the scaffold (names as in `lib/`).

```mermaid
classDiagram
    namespace presentation {
        class FlutinsApp
        class HomeScreen
    }
    namespace core {
        class AppRoutes
        class appRouter
    }
    namespace domain {
        class Item
        class ItemRepository {
            <<interface>>
        }
    }
    namespace data {
        class ItemRepositoryImpl
        class AppDatabase
        class KeystoreService
    }
    FlutinsApp --> appRouter : routerConfig
    appRouter --> AppRoutes : paths
    appRouter --> HomeScreen : builds
    HomeScreen ..> ItemRepository : via Riverpod provider
    ItemRepositoryImpl ..|> ItemRepository
    ItemRepositoryImpl --> AppDatabase
    ItemRepository ..> Item
    AppDatabase ..> KeystoreService : encryption key
```

Dynamic view: application start-up through the Riverpod `ProviderScope` and go_router (`lib/main.dart`).

```mermaid
sequenceDiagram
    participant M as main()
    participant B as WidgetsFlutterBinding
    participant PS as ProviderScope
    participant A as FlutinsApp
    participant R as appRouter
    participant H as HomeScreen
    M->>B: ensureInitialized()
    M->>PS: runApp(ProviderScope(overrides, child: FlutinsApp))
    PS->>A: build(context, ref)
    A->>R: MaterialApp.router(routerConfig: appRouter)
    R->>H: build route AppRoutes.home
    H->>PS: ref.watch(providers)
    PS-->>H: state from data layer
```

Legacy: ADR-002 (D-06..D-11)
