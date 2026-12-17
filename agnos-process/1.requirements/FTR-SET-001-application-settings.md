# FTR-SET-001: Application settings

## Overview
User-editable preferences of the application: a settings screen reached from the main screen (RQ-SET-001),
the definition of the interface language, the default currency and the owner information printed in reports
(RQ-SET-002), and the persistence of every setting in the encrypted database (RQ-SET-003).
Legacy: top-level-requirements-ai-reviewed.md v3.0 sections 4.1, 4.2; features-v2.md FEAT-01, FEAT-03; top-level-requirements-ai-reviewed-implementation-status.md "v2.0 status".

## Stakeholders
- **Owner**: Project stakeholder
- **Consumers**: Application user; FTR-LNG-001 (language setting); FTR-EXP-001 (owner information in the PDF report); FTR-DOS-001 (owner first name in the dossier greeting); FTR-BCK-001 (settings included in the backup)

---

## Functional Requirements

### RQ-SET-001: Settings screen access
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL provide a settings screen reachable from the main screen.
- **Rationale**: Gives the user one place to change the preferences defined by RQ-SET-002.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the main screen is displayed
  - When the user opens the settings entry of the main screen
  - Then the settings screen is displayed
- **Dependencies**: ADR-SCR-002 (DEC-SCR-004, DEC-SCR-006), RQ-DSN-001, ADR-DSN-001

### RQ-SET-002: User preference editing
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The settings screen SHALL allow the user to define the application language (system default, French, English; see RQ-LNG-001), the default currency (EUR, USD, GBP, CHF, CAD; default EUR), and the owner information printed in reports: full name, postal address, insurer name and insurance policy number, all optional free text with no length limit (surrounding blanks removed, blank text stored as not provided, postal address field showing up to 4 lines).
- **Rationale**: Lets the user adapt language, currency and report identity to their household and insurer.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the settings screen is displayed
  - When the user selects the language "French"
  - Then the application language setting is French
  - Given no currency has ever been chosen
  - When the settings screen is displayed
  - Then the default currency is EUR and the choices are EUR, USD, GBP, CHF and CAD
  - Given the settings screen is displayed
  - When the user leaves the full name, postal address, insurer name and policy number empty
  - Then the settings are accepted without error
  - Given the settings screen is displayed
  - When the user enters a full name, a postal address, an insurer name and a policy number
  - Then these four values are stored as the owner information used by the reports
  - Given the user enters only spaces as insurer name
  - When the settings are saved
  - Then the insurer name is stored as not provided
- **Dependencies**: RQ-SET-001, RQ-SET-003, RQ-LNG-001, ADR-NFR-004 (DEC-NFR-017), ADR-DAT-004 (DEC-DAT-013), ADR-LNG-001, ADR-SEC-001, ADR-EXP-003

### RQ-SET-003: Encrypted settings persistence
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL persist every user setting in the encrypted database.
- **Rationale**: Keeps the settings protected like the inventory data and preserved across restarts.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the user has changed a setting
  - When the application is restarted
  - Then the setting has the value chosen before the restart
  - Given the user has changed a setting
  - When the storage of the setting is inspected
  - Then the setting is stored in the encrypted database and in no other store
- **Dependencies**: RQ-DAT-002, ADR-DAT-004 (DEC-DAT-010, DEC-DAT-013)

### RQ-SET-004: Currency change without conversion
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user changes the default currency, the application SHALL display every stored amount in the new currency without converting its numeric value.
- **Rationale**: A single inventory currency is a label, not an exchange operation (coded in lib/domain/value_objects/money.dart and lib/presentation/settings/settings_controller.dart, RQ-MIG-008 rule 3).
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an item valued 100 with the currency EUR
  - When the user changes the currency to USD
  - Then the item value is displayed as 100 in USD
- **Dependencies**: RQ-SET-002, RQ-OBJ-019, RQ-MIG-008, ADR-NFR-004

---

## Non-Functional Requirements

None
