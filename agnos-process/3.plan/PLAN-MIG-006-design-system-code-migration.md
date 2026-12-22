# PLAN-MIG-006: Design system code migration

## Overview
Code side of the design system (handoff of PLAN-MIG-005): restructure `lib/core/theme/` into the three token
tiers of DEC-DSN-001, turn every visual constant and raw visual literal of `lib/presentation/`, `lib/core/`
and `lib/main.dart` into token references (DEC-DSN-002), and guard the result with the check test of
DEC-DSN-003. Rendering is preserved: each existing constant keeps its name and value and becomes an alias of a
token holding the same value. The check test is written first with a scope list that each migration task
extends (test-first per area). Out of scope: `lib/data/` and `lib/domain/` (no widget), the PDF report (non-goal
of FTR-DSN-001 §10), and non-visual numbers (counts, flex factors, aspect ratios, scale factors, years, image
encoding parameters). The 10-task session budget is lifted by the stakeholder (session MIG, 2026-12-17).

## References
- **Requirements**: RQ-DSN-001, RQ-DSN-002, RQ-DSN-003, RQ-NFR-006
- **ADRs**: ADR-DSN-001 (DEC-DSN-001, DEC-DSN-002, DEC-DSN-003), ADR-DOS-001 (DEC-DOS-004)

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-MIG-030: Restructure theme token tiers
- **Tier**: L
- **Status**: Done
- **Description**: Replace `AppPalette` and `AppShape` by `GlobalTokens`, `SemanticTokens`, `SemanticColors` (light and dark) and `ComponentTokens` in `lib/core/theme/`, and build both themes from them with unchanged values.
- **Requirement refs**: RQ-DSN-001, RQ-DSN-003, RQ-NFR-006
- **ADR refs**: ADR-DSN-001 (DEC-DSN-001, DEC-DSN-002)
- **Acceptance Criteria**:
  - Given the token module
  - When the light and dark semantic colours are read
  - Then each resolves to the global colour that `AppPalette` held for the same role
  - And every text colour reaches 4.5:1 on its surface in both themes
  - And the themes built from the tokens equal the former themes on colours, font, radii and elevation
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: Test-first: `design_tokens_test.dart` red (design_tokens.dart missing), then green. Former `AppPalette` values asserted equal to `SemanticColors.light/dark` (16 colours), contrast >= 4.5:1 on 6 pairs per theme, themes built from tokens (font, scaffold, primary, outline, card colour, elevation, card radius 20). `app_theme_test.dart` references renamed to semantic tokens, assertions unchanged. `flutter analyze`: No issues found. `flutter test`: 563 passed (546 + 17 new), 0 skipped, 0 failed.
- **Assumptions**: `AppPalette`/`AppShape` removed (DEC-DSN-001 rename); unused `softShadowBlur`/`softShadowOffset` dropped (no reference in `lib/`); `WarmColors` kept as the ThemeExtension carrying the attention roles; light seed now passes `Brightness.light` explicitly (same as the former default).

### TASK-MIG-031: Write design system check test
- **Tier**: M
- **Status**: Done
- **Description**: Write the raw visual literal check test of DEC-DSN-003 with a scope list, first covering `lib/core/` and `lib/main.dart`, and migrate the visual constants found there.
- **Requirement refs**: RQ-DSN-002, RQ-DSN-001
- **ADR refs**: ADR-DSN-001 (DEC-DSN-003)
- **Acceptance Criteria**:
  - Given a source text holding `Color(0xFF000000)`, `SizedBox(height: 8)` or `const double _gap = 8;`
  - When the check runs on it
  - Then it reports the line
  - Given `lib/core/` and `lib/main.dart` after migration
  - When the check test runs
  - Then it passes
- **Dependencies**: TASK-MIG-030
- **Assignee**: AI
- **Verification**: Test-first: scope test red with exactly 8 hits (6 in app_constants.dart, 2 in app_breakpoints.dart), 6 detector unit tests green. After aliasing: green. Value check script (aliases resolved through design_tokens.dart, HEAD vs working tree): 10 constants checked, 0 changed. `flutter analyze`: No issues found. `flutter test`: 570 passed, 0 skipped, 0 failed.
- **Assumptions**: Full global/semantic scales added at once for the next tasks; off-scale 10 kept as `spaceSnug` (rendering preserved); dimensions without a design role get layout/media semantic names; Durations count as visual only under `lib/presentation/`; names ending in aspect, factor, fraction or scale are ratios, not visual values.

### TASK-MIG-032: Migrate home visual constants
- **Tier**: M
- **Status**: Done
- **Description**: Extend the check scope to `lib/presentation/home/` and alias its visual constants and literals to tokens.
- **Requirement refs**: RQ-DSN-001, RQ-DSN-002
- **ADR refs**: ADR-DSN-001 (DEC-DSN-002)
- **Acceptance Criteria**:
  - Given `lib/presentation/home/` in the check scope
  - When the check test runs after migration
  - Then it passes and every migrated constant keeps its former value
- **Dependencies**: TASK-MIG-031
- **Assignee**: AI
- **Verification**: Test-first: scope extended to `lib/presentation/home`, check test red with 50 hits in 14 files. After aliasing (14 files, `strokeHairline` token added for dividers): green. Value check (HEAD vs tree, aliases resolved): 48 constants, 0 changed; 4 inline divisions checked by hand (`_padding / 2` = 4 and 8, two zero insets). `flutter analyze`: No issues found. `flutter test`: 570 passed, 0 skipped, 0 failed.
- **Assumptions**: Divider and vertical divider extent of 1 mapped to `strokeHairline`; `percentScale` (100, a percentage factor) left as a non-visual ratio; local constant names kept as aliases (DEC-DSN-002 allows local aliases).

### TASK-MIG-033: Migrate item screens visual constants
- **Tier**: M
- **Status**: Done
- **Description**: Extend the check scope to `lib/presentation/item_detail/` and `lib/presentation/item_form/` and alias their visual constants and literals to tokens.
- **Requirement refs**: RQ-DSN-001, RQ-DSN-002
- **ADR refs**: ADR-DSN-001 (DEC-DSN-002)
- **Acceptance Criteria**:
  - Given both folders in the check scope
  - When the check test runs after migration
  - Then it passes and every migrated constant keeps its former value
- **Dependencies**: TASK-MIG-031
- **Assignee**: AI
- **Verification**: Test-first: scope extended to `item_detail` and `item_form`, check test red with 32 hits in 9 files. After aliasing 8 files (tokens `elevationRaised`, `layoutRowCompact` added; `maxPhotoSide` listed as non-visual with reason): green. Value check: 18 constants, 0 changed; inline literals mapped to equal tokens (`Colors.black` = colourBlack 0xFF000000, `Colors.white` = colourWhite, 40, 2, 8, 4, 16, 36, 12). `flutter analyze`: No issues found. `flutter test`: 570 passed, 0 skipped, 0 failed.
- **Assumptions**: Every black/white colour of the photo viewer is the immersive ground/foreground; the image picker resolution (2560) is not a visual value.

### TASK-MIG-034: Migrate remaining presentation constants
- **Tier**: M
- **Status**: Done
- **Description**: Extend the check scope to the whole of `lib/presentation/` and alias the remaining visual constants and literals to tokens.
- **Requirement refs**: RQ-DSN-001, RQ-DSN-002
- **ADR refs**: ADR-DSN-001 (DEC-DSN-002)
- **Acceptance Criteria**:
  - Given `lib/presentation/`, `lib/core/` and `lib/main.dart` in the check scope
  - When the check test runs
  - Then it passes and `flutter test` keeps every former test passing
- **Dependencies**: TASK-MIG-032, TASK-MIG-033
- **Assignee**: AI
- **Verification**: Test-first: scope = `lib/core`, `lib/main.dart`, `lib/presentation`; check test red with 12 hits in 6 files. After aliasing: green. Value check: 9 constants, 0 changed; `formFieldSpacing / 2` = 6 mapped to new off-scale `spaceCompact` (6), `8.0` to `spaceSmall`. Tree-sitter audit: 230 files, 1145 declarations, 0 without RQ (AppConstants class doc completed after the import split it from the header), 0 legacy. `flutter analyze`: No issues found. `flutter test`: 570 passed, 0 skipped, 0 failed (546 before PLAN-MIG-006 + 24 design-system tests).
- **Assumptions**: Off-scale 6 kept as a global step (`space6`) rather than rounded, to preserve rendering; to be reviewed by the stakeholder together with 10.

### TASK-MIG-035: Align design system document
- **Tier**: M
- **Status**: Done
- **Description**: Update FTR-DSN-001 sections 2, 4 and 7 to the token names and values actually coded.
- **Requirement refs**: RQ-DSN-001
- **ADR refs**: ADR-DSN-001
- **Acceptance Criteria**:
  - Given the token module after migration
  - When FTR-DSN-001 is compared with it
  - Then every token row matches a coded token name and value
- **Dependencies**: TASK-MIG-034
- **Assignee**: AI
- **Verification**: Re-tiered S -> M (edits over 5 lines). FTR-DSN-001 overview, naming grammar, §2.1 notes, §2.2-2.6, §4 and §7.1 rewritten. Script cross-check: every token name cited in the document exists in `design_tokens.dart` (0 unknown); every coded semantic/component/colour token appears in the document, except `attentionContainer` and `textOnAccent`, covered by the stated colour-role transliteration rule. `agnos-index` exit 0. Tests: N/A, documentation only (0 run, 0 skipped).
- **Assumptions**: Grid card chip added to the catalogue as the user of the off-scale `spaceSnug`.

### TASK-MIG-036: Reference design system in UI artifacts
- **Tier**: M
- **Status**: Done
- **Description**: Add RQ-DSN-001 and ADR-DSN-001 to the Dependencies of the UI requirements and to the context of the UI decision records (MANDATORY DESIGN SYSTEM end-to-end traceability).
- **Requirement refs**: RQ-DSN-001, RQ-MIG-002, RQ-MIG-003
- **ADR refs**: ADR-DSN-001
- **Acceptance Criteria**:
  - Given the requirements and ADRs whose subject is a screen, a widget or the theme
  - When the references are added
  - Then each cites RQ-DSN-001 or ADR-DSN-001
- **Dependencies**: TASK-MIG-035
- **Assignee**: AI
- **Verification**: 62 requirements in 12 FTR files whose Dependencies cite RQ-NFR-002, RQ-NFR-006, ADR-NFR-003, ADR-DOS-001, DEC-DOS-004 or ADR-SCR-002 (plus RQ-NFR-002/006 themselves) now cite RQ-DSN-001 and ADR-DSN-001. 18 ADRs holding a design-system paragraph now name ADR-DSN-001 (`grep -c ADR-DSN-001` non-zero in 19 ADR files with ADR-DSN-001 itself); ADR-NFR-003 records that its design-system role passed to ADR-DSN-001. `agnos-index` exit 0. Tests: N/A, documentation only (0 run, 0 skipped).
- **Assumptions**: UI requirement = Dependencies citing the theme or screen-structure artifacts listed above; ADR-EXP-003 (PDF report, design-system non-goal) and ADR-MED-002 annotated because they already mentioned the design system.
