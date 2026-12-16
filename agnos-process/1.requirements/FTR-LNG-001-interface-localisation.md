# FTR-LNG-001: Interface localisation

## Overview
French and English user interface with a fallback on the operating system language (RQ-LNG-001), and
formatting of dates and monetary amounts according to the active language (RQ-LNG-002). The language is
chosen in the settings (RQ-SET-002).
Legacy: top-level-requirements-ai-reviewed.md v3.0 section 4.2; features-v2.md FEAT-02; functional-analysis-v1.fr.md section 3 item 10; top-level-requirements-ai-reviewed-implementation-status.md "v2.0 status".

## Stakeholders
- **Owner**: Project stakeholder
- **Consumers**: Application user; every screen of the application; FTR-EXP-001 (localized PDF report)

---

## Functional Requirements

### RQ-LNG-001: User interface translation
- **Category**: Functional
- **EARS Type**: Complex
- **Statement**: The application SHALL provide its entire user interface in French and in English; WHILE the language setting is "system default", the application SHALL use the operating system language when it is French or English, and English otherwise.
- **Rationale**: The target users are mainly French-speaking, while v1.0 offered an English-only interface.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the language setting is "French"
  - When any screen is displayed
  - Then every user interface text is in French
  - Given the language setting is "English"
  - When any screen is displayed
  - Then every user interface text is in English
  - Given the language setting is "system default" and the operating system language is French
  - When the application starts
  - Then the user interface is in French
  - Given the language setting is "system default" and the operating system language is neither French nor English
  - When the application starts
  - Then the user interface is in English
- **Dependencies**: RQ-SET-002, ADR-LNG-001 (DEC-LNG-001, DEC-LNG-002, DEC-LNG-003, DEC-LNG-004)

### RQ-LNG-002: Locale-aware value formatting
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL format dates and monetary amounts according to the active language.
- **Rationale**: v1.0 displayed ISO dates whatever the user's language.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the active language is French
  - When a date or a monetary amount is displayed
  - Then it is formatted with the French conventions
  - Given the active language is English
  - When a date or a monetary amount is displayed
  - Then it is formatted with the English conventions
- **Dependencies**: RQ-LNG-001, RQ-SET-002, ADR-LNG-001 (DEC-LNG-004)

---

## Non-Functional Requirements

None
