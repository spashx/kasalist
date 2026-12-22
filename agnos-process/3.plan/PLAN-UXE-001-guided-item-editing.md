# PLAN-UXE-001: Guided item editing

## Overview
UX proposals 1 and 2 of session UXE: enter the edit screen by double-tapping a section of the detail view, at
that section, and explain the incomplete indicator (four criteria, count x/4, panel with a Complete action).
Delivery delegated to the agent by the stakeholder ("continue en autonomie", project-rules.md "Delegated delivery").

## References
- **Requirements**: RQ-OBJ-021, RQ-OBJ-023, RQ-OBJ-024, RQ-DET-008, RQ-SCR-013, RQ-INV-003, RQ-DSN-001
- **ADRs**: ADR-OBJ-004, ADR-DET-003, ADR-DSN-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-UXE-001: Extend item completeness rule
- **Tier**: M
- **Status**: Done
- **Description**: Add the proof document and declared value criteria to `incompleteFieldsOf` and expose the met count (DEC-OBJ-015).
- **Requirement refs**: RQ-OBJ-023, RQ-OBJ-021, RQ-SCR-013, RQ-INV-003
- **ADR refs**: ADR-OBJ-004
- **Acceptance Criteria**:
  - Given item A with a category, a main photo, an invoice document and a purchase price
  - When its completeness is assessed
  - Then no criterion is missing and 4 criteria are met
  - Given item B with a category, a main photo, a warranty document and no amount
  - When its completeness is assessed
  - Then proof document and declared value are missing and 2 criteria are met
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: flutter test test/domain/validation/item_completeness_test.dart: 5 passed, 0 skipped (A complete 4/4; B missing proofDocument+declaredValue, 2/4). Tests adapted to the new rule (expected behaviour change, DEC-OBJ-015): room_inventory_session_test, inventory_filter_test (incomplete OR warranty now A,B,C,D), home_screen_test, incomplete_badge_test.
- **Assumptions**: DoR approval by delegated delivery ("continue en autonomie", project-rules.md). Incomplete filter and room summary follow the four-criterion rule (stakeholder answer "Oui, partout"); criteria order category, mainPhoto, proofDocument, declaredValue.

### TASK-UXE-002: Add section target to edit route
- **Tier**: M
- **Status**: Done
- **Description**: Add the optional `section` query parameter to the edit route and scroll `ItemFormScreen` to that section once loaded (DEC-DET-010).
- **Requirement refs**: RQ-DET-008, RQ-OBJ-024
- **ADR refs**: ADR-DET-003
- **Acceptance Criteria**:
  - Given an item with all sections
  - When the route `/item/<id>/edit?section=notes` is opened
  - Then the notes section is visible in the edit screen
  - And given `itemEditOf(id)` without section, the location is `/item/<id>/edit`
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: flutter test test/presentation/item_form/item_form_section_target_test.dart: 5 passed, 0 skipped (itemEditOf without section = /item/<id>/edit; ?section=purchase; notes hit-testable only with initialSection). room_inventory_flow_test re-run: passed after keying sections only when targeted (DEC-INV-003).
- **Assumptions**: DoR approval by delegated delivery ("continue en autonomie", project-rules.md). Global keys are set only when a section is targeted, so inventory drafts still rebuild every section.

### TASK-UXE-003: Implement detail double-tap edit entry
- **Tier**: M
- **Status**: Done
- **Description**: Wrap each detail section card in a double-tap detector opening the edit route at that section (DEC-DET-009).
- **Requirement refs**: RQ-DET-008, RQ-DET-002, RQ-DET-003, RQ-DSN-001
- **ADR refs**: ADR-DET-003, ADR-DSN-001
- **Acceptance Criteria**:
  - Given the detail view of an item with a purchase price
  - When the user double-taps the purchase section
  - Then the edit route of the item with section `purchase` is opened
  - And when the user taps the main photo once, the photo viewer is opened
- **Dependencies**: TASK-UXE-002
- **Assignee**: AI
- **Verification**: flutter test test/presentation/item_detail/: 42 passed, 0 skipped (double tap purchase/notes/photo/document opens edit at that section; single photo tap opens the viewer after kDoubleTapTimeout). Two document-tap tests now wait kDoubleTapTimeout (accepted delay, DEC-DET-009).
- **Assumptions**: DoR approval by delegated delivery ("continue en autonomie", project-rules.md). Double tap applies everywhere, photos and documents included (stakeholder answer "Partout").

### TASK-UXE-004: Implement missing-information panel
- **Tier**: M
- **Status**: Done
- **Description**: Show the met count x/4 on `IncompleteBadge` and open on tap a bottom sheet listing the criteria with a Complete action targeting the first missing section (DEC-OBJ-016).
- **Requirement refs**: RQ-OBJ-024, RQ-OBJ-023, RQ-DSN-001
- **ADR refs**: ADR-OBJ-004, ADR-DET-003, ADR-DSN-001
- **Acceptance Criteria**:
  - Given an item with a category and a purchase price, no main photo and no proof document
  - When the user taps its incomplete indicator
  - Then the panel shows category and declared value as met, main photo and proof document as missing, and "2/4"
  - And when the user selects Complete, the edit route with section `photos` is opened
- **Dependencies**: TASK-UXE-001, TASK-UXE-002
- **Assignee**: AI
- **Verification**: flutter test test/presentation/common/incomplete_badge_test.dart: 7 passed, 0 skipped (count 2/4; panel rows met/missing and 2/4; Complete opens ?section=photos; compact icon opens panel). design_system_check_test passed after replacing the raw 0 by SemanticTokens.spaceNone. Renders reviewed fr/en: test_screens/captures/uxe_detail_incomplete_{fr,en}.png, uxe_missing_info_panel_{fr,en}.png, uxe_edit_documents_{fr,en}.png, uxe_home_badges_{fr,en}.png (list badge below the fold, covered by home_screen_test).
- **Assumptions**: DoR approval by delegated delivery ("continue en autonomie", project-rules.md). Missing criterion text uses the theme error colour; tooltip kept for mouse hover listing missing criteria; first missing criterion taken in criteria order.
