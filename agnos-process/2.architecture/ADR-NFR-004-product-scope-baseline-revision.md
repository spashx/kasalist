# ADR-NFR-004: Product scope baseline revision

## Status
Accepted

## Context
Version 2.0 of the requirements was derived from a functional audit of v1.0 (legacy documents
`functional-analysis-v1.fr.md`, `features-v2.md`, `top-level-requirements-ai-reviewed.md` section 4). As
ADR-NFR-001 did for v1.0, several requirements left room for interpretation that had to be closed before design:
1. What "value" of an item is totalled (RQ-SCR-006, RQ-EXP-007) and how money is represented (RQ-OBJ-019).
2. Whether each item may carry its own currency (RQ-SET-002).
3. Where items lacking the sorted property go (RQ-SCR-002 amendment).
4. What a duplicate copies, in particular media files (RQ-OBJ-017).
5. How a document is opened on each platform (RQ-DET-003, RQ-SEC-004).
6. Two engineering rules of the project rules file (`.github/copilot-instructions.md` at the time) could not be
   applied literally (model header, error-recovery thresholds).

Other requirements in scope of this baseline: RQ-OBJ-001 (amended data model).

Three v1.0 defects were confirmed by reading third-party sources and recorded so that later decisions can rely on
them:

| Defect | Evidence |
|---|---|
| ZIP "Save as" always fails on Android | `file_picker 8.3.7` `saveFile()` throws `ArgumentError` on Android/iOS when `bytes` is null; `SaveLocationServiceImpl` never passed bytes. Fixed by DEC-SCR-008. |
| Sort control unreachable | `ItemListNotifier.setSort()` had no caller; the sort was reset on every stream emission. Fixed by DEC-SCR-006. |
| Media files never deleted | No `File.delete` call existed in `lib/`. Fixed by DEC-MED-010. |

RQ-SET-004 (currency change without conversion), written from the code by PLAN-MIG-002 (RQ-MIG-008), states the requirement behind the single inventory currency decided here.

## Decision

### DEC-NFR-016: Integer minor-unit money value object
- **Statement**: The domain layer SHALL use a `Money` value object holding an integer number of minor units (cents), parsed from input with `,` or `.` as decimal separator, at most 2 decimals and no sign, for every monetary amount.
- **Rationale**: Avoids floating-point rounding in totals; integer columns are trivially sortable in SQLite.

### DEC-NFR-017: Single inventory-wide currency setting
- **Statement**: The application SHALL apply one inventory-wide currency setting (default EUR), with amounts carrying no currency code and a change of setting relabelling without converting, for all displayed amounts.
- **Rationale**: Totals stay meaningful without exchange rates; matches the typical single-household use.

### DEC-NFR-018: Replacement-first item value fallback
- **Statement**: The domain layer SHALL apply the rule "replacement value ?? purchase price ?? 0" as item value for totals (RQ-SCR-006) and the report (RQ-EXP-007).
- **Rationale**: The insurer reimburses the replacement value when known; purchase price is the documented fallback. Implemented as `Item.value` in `lib/domain/entities/item.dart`.

### DEC-NFR-019: Missing-values-last sort ordering
- **Statement**: The sort comparator SHALL apply a missing-values-last ordering, whatever the direction, with ties broken by name ascending, for every sortable field.
- **Rationale**: Prevents empty values from flooding the top of a descending list. Implemented as `SortOption.compare` (ties then broken by id for a stable order).

### DEC-NFR-020: Full media copy for duplicates
- **Statement**: The duplicate operation SHALL apply a full copy of every media file, re-encrypted under the new item's folder, and a reset of the serial number for item duplication (RQ-OBJ-017).
- **Rationale**: A serial number identifies one physical object; photos are usually still relevant for a twin object. Implemented in `DuplicateItemUseCase`.

### DEC-NFR-021: Platform-specific document opener
- **Statement**: The document opener SHALL use the `open_filex` plugin on Android and `explorer.exe <path>` through `dart:io` `Process.start` on Windows, on a decrypted temporary copy (RQ-SEC-004), for opening documents (RQ-DET-003).
- **Rationale**: `open_filex` supports Android/iOS only; the Windows shell association is reached reliably through Explorer with no new dependency.

### DEC-NFR-022: Neutral generator file header
- **Statement**: The v2.0 artifacts SHALL use the neutral header `Generated with Claude Code` in place of the exact model name and version for generated-file identification.
- **Rationale**: The AI tool used for v2.0 was not allowed to write model identifiers into repository artifacts; the exact model was reported outside the repository and pre-existing headers were left untouched.

### DEC-NFR-023: Three-failure error recovery threshold
- **Statement**: The development process SHALL apply one targeted fix per failure, at most one second different root-cause analysis, and a stop with report after the third failure on the same check, for error recovery.
- **Rationale**: The rules file contained two conflicting thresholds ("one attempt then stop" and "after 3 failures stop"); the stricter wording was kept for guessing, the explicit threshold for stopping.

### DEC-NFR-024: Explicit out-of-scope capability list
- **Statement**: The v2.0 baseline SHALL apply an explicit out-of-scope list (no cloud sync, no undo, no custom-property sort, no notifications, no multi-currency) for bounding the release.
- **Rationale**: Keeps v2.0 finite and testable.

### DEC-NFR-025: Status file traceability baseline
- **Statement**: The project SHALL apply version `2.0.0+2`, requirement status tracking in `top-level-requirements-ai-reviewed-implementation-status.md` (Appendix B) and task planning in `agnos-process/3.plan/` for release traceability.
- **Rationale**: Mirrored the v1.0 process and added the explicit plan layer requested by the stakeholder.

## Consequences
- Easier: totals, sorting and the report share one definition of value (DEC-NFR-018) and one integer
  representation (DEC-NFR-016); no currency conversion logic is needed (DEC-NFR-017).
- Harder: a user who owns assets bought in several currencies must convert them manually.
- Constrained: later v2.0 decisions (ADR-DAT-004 to ADR-EXP-003) build on this baseline.
- Process decisions superseded by the AGNOS process (FTR-MIG-001): DEC-NFR-022 (model header), DEC-NFR-023
  (error-recovery protocol) and DEC-NFR-025 (traceability and plan location) are replaced by the AGNOS rules
  (artifact IDs, traceability comments, error recovery protocol, `agnos-process/3.plan/` PLAN/TASK files). They
  are kept here as historical decisions. The application version has since moved to `3.0.0+3` (`pubspec.yaml`).
- Session YOL (PLAN-NFR-008): REQUIREMENT-STATUS.md removed as redundant with AGNOS traceability; requirement
  coverage is computed on demand with the agnos-perf-center skill.

## Alternatives Considered
- Floating-point amounts: rejected, rounding errors in totals (DEC-NFR-016).
- Per-item currency: rejected, totals would require exchange rates (DEC-NFR-017).
- Purchase price as item value: rejected, the insurer reimburses the replacement value when known (DEC-NFR-018).
- Duplicate without media: not recorded in legacy documents beyond the rationale of DEC-NFR-020.

## Diagram

```mermaid
classDiagram
    class Money {
        +int minorUnits
        +Money zero$
        +tryParse(String input)$ Money
        +compareTo(Money other) int
    }
    class Item {
        +String? serialNumber
        +Money? purchasePrice
        +Money? replacementValue
        +Money value
    }
    class AppSettings {
        +String currencyCode
    }
    class SortOption {
        +ItemSortField field
        +SortDirection direction
        +compare(Item a, Item b) int
    }
    class DuplicateItemUseCase {
        +call(Item original, String copyName) Future~Item~
    }
    class DocumentOpener {
        <<interface>>
        +open(String filePath) Future~void~
    }
    class DocumentOpenerImpl
    Item --> Money : amounts
    SortOption ..> Item : orders
    DuplicateItemUseCase ..> Item : copies
    DocumentOpenerImpl ..|> DocumentOpener
    AppSettings ..> Money : labels currency
```

```mermaid
sequenceDiagram
    participant U as User
    participant D as DuplicateItemUseCase
    participant MS as MediaStore
    participant R as ItemRepository
    U->>D: duplicate(original, copyName)
    loop each media attachment
        D->>MS: duplicate(storageKey, targetItemId)
        MS-->>D: new storage key (re-encrypted copy)
    end
    D->>D: copy item, serialNumber = null
    D->>R: saveItem(copy)
    R-->>U: duplicated item
```

```mermaid
flowchart LR
    A["v1.0 functional audit"] --> B["v2.0 features"]
    B --> C["v2.0 requirements and amendments"]
    C --> D["ADR-NFR-004 baseline"]
    D --> E["ADR-DAT-004 .. ADR-EXP-003"]
```

Legacy: ADR-016 (D-66..D-75); defects ISS-004, ISS-005, ISS-006
