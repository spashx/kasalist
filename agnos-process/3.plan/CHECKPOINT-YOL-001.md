# Checkpoint — session YOL (PLAN-NFR-005 flexible user experience)

Date: 2026-12-19. Branch: feature/YOL (pushed). Tools outside the project: Flutter 3.44.9 (/opt/flutter), Android SDK
36 + NDK 28.2 (/opt/android-sdk). Written because the session exceeded 10 tasks (context management rule 1);
the stakeholder asked for a fully autonomous delivery of all 11 retained UX proposals in one session.

## Completed
- TASK-NFR-012 Specify flexible user experience: 14 RQs (RQ-OBJ-021/022, RQ-SEL-006, RQ-SCR-013/014, RQ-EXP-009,
  RQ-DET-007, RQ-NFR-007, RQ-MED-013/014, RQ-INV-001..003), FTR-INV-001 created, RQ-OBJ-006 amended.
- TASK-OBJ-019, TASK-OBJ-020 (ADR-OBJ-003, DEC-OBJ-009..014): incomplete item saving, 5-second deletion undo.
- TASK-SCR-012, TASK-SCR-013, TASK-EXP-009 (ADR-SCR-003, DEC-SCR-013..018): dossier status filter, saved searches,
  export of displayed items.
- TASK-SEL-002 (ADR-SEL-002, DEC-SEL-005..006), TASK-DET-011, TASK-NFR-013 (ADR-DET-002, DEC-DET-004..008): batch
  assignment, adjacent item navigation, Ctrl+S / Ctrl+E / Ctrl+D / Alt+Left / Alt+Right.
- TASK-INV-001 (ADR-INV-001, DEC-INV-001..005): guided room inventory.
- TASK-MED-014 (ADR-MED-003, DEC-MED-013..017): Android shared file reception, Windows file drop.
- TASK-NFR-014: 3 defects found by the independent review, fixed test-first.
- Tests 636 -> 769, all passing; `flutter analyze` clean; debug and release APK build.

## Open
- TASK-OCR-009 (previous session) still Not Started: device check of recognition.
- Device checks not possible here: Android share (cold start, running, locked), Windows drop and shortcuts focus,
  swipe feel, snack bar placement, room card button layout.
- Low-severity review points not fixed: unhandled error of a failed deferred deletion (pending_deletion_notifier
  `_commit`); media import still running during "Save and next" orphaned until startup cleanup; a late write after
  a completed deferred deletion re-inserts the row; singleTask launch mode may drop a camera/picker result when the
  user leaves through the launcher; shared files classified by extension only (HEIC or extension-less rejected).
- android/build.gradle.kts compiles receive_sharing_intent against SDK 36 (it declares 37): remove the override when
  AGP supports android-37.
- agnos-process/REQUIREMENT-STATUS.md not regenerated for the 14 new RQs.

## Key decisions
- Deferred deletion instead of delete-then-restore (DEC-OBJ-012); category and main photo no longer block saving.
- Saved searches stored inside AppSettings under `saved_searches` (DEC-SCR-014), no schema change.
- Batch assignment reuses per-item saves, not atomic (DEC-SEL-005).
- Room inventory state held by the form screen, form reset in place (DEC-INV-002..003).
- desktop_drop pinned to ^0.8.4 (0.9.x needs Flutter >= 3.47.7).
