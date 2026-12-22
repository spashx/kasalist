# ADR-NFR-001: Product scope baseline

## Status
Accepted

## Context
The AI-assisted review of the first requirements draft found ambiguities, gaps and inconsistencies that had to be closed before implementation started (review session of 2026-03-23, deciders: project stakeholder and AI review). The decisions below establish the cross-domain baseline of version 1.0.

Requirements motivating the decisions: RQ-OBJ-001 to RQ-OBJ-011, RQ-SCR-001 to RQ-SCR-004, RQ-MED-001 to RQ-MED-004, RQ-SEL-001 to RQ-SEL-003, RQ-TAG-001 to RQ-TAG-004, RQ-EXP-001 to RQ-EXP-003, RQ-NFR-001, RQ-DAT-001, RQ-DAT-002, RQ-SEC-001.

Forces:
- RQ-SEC-001 asks for encryption at rest without friction at launch; the insurance justification use case needs confidentiality.
- RQ-OBJ-003 custom properties could be global or per item; tags (RQ-OBJ-002) already cover cross-item categorisation.
- The original draft had no export section, although the stated purpose of the application is insurance justification (RQ-EXP-001, RQ-EXP-002, RQ-EXP-003).
- Windows devices may have USB or built-in cameras, so camera availability (RQ-MED-002) cannot be decided per platform.
- Tag deletion (RQ-TAG-004) can race with item deletion if blocked while the tag is in use.

## Decision

### DEC-NFR-001: Device keystore key for data encryption
- **Statement**: The data layer SHALL use a per-device encryption key, generated automatically and stored in the OS keystore (Android Keystore / Windows DPAPI), for transparent encryption at rest without any authentication screen at launch (RQ-SEC-001).
- **Rationale**: Removes the friction of a password the user could forget or lose while still enforcing encryption at rest; the application-level password option was explicitly rejected by the stakeholder during the requirements review of 2026-03-23.

### DEC-NFR-002: Per-item keys for custom properties
- **Statement**: The item model SHALL apply per-item ownership of custom property keys, never shared nor suggested across items, for custom key/value properties (RQ-OBJ-003).
- **Rationale**: Tags (RQ-OBJ-002) already cover cross-item categorisation; per-item keys keep the data model simple and avoid a global schema management problem.

### DEC-NFR-003: Multi-format export with native sharing
- **Statement**: The application SHALL expose a PDF report export, a ZIP evidence export (PDF plus media) and native OS sharing for delivering the inventory to insurers (RQ-EXP-001, RQ-EXP-002, RQ-EXP-003).
- **Rationale**: Without export the application cannot fulfil its core insurance justification goal; PDF covers the human-readable report, ZIP the full evidence package, and native sharing covers delivery (email, messaging) without coupling the application to a specific service.

### DEC-NFR-004: Runtime camera detection
- **Statement**: The media capture UI SHALL apply runtime camera detection, hiding the "take a photo" option when no camera is detected, for camera availability handling (RQ-MED-002).
- **Rationale**: Windows devices may have cameras; a static Android-only restriction would exclude valid Windows use cases, and runtime detection is more resilient to hardware diversity.

### DEC-NFR-005: Confirmed cascade removal of deleted tags
- **Statement**: The tag deletion flow SHALL apply a silent cascade removal of the tag from every item that references it, after a confirmation showing the number of affected items, for tag deletion (RQ-TAG-004).
- **Rationale**: Blocking deletion while a tag is in use would leave orphaned tags when items are deleted between the check and the action; requiring a replacement tag adds friction; showing the affected count before confirmation gives sufficient awareness.

## Consequences
- DEC-NFR-001: if the device is compromised (rooted or jailbroken) the keystore may be bypassed; this risk is accepted. Data cannot be recovered if the OS keystore is wiped (for example a factory reset). This limitation is later addressed by the encrypted backup of ADR-BCK-001. The "no authentication screen" clause is amended by ADR-SEC-001 (DEC-SEC-001 to DEC-SEC-004): an optional, disabled-by-default lock relying on device authentication.
- DEC-NFR-002: users who want consistent custom properties across items type the key name each time; auto-completion from previously used keys could be added later without changing the data model.
- DEC-NFR-003: a PDF generation library had to be selected in a subsequent ADR (done in ADR-EXP-001); the export must handle large item sets gracefully (pagination, progress indication).
- DEC-NFR-004: camera detection may fail on edge-case hardware; the mitigation is a graceful fallback to the file picker only (implemented by DEC-MED-003).
- DEC-NFR-005: accidental bulk removal is mitigated by the confirmation dialog with the affected item count (implemented by DEC-TAG-006).

| Decision | Risk | Mitigation |
|---|---|---|
| DEC-NFR-001 | Data loss on factory reset | Documented limitation; encrypted backup (ADR-BCK-001) |
| DEC-NFR-002 | Repetitive key entry | Future auto-complete from key history |
| DEC-NFR-003 | PDF library dependency | Library selected in ADR-EXP-001 |
| DEC-NFR-004 | Camera detection errors on edge-case hardware | Graceful fallback to file picker only |
| DEC-NFR-005 | Accidental bulk removal | Confirmation dialog with affected item count |

## Alternatives Considered
- Application-level password for the encryption key (DEC-NFR-001): rejected by the stakeholder during the requirements review of 2026-03-23 (launch friction, risk of a lost password).
- Global custom property keys shared across items (DEC-NFR-002): rejected, global schema management problem; tags already serve cross-item categorisation.
- No export capability (DEC-NFR-003): rejected, the application could not meet its insurance justification goal.
- Static platform restriction of the camera option to Android (DEC-NFR-004): rejected, excludes Windows devices with cameras.
- Blocking tag deletion while the tag is in use, or requiring a replacement tag (DEC-NFR-005): rejected, race with item deletion and unnecessary friction.

## Diagram

Static view: domain entity types of the baseline (as implemented in `lib/domain/`).

```mermaid
classDiagram
    class Item {
        +String id
        +String name
        +String category
        +DateTime acquisitionDate
        +String? serialNumber
        +List~String~ tagIds
        +Map~String,String~ customProperties
        +List~MediaAttachment~ mediaAttachments
    }
    class Tag {
        +String id
        +String name
    }
    class MediaAttachment {
        +String id
        +String itemId
        +MediaType type
        +String fileName
        +bool isMainPhoto
    }
    class MediaType {
        <<enumeration>>
        photo
        document
    }
    class KeystoreService {
        +getOrCreateEncryptionKey() Future~String~
    }
    class AppDatabase
    class PdfExportService {
        <<interface>>
    }
    class ZipExportService {
        <<interface>>
    }
    class ShareService {
        <<interface>>
    }
    Item "1" *-- "0..*" MediaAttachment : owns
    Item "0..*" --> "0..*" Tag : tagged with
    MediaAttachment --> MediaType
    AppDatabase ..> KeystoreService : key from
    PdfExportService ..> Item : reports
    ZipExportService ..> Item : archives
```

Dynamic view: tag deletion cascade after confirmation (DEC-NFR-005), with the encrypted store keyed by the device key (DEC-NFR-001).

```mermaid
sequenceDiagram
    actor U as User
    participant S as TagManagementScreen
    participant R as TagRepository
    participant DB as AppDatabase
    U->>S: Delete tag
    S->>R: getItemCountForTag(tagId)
    R-->>S: affected item count
    S->>U: Confirmation dialog with count
    alt User confirms
        U->>S: Confirm
        S->>R: deleteTag(tagId)
        R->>DB: DELETE tag (item_tags rows removed by ON DELETE CASCADE)
        DB-->>R: done
    else User cancels
        U->>S: Cancel
    end
```

Legacy: ADR-001 (D-01..D-05)
