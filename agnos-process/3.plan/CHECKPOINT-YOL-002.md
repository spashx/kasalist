# Checkpoint — session YOL, second part (report, website, review fixes, renaming)

Date: 2026-12-20. Branch: feature/YOL (pushed). Follows CHECKPOINT-YOL-001.

## Completed
- PLAN-EXP-004: TASK-EXP-010, TASK-EXP-011 (ADR-EXP-004, DEC-EXP-015..020): professional report layout, table of
  contents, room valuation summary, invoice annexes with cross-references; TASK-EXP-012: summary header fit (en/fr).
- PLAN-WEB-001: TASK-WEB-001, TASK-WEB-002 (ADR-WEB-001, DEC-WEB-001..005): bilingual product page in docs/, release job
  on v* tags (re-tiered S -> M).
- PLAN-NFR-005: TASK-NFR-015 fixed the residual review defects listed as Open in CHECKPOINT-YOL-001 (failed deferred
  deletion message, orphan import on "Save and next", late write after deletion, MIME/content detection of shared files).
- PLAN-NFR-006: TASK-NFR-016 (ADR-NFR-005, DEC-NFR-026..029): product renamed "KasaList" on every user-visible surface;
  technical identifiers (package, applicationId, Windows CompanyName/ProductName, database, keys, backup format) kept.
- Tests 769 -> 822, all passing; `flutter analyze` clean; debug and release APK built; GitHub Actions green on the
  pushed commits up to 4917fa5.

## Open
- Device checks (Android share, Windows drop/upgrade path, pdfx annex rendering, swipe, singleTask side effect).
- New report font-size global tokens (fontSize8..30) await stakeholder approval (FTR-DSN-001 section 9).
- GitHub Pages to enable (main, /docs) and first v* tag to publish binaries; repository description and homepage still
  name Flutins and flutins.site.
- REQUIREMENT-STATUS.md not regenerated; TASK-OCR-009 (previous session) Not Started.
