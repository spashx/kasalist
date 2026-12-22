# ADR-DAT-002: Repository layer structure

## Status
Accepted

## Context
ADR-DAT-001 established Drift as the ORM, and the repository interfaces are defined in the domain layer (DEC-NFR-009). Before any screen could persist or retrieve items, the concrete data-layer implementations of those interfaces had to be built. Three concerns had to be addressed:

1. DAO layer: how Drift query objects map to the repository operations.
2. Mapper layer: how generated Drift row types convert to and from pure domain entities without leaking Drift into the domain.
3. Mandatory-field enforcement (RQ-OBJ-004): where the rule "mandatory item properties cannot be removed during create or edit" lives.

Requirements motivating the decisions: RQ-OBJ-001, RQ-OBJ-002, RQ-OBJ-003, RQ-OBJ-004, RQ-OBJ-010, RQ-TAG-002, RQ-TAG-003, RQ-TAG-004.

Implemented and verified on 2026-03-25 (3 DAOs, 3 mappers, 3 repository implementations, `ItemValidator`, Riverpod providers; 41 tests passing at that date).

## Decision

### DEC-DAT-005: Per-aggregate Drift DAOs
- **Statement**: The data layer SHALL use one `@DriftAccessor` DAO per aggregate responsibility (`ItemsDao` for items, tag links and custom properties; `TagsDao` for tags and item counts; `MediaDao` for media references) for scoped, testable query access (RQ-OBJ-001).
- **Rationale**: Each DAO stays small, focused and independently testable; there is no cross-DAO coupling at SQL level while a repository can still compose several DAOs inside one transaction; single-responsibility principle of the project rules.

### DEC-DAT-006: Row-suffixed Drift data class names
- **Statement**: The Drift tables whose generated class would collide with a domain entity SHALL use `@DataClassName` with a `Row` suffix (`ItemRow`, `TagRow`, `MediaAttachmentRow`) for collision-free coexistence of row types and entities (RQ-OBJ-001).
- **Rationale**: Without the annotation, a file that imports both generated types and domain entities (for example a mapper) does not compile; the `Row` suffix consistently signals a persistence type.

### DEC-DAT-007: Static mapper classes at layer boundary
- **Statement**: The data layer SHALL use `abstract final` mapper classes with static pure functions (`ItemMapper`, `TagMapper`, `MediaAttachmentMapper`) for every conversion between Drift rows or companions and domain entities (RQ-OBJ-001).
- **Rationale**: Pure functions without side effects are easy to unit-test; one class per entity means a column rename touches one file; `abstract final class` with no constructor signals a namespace of static methods.

### DEC-DAT-008: Domain validator for mandatory fields
- **Statement**: The domain layer SHALL expose a pure-Dart `ItemValidator` with `ItemMandatoryFields` in `lib/domain/validation/` as the single source of mandatory-field rules for save gating and delete-control suppression (RQ-OBJ-004).
- **Rationale**: Validation in the domain is unit-testable without Flutter or Drift; one source of truth prevents divergence between UI suppression logic and persistence validation; returning a field-keyed map matches Flutter form validation.

## Consequences
- DEC-DAT-005: `AppDatabase` lists the DAOs in `@DriftDatabase(daos: [...])`; `ItemRepositoryImpl` receives the `AppDatabase` (not single DAOs) to open transactions spanning several DAO operations; operations spanning DAOs always run inside `transaction()`. Amended by DEC-DAT-013 (ADR-DAT-004): a fourth DAO, `SettingsDao`, serves the settings store (`daos: [ItemsDao, TagsDao, MediaDao, SettingsDao]`).
- DEC-DAT-006: all mapper and DAO files use the `*Row` classes; the annotation is permanent (a rename needs a coordinated update and a `build_runner` run). The later settings table follows the same rule (`AppSettingRow`).
- DEC-DAT-007: mappers live in `lib/data/mappers/`; domain entities never import Drift; timestamps are stored and restored as UTC milliseconds.
- DEC-DAT-008: the item form (RQ-OBJ-005, RQ-OBJ-009) must consult `ItemValidator` before allowing save and before showing delete controls; a new mandatory field needs one change in `ItemMandatoryFields`. Amended by DEC-LNG-003 (ADR-LNG-001): `validate()` now returns `Map<String, ItemValidationError>` codes, translated by the presentation layer, instead of English messages.

| Decision | Risk | Mitigation |
|---|---|---|
| DEC-DAT-005 | `saveItem` spans several DAOs | Multi-DAO operations always inside a transaction |
| DEC-DAT-006 | Code generation must be re-run after a table rename | Part of the standard `build_runner` cycle |
| DEC-DAT-007 | Time-zone assumptions baked into mappers | UTC milliseconds, documented in mapper code |
| DEC-DAT-008 | Validator may diverge from UI expectations | UI always calls the validator; no duplicated rule |

## Alternatives Considered
- One DAO for all tables: not recorded as evaluated in legacy documents; the per-aggregate split was chosen for single responsibility.
- Leaving generated row class names unannotated: rejected, compile error when rows and entities meet in a file.
- Validation in the presentation layer: rejected implicitly by the single-source-of-truth rationale (divergence risk, not testable without Flutter).

## Diagram

Static view: repository, DAO and mapper types (`lib/domain/`, `lib/data/`).

```mermaid
classDiagram
    class ItemRepository {
        <<interface>>
        +watchItems() Stream
        +getItemById(id) Future
        +saveItem(item) Future
        +deleteItems(ids) Future
    }
    class TagRepository {
        <<interface>>
        +watchTags() Stream
        +getItemCountForTag(tagId) Future
        +saveTag(tag) Future
        +deleteTag(tagId) Future
    }
    class MediaRepository {
        <<interface>>
        +getAttachmentsForItem(itemId) Future
        +saveAttachment(attachment) Future
    }
    class ItemRepositoryImpl
    class TagRepositoryImpl
    class MediaRepositoryImpl
    class ItemsDao
    class TagsDao
    class MediaDao
    class ItemMapper
    class TagMapper
    class MediaAttachmentMapper
    class ItemValidator {
        +validate(item)$ Map
        +isValid(item)$ bool
    }
    class ItemMandatoryFields {
        +isMandatory(fieldKey)$ bool
    }
    ItemRepositoryImpl ..|> ItemRepository
    TagRepositoryImpl ..|> TagRepository
    MediaRepositoryImpl ..|> MediaRepository
    ItemRepositoryImpl --> ItemsDao
    ItemRepositoryImpl --> MediaDao
    ItemRepositoryImpl --> ItemMapper
    ItemRepositoryImpl --> MediaAttachmentMapper
    TagRepositoryImpl --> TagsDao
    TagRepositoryImpl --> TagMapper
    MediaRepositoryImpl --> MediaDao
    MediaRepositoryImpl --> MediaAttachmentMapper
    ItemValidator --> ItemMandatoryFields
```

Dynamic view: saving an item through the repository inside one transaction (DEC-DAT-005, DEC-DAT-007).

```mermaid
sequenceDiagram
    participant C as Caller
    participant R as ItemRepositoryImpl
    participant DB as AppDatabase
    participant M as ItemMapper
    participant ID as ItemsDao
    participant MD as MediaDao
    C->>R: saveItem(item)
    R->>DB: transaction()
    R->>M: toCompanion(item)
    M-->>R: ItemsCompanion
    R->>ID: upsertItem(companion)
    R->>ID: replacePropertiesForItem(itemId, properties)
    R->>ID: replaceTagsForItem(itemId, tagIds)
    R->>MD: replaceAttachmentsForItem(itemId, companions)
    DB-->>R: committed
    R-->>C: done
```

Legacy: ADR-004 (D-16..D-19)
