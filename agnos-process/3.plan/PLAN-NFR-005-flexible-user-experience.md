# PLAN-NFR-005: Flexible user experience

## Overview
Delivery of the 11 user experience proposals retained by the stakeholder in session YOL (proposal 10,
warranty notifications, excluded): quicker capture, undo, batch editing, dossier filters, saved searches,
export of the displayed items, adjacent navigation, extra shortcuts, external file intake and guided room
inventory. Tasks are implemented one area at a time by specialised agents and reviewed by the lead agent.

## References
- **Requirements**: RQ-OBJ-006, RQ-OBJ-021, RQ-OBJ-022, RQ-SEL-006, RQ-SCR-013, RQ-SCR-014, RQ-EXP-009, RQ-DET-007, RQ-NFR-007, RQ-MED-013, RQ-MED-014, RQ-INV-001, RQ-INV-002, RQ-INV-003
- **ADRs**: ADR-OBJ-003, ADR-SCR-003, ADR-SEL-002, ADR-DET-002, ADR-INV-001, ADR-MED-003, ADR-DSN-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-NFR-012: Specify flexible user experience
- **Tier**: S
- **Status**: Done
- **Description**: Write the requirements of the 11 UX proposals retained by the stakeholder (proposal 10, warranty notifications, excluded) and amend RQ-OBJ-006.
- **Requirement refs**: RQ-OBJ-006, RQ-OBJ-021, RQ-OBJ-022, RQ-SEL-006, RQ-SCR-013, RQ-SCR-014, RQ-EXP-009, RQ-DET-007, RQ-NFR-007, RQ-MED-013, RQ-MED-014, RQ-INV-001, RQ-INV-002, RQ-INV-003
- **ADR refs**: None
- **Acceptance Criteria**:
  - Given the 11 retained UX proposals
  - When the requirements are written
  - Then each proposal is covered by at least one EARS requirement with Gherkin acceptance criteria
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: N/A (Tier S)
- **Assumptions**: Stakeholder gave full autonomy (session YOL): priorities set to Should; 5-second undo delay, shortcut keys and filter set chosen by the agent

### TASK-OBJ-019: Implement incomplete item saving
- **Tier**: L
- **Status**: Done
- **Description**: Allow saving an item with only a name and an acquisition date, and show an incomplete indicator in the list, the grid and the detail view.
- **Requirement refs**: RQ-OBJ-006, RQ-OBJ-021
- **ADR refs**: ADR-OBJ-003 (DEC-OBJ-009, DEC-OBJ-010, DEC-OBJ-011), ADR-DSN-001
- **Acceptance Criteria**:
  - Given the item form with the name "Drill" only
  - When the user saves
  - Then the item is persisted and shown with the incomplete indicator until a category and a main photo are set
- **Dependencies**: TASK-NFR-012
- **Assignee**: AI
- **Verification**: `flutter analyze`: No issues found. Full `flutter test`: 665 passed, 0 skipped, 0 failed. Save with name only: item_form_controller_test "Given the name "Drill" only ... persisted without category or main photo" pass; empty name still blocked (item_form_screen_test "only the name error" pass); validator reports name only (item_validation_test, 3 new/updated tests pass). Predicate: item_completeness_test 5 pass. Indicator: incomplete_badge_test 5 pass (label, 3 tooltips, compact icon, fr), home_screen_test list tile + grid card 2 pass, item_detail_pane_test shown/hidden 2 pass. Export/dossier cope with empty category and no photo: pdf 1, zip 1, dossier 1 pass; itemSubtitle without category: item_display_test 4 pass. Existing tests updated to the new behaviour (category/photo no longer errors, label "Category" without marker).
- **Assumptions**: Category and main photo keep their RQ-OBJ-004 non-removable status (`ItemMandatoryFields` unchanged); codes `categoryRequired`/`mainPhotoRequired` and their l10n strings removed; no hint shown in the form for the optional fields; indicator colours = `secondaryContainer`/`onSecondaryContainer`.

### TASK-OBJ-020: Implement item deletion undo
- **Tier**: M
- **Status**: Done
- **Description**: Offer a 5-second Undo after a confirmed deletion from the main screen or the detail view, restoring the items with their tags and media.
- **Requirement refs**: RQ-OBJ-022
- **ADR refs**: ADR-OBJ-003 (DEC-OBJ-012, DEC-OBJ-013, DEC-OBJ-014), ADR-DSN-001
- **Acceptance Criteria**:
  - Given the item "Camera" deleted after confirmation
  - When the user activates Undo within 5 seconds
  - Then "Camera" is restored with its photos and tags, and without Undo it is permanently deleted
- **Dependencies**: TASK-NFR-012
- **Assignee**: AI
- **Verification**: `flutter analyze`: No issues found. Full `flutter test`: 665 passed, 0 skipped, 0 failed. Notifier: pending_deletion_notifier_test 6 pass (delay 5 s, commit after delay with media, undo, undo after commit no-op, independent batches, dispose = nothing deleted). Hidden at once / back on undo: item_list_notifier_test 1 pass. Home (selection + Delete key): home_screen_test undo and timeout 2 pass, existing delete test pass after the delay. Detail: item_detail_pane_test closes at once, deletes after delay, undo keeps item and media 2 pass. Confirmation dialog unchanged (cancel tests pass). Restoration of photos and tags holds because nothing is deleted before the delay (rows and media untouched).
- **Assumptions**: Deferred deletion instead of re-insertion; application closed during the delay keeps the items; an export started during the delay still includes the items; `deletionUndoDelay` lives in the domain use case file (presentation durations are treated as visual by the design-system check).

### TASK-SCR-012: Implement dossier status filters
- **Tier**: M
- **Status**: Done
- **Description**: Add the not justified, warranty, without value and incomplete filters to the main screen filters.
- **Requirement refs**: RQ-SCR-013
- **ADR refs**: ADR-SCR-003
- **Acceptance Criteria**:
  - Given items with various dossier states
  - When the user applies a dossier status filter
  - Then only the matching items are displayed, combined with the other filters and the search
- **Dependencies**: TASK-OBJ-019
- **Assignee**: AI
- **Verification**: `flutter analyze`: No issues found. Full `flutter test`: 696 passed, 0 skipped, 0 failed (665 before, +31). Dossier filters (ADR-SCR-003 DEC-SCR-013): dossier_status_filter_test 5 pass (not justified, without value, incomplete, warranty expiring/expired vs valid/none, fromName); inventory_filter_test dossier group 5 pass (A/B/C/D: not justified = B,C,D; without value + room Office = C; OR inside criterion; AND with search; isActive/copyWith); home_screen_test dossier chip "Without value" shows only Lamp, chip "Dossier (1)" 1 pass; saved_search_controller_test notifier setDossierStatuses/replace 1 pass.
- **Assumptions**: Dossier statuses OR-ed inside the criterion like DEC-SCR-006; warranty filter = badge statuses expired or expiring soon; two existing home_screen_test cases (sort, category filter) now pump a 600x1100 window because the four chips wrap on two rows in the 600 px test window (test geometry only, assertions unchanged).

### TASK-SCR-013: Implement saved searches
- **Tier**: M
- **Status**: Done
- **Description**: Save, list, apply and delete named combinations of search text and filters, persisted in the encrypted settings.
- **Requirement refs**: RQ-SCR-014
- **ADR refs**: ADR-SCR-003
- **Acceptance Criteria**:
  - Given a search text and filters saved under a name
  - When the user selects the saved search after a restart
  - Then its search text and filters are applied
- **Dependencies**: TASK-SCR-012
- **Assignee**: AI
- **Verification**: `flutter analyze`: No issues found. Full `flutter test`: 696 passed, 0 skipped, 0 failed (665 before, +31). Saved searches (DEC-SCR-014..017): saved_search_controller_test 8 pass (save "Office electronics" with "sony" + Office, clear, apply restores; still listed after container restart on the same encrypted DB; delete; same name ignoring case replaces at same position; blank name refused; deleted tag applied unchanged; mapping and upsert); saved_search_codec_test 3 pass (round trip, malformed -> empty, invalid entries/unknown status skipped); saved_search_test 3 pass; app_settings_test 1 pass; settings_repository_impl_test saved searches kept after another setting saved, no row when empty; home_screen_test save/clear/apply/delete through the sheet 1 pass.
- **Assumptions**: Duplicate name replaces (case and padding ignored); stale tag/room applied unchanged (matches nothing); entry point is an icon button after the search field instead of a fifth chip (DEC-SCR-017); saved searches travel with backups like other settings rows.

### TASK-EXP-009: Implement displayed items export
- **Tier**: M
- **Status**: Done
- **Description**: Add a main screen action exporting all the currently displayed items through the existing export flow.
- **Requirement refs**: RQ-EXP-009
- **ADR refs**: ADR-SCR-003
- **Acceptance Criteria**:
  - Given a filter displaying three items
  - When the user requests the export of the displayed items
  - Then the export flow starts with these three items
- **Dependencies**: TASK-SCR-012
- **Assignee**: AI
- **Verification**: `flutter analyze`: No issues found. Full `flutter test`: 696 passed, 0 skipped, 0 failed (665 before, +31). Displayed items export (DEC-SCR-018): home_screen_test 2 pass (category filter Furniture shows 2 of 3 items, overflow "Export displayed items" opens the format sheet "Export 2 items"; with no displayed item the entry ListTile is disabled and tapping it opens no export sheet).
- **Assumptions**: Entry placed in the home overflow menu; ids taken from displayedItemsProvider, which already excludes items pending deletion (DEC-OBJ-013); export generation itself unchanged and not re-run here.

### TASK-SEL-002: Implement batch attribute assignment
- **Tier**: M
- **Status**: Done
- **Description**: Add selection actions assigning a room, a category or a tag to every selected item.
- **Requirement refs**: RQ-SEL-006
- **ADR refs**: ADR-SEL-002 (DEC-SEL-005, DEC-SEL-006), ADR-DSN-001
- **Acceptance Criteria**:
  - Given three selected items
  - When the user assigns the room "Office"
  - Then the three items have that room and their other properties unchanged
- **Dependencies**: TASK-NFR-012
- **Assignee**: AI
- **Verification**: assign_items_attribute_use_case_test.dart 6/6 passed (room "Office" on 3 items, other properties and createdAt kept, updatedAt refreshed; tag added, "Gift" kept, no duplicate; category; unknown id skipped); batch_edit_test.dart 4/4 passed (Edit selection > Assign a room / category / Add a tag applied to 3 items, selection mode left, snackbar "3 items updated"; blank value keeps Apply disabled). flutter analyze: No issues found. Full flutter test: 723 passed, 0 skipped, 0 failed.
- **Assumptions**: Assignment loops the existing saveItem (no batch repository API, DEC-SEL-005); a blank room or category is not an assignment (Apply disabled); a menu entry "Edit selection" rather than three app bar icons.

### TASK-DET-011: Implement adjacent item navigation
- **Tier**: M
- **Status**: Done
- **Description**: Add previous and next controls and horizontal swipe to the detail view, following the displayed list order.
- **Requirement refs**: RQ-DET-007
- **ADR refs**: ADR-DET-002 (DEC-DET-004 to DEC-DET-007), ADR-DSN-001
- **Acceptance Criteria**:
  - Given the detail view of "Drill" between "Camera" and "Lamp"
  - When the user activates next
  - Then the detail view of "Lamp" is displayed
- **Dependencies**: TASK-NFR-012
- **Assignee**: AI
- **Verification**: adjacent_item_navigation_test.dart: 3 neighbour unit tests passed; narrow screen 3/3 passed (Next from "Drill" shows "Lamp" and disables next; two swipes towards previous from "Lamp" show "Camera", previous disabled, Back returns to the list (route replaced); swipe towards next); wide pane 2/2 passed (previous/next ask the host for "Camera"/"Lamp"; no controls without host); home_screen_test.dart wide group: Previous item button updates the selected item. Existing item_detail tests 25/25 unchanged and passing. flutter analyze: No issues found. Full flutter test: 723 passed, 0 skipped, 0 failed.
- **Assumptions**: Narrow controls in a bottom bar (keeps the two-line title of RQ-DET-004); navigation disabled when the item is not in the displayed list; fling threshold kMinFlingVelocity.

### TASK-NFR-013: Implement detail and form shortcuts
- **Tier**: M
- **Status**: Done
- **Description**: Bind Ctrl+S on the item form, Ctrl+E, Ctrl+D, Alt+Left and Alt+Right on the detail view.
- **Requirement refs**: RQ-NFR-007
- **ADR refs**: ADR-DET-002 (DEC-DET-008)
- **Acceptance Criteria**:
  - Given the detail view with a physical keyboard
  - When the user presses Ctrl+E, Ctrl+D or Alt+Right
  - Then the item is edited, duplicated or the next item is displayed
- **Dependencies**: TASK-DET-011
- **Assignee**: AI
- **Verification**: item_form_shortcut_test.dart 3/3 passed (Ctrl+S with a valid name saves and closes; empty form shows "Name is required." and saves nothing; edit form with no focused field saves). adjacent_item_navigation_test.dart shortcuts 4/4 passed on the narrow screen (Alt+Right / Alt+Left, Ctrl+E opens the edit form of "Drill", Ctrl+D saves "Drill (copy)" and opens its form, Alt+Right at the end keeps "Lamp"). home_screen_test.dart wide group 2/2 passed (Alt+Right / Alt+Left move the pane; ignored while the search field has the focus). 5 of 5 shortcuts covered. flutter analyze: No issues found. Full flutter test: 723 passed, 0 skipped, 0 failed.
- **Assumptions**: Control-only activators like RQ-NFR-004 (no Meta variant); Alt+arrows ignored while a text field has the focus, Ctrl+E / Ctrl+D not (as Ctrl+N); the form autofocuses its shortcut node in edit mode only, so the name field keeps its create-mode autofocus.

### TASK-INV-001: Implement guided room inventory
- **Tier**: M
- **Status**: Done
- **Description**: Add the room inventory start, the "Save and next" chaining with the room pre-filled, and the closing summary.
- **Requirement refs**: RQ-INV-001, RQ-INV-002, RQ-INV-003
- **ADR refs**: ADR-INV-001 (DEC-INV-001 to DEC-INV-005), ADR-DSN-001
- **Acceptance Criteria**:
  - Given a room inventory of "Kitchen"
  - When the user saves three items with "Save and next" then ends the inventory
  - Then the three items have the room "Kitchen" and the summary shows their count, incomplete count and total value
- **Dependencies**: TASK-OBJ-019
- **Assignee**: AI
- **Verification**: room_inventory_flow_test.dart 9/9 passed (form opens with "Kitchen" pre-filled and title "Inventory: Kitchen"; normal create route shows no inventory control and an empty room; room "Garage / Atelier" pre-filled verbatim; "Save and next" persists "Kettle" with room Kitchen and shows an empty form keeping the room; empty name saves nothing; 3 items via "Save and next" then Finish: summary "3 items saved", "3 incomplete", "Total value: €50.00", all rooms Kitchen, OK returns to the main screen; Save ends the inventory with 2 items; unsaved input asks Keep editing / Discard before the summary; back without input shows "No item saved" then the main screen). room_inventory_session_test.dart 5/5 passed (3 items, 1 incomplete, 20 + 30 EUR = 50 EUR; replacement value first). item_form_controller_inventory_test.dart 4/4 passed (pre-filled room not dirty; no initial room unchanged; startNextDraft new id, same room, not dirty; next-draft photo deleted on dispose). dossier_header_test.dart room card button opens the inventory of "Bureau" (1 new, group passed); home_screen_test.dart overflow "Inventory a room" with suggestions opens "Living", cancel opens nothing (2 new, passed). flutter analyze: No issues found. Full flutter test: 744 passed, 0 skipped, 0 failed (723 + 21 new).
- **Assumptions**: Inventory session held by the form screen state instead of a provider, and "Save and next" resets the draft in place instead of replacing the route (DEC-INV-001, DEC-INV-003); total = sum of Item.value (replacement value, else purchase price, DEC-NFR-018); Save and the back gesture also end the inventory with the summary; the summary is shown even with 0 saved items; Ctrl+S keeps running Save (DEC-DET-008).

### TASK-MED-014: Implement external file intake
- **Tier**: L
- **Status**: Done
- **Description**: Receive images and PDF files shared from other Android applications and accept files dropped onto the item form on Windows.
- **Requirement refs**: RQ-MED-013, RQ-MED-014
- **ADR refs**: ADR-MED-003
- **Acceptance Criteria**:
  - Given a PDF shared from another Android application
  - When the user chooses a new item
  - Then the creation form opens with the PDF attached
  - Given files dropped onto the item form on Windows
  - Then images become photos and other files documents
- **Dependencies**: TASK-NFR-012
- **Assignee**: AI
- **Verification**: AC1 (share, new item): `shared_file_intake_host_test.dart` "Given the application started by sharing an invoice PDF..." passed (creation route receives docs=[/cache/invoice.pdf]); `item_form_external_files_test.dart` "Given a shared PDF and photo..." passed (PDF document, photo main, copies released); existing item, lock gating (RQ-SEC-005), dismissal, unsupported files: 4 more host tests passed. AC2 (drop): `item_form_external_files_test.dart` "Given the form on Windows, When invoice.pdf and front.jpg are dropped..." passed (front.jpg photo, invoice.pdf document), highlight and non-Windows tests passed. Classification, Android source (fake plugin), providers, controller import: 12 tests passed. `flutter analyze`: No issues found. `flutter test`: 765 passed, 0 skipped, 0 failed (744 + 21 new). `flutter build apk --debug`: Built app-debug.apk after the compileSdk override (first build failed: android-37 target); APK manifest (aapt2): launchMode=2 (singleTask), SEND / SEND_MULTIPLE image/* + application/pdf. Windows build not runnable in the Linux container (Dart code analysed only).
- **Assumptions**: Choosing an existing item opens its edit form with the files attached; they are stored when the user taps Save (DEC-MED-015). The first shared or dropped image becomes the main photo when the item has none (RQ-OBJ-012). The capture-first camera prompt is skipped when the form opens with shared files. Image extensions are those decoded by the photo normalisation (jpg, jpeg, png, gif, bmp, webp, tif, tiff); a mixed image + PDF share sent with MIME type */* does not list the application.

### TASK-NFR-014: Fix session review findings
- **Tier**: M
- **Status**: Done
- **Description**: Fix the defects confirmed by the independent review of the session diff: repeated save on held Ctrl+S or double "Save and next", blank category offered as a filter option, item pending deletion offered as a shared-file target.
- **Requirement refs**: RQ-NFR-007, RQ-INV-002, RQ-INV-003, RQ-OBJ-021, RQ-SCR-007, RQ-MED-013, RQ-OBJ-022
- **ADR refs**: ADR-DET-002, ADR-INV-001, ADR-OBJ-003, ADR-MED-003
- **Acceptance Criteria**:
  - Given the item form, When Ctrl+S is held or "Save and next" is activated twice in a row, Then the item is saved once
  - Given an item without category, When the Category filter opens, Then no blank option is offered
  - Given an item deleted and still undoable, When shared files are sent to an existing item, Then that item is not offered
- **Dependencies**: TASK-OBJ-019, TASK-OBJ-020, TASK-NFR-013, TASK-INV-001, TASK-MED-014
- **Assignee**: AI
- **Verification**: 4 new tests, each failing before its fix; `flutter analyze` No issues found; `flutter test` 769 passed, 0 skipped, 0 failed (lead re-run).
- **Assumptions**: Open low-severity points left unfixed and listed in CHECKPOINT-YOL-001

### TASK-NFR-015: Fix residual review defects
- **Tier**: M
- **Status**: Done
- **Description**: Fix the low-severity defects left open by the session review (CHECKPOINT-YOL-001): unhandled failure of a deferred deletion, media import orphaned by "Save and next", late write re-inserting an item whose deletion committed, shared files classified by extension only.
- **Requirement refs**: RQ-OBJ-022, RQ-INV-002, RQ-SEL-006, RQ-MED-013, RQ-MED-007, RQ-MED-006
- **ADR refs**: ADR-OBJ-003, ADR-INV-001, ADR-SEL-002, ADR-MED-003, ADR-DSN-001
- **Acceptance Criteria**:
  - Given a confirmed deletion whose deferred delete fails, When the undo delay elapses, Then the items reappear, no error escapes the timer and the main screen shows a localised failure message (en, fr)
  - Given a media import still running in the room inventory form, When "Save and next" starts the next draft, Then the imported file is deleted and not attached to the next draft
  - Given an item pending deletion or already deleted, When a batch assignment runs on it, Then it is skipped and not re-inserted
  - Given the edit form of an item deleted meanwhile, When the user saves, Then the item is not re-created, a localised message is shown and the form closes
  - Given a shared image cached without extension, When the share is received, Then the MIME type reported by the plugin, or the first bytes of the file, classify it as a photo
  - Given a shared HEIC photo, When it is imported, Then it is rejected with the existing "not a readable image" message
- **Dependencies**: TASK-NFR-014
- **Assignee**: AI
- **Verification**: Defects confirmed before fixing: `_commit` try/finally without catch (pending_deletion_notifier.dart:74-78); `startNextDraft` replaced `_session` without closing it (item_form_controller.dart:383-386); get-then-save without pending check (assign_items_attribute_use_case.dart:72-74, item_form_controller.dart `save`); classification by extension only (external_file_batch.dart:37-45). 21 new tests, each run failing before its fix (behavioural failure: "Bad state: disk full" uncaught, discarded import emitted an attachment, SnackBar shown, deleted-item message not found, HEIC photos `[]`, paths not renamed; compile failure for tests using the new API: `failures`, `isPendingDeletion`, `ItemSaveItemDeleted`, `ExternalFileSignature`).
  - AC1 deletion failure: pending_deletion_notifier_test 2 tests + home_screen_test 1 test pass (en text checked; fr key in app_fr.arb, `flutter gen-l10n` ok).
  - AC2 orphan import: item_form_controller_inventory_test 2 tests + import_guard_test 1 test pass.
  - AC3 batch: assign_items_attribute_use_case_test 2 tests pass; AC4 edit form: item_form_controller_test 2 tests + item_form_shortcut_test 1 test pass.
  - AC5 MIME/sniffing: external_file_signature_test 5 tests + receive_sharing_file_source_test 4 tests pass; AC6 HEIC: external_file_batch_test 1 test pass, image 4.10.2 has no HEIC/HEIF decoder (grep: 0 files), rejection message covered by existing import_guard tests.
  - Targeted run of the 10 touched test files: 166 passed. `flutter analyze` No issues found; `flutter test` 812 passed, 0 skipped, 0 failed.
  - Item 5 (singleTask, DEC-MED-014): no code change; analysis recorded in ADR-MED-003 Consequences (not verified, needs a device).
- **Assumptions**: Items pending deletion are skipped by the batch assignment (not counted); no new DEC: the changes refine DEC-OBJ-012, DEC-SEL-005, DEC-INV-003, DEC-MED-016 (Consequences notes); MIME/sniffing applies to Android share copies in the plugin cache only (files outside the cache are not renamed; Windows drop unchanged: extension-less files become documents); the capture-first prompt import is now wrapped in `guardImport` so a discarded or rejected import cannot escape; `export_providers.g.dart` regenerated by build_runner (stale hash of an earlier doc-comment change)
