# PLAN-OCR-001: Item form recognition pre-fill

## Overview
Delivers the on-device recognition of item data on Android: text recognition of attached documents (image, PDF) and
of photos, barcode reading of the serial number, extraction of candidate field values and their review before they
pre-fill the item form, interpreted in the recognition language chosen in the settings or in the review. Windows
keeps the form without recognition action.

## References
- **Requirements**: RQ-OCR-001, RQ-OCR-002, RQ-OCR-003, RQ-OCR-004, RQ-OCR-005, RQ-OCR-006, RQ-OCR-007, RQ-OCR-008, RQ-OCR-009, RQ-OCR-010, RQ-OCR-011, RQ-OCR-012, RQ-SET-002, RQ-SET-003, RQ-DSN-001, RQ-LNG-001
- **ADRs**: ADR-OCR-001, ADR-MED-002, ADR-OBJ-002, ADR-DAT-004, ADR-DSN-001, ADR-LNG-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-OCR-001: Add recognition dependencies
- **Tier**: L
- **Status**: Done
- **Description**: Raise the Dart SDK constraint to ^3.12.0 and add `google_mlkit_text_recognition`, `google_mlkit_barcode_scanning` and `pdfx`; remove from the Android manifest the `INTERNET` and `ACCESS_NETWORK_STATE` permissions merged from the ML Kit dependencies.
- **Requirement refs**: RQ-OCR-001, RQ-OCR-002, RQ-OCR-003, RQ-OCR-008
- **ADR refs**: ADR-OCR-001 (DEC-OCR-001, DEC-OCR-002, DEC-OCR-005, DEC-OCR-008, DEC-OCR-011)
- **Acceptance Criteria**:
  - Given the updated pubspec
  - When `flutter pub get` and `flutter analyze` run
  - Then both succeed and the existing test suite passes
  - Given the Android release build
  - When its merged manifest is inspected
  - Then it declares neither the INTERNET nor the ACCESS_NETWORK_STATE permission
  - Given the Android manifest source
  - Then it holds a `tools:node="remove"` entry for each of these permissions
- **Dependencies**: None
- **Assignee**: AI (Android build: Human if no Android SDK is available to the agent)
- **Verification**: Flutter 3.44.9 / Dart 3.12.2 installed in session. `flutter pub get`: +google_mlkit_text_recognition 1.0.3, +google_mlkit_barcode_scanning 1.0.3, +pdfx 2.11.1; pubspec.lock sdks dart >=3.12.0, flutter >=3.44.0. `flutter analyze`: No issues found (after converting 10 pre-existing `prefer_initializing_formals` infos raised by the Dart 3.12 language version to private named initializing formals, in 5 files of lib/data). `flutter test`: 586 passed, 0 failed, 0 skipped (baseline before the task: 586 passed, after deleting a stale build/unit_test_assets shader cache). `gradlew :app:processReleaseMainManifest`: merged release manifest holds 0 INTERNET / ACCESS_NETWORK_STATE entry; merger report: both REJECTED from transport-backend-cct 2.3.3 by src/main/AndroidManifest.xml:6-7. CI FLUTTER_VERSION set to 3.44.9. `flutter build apk --debug` (Android SDK installed in session): Built app-debug.apk, exit 0.
- **Assumptions**: Flutter 3.44.9 chosen as the latest 3.44.x stable (closest to the plugin minimum). The debug and profile builds keep INTERNET from the Flutter template manifests src/debug and src/profile (development tooling, pre-existing); acceptance criterion corrected from debug to release build. Tool-generated changes kept: `android.builtInKotlin=false` and `android.newDsl=false` added to android/gradle.properties by the Flutter 3.44 migrator (CRLF restored), pdfx entries in windows/flutter generated plugin files.

### TASK-OCR-002: Implement text recognition service
- **Tier**: L
- **Status**: Done
- **Description**: Add the `TextRecognitionService` domain interface, its ML Kit implementation (in-memory RGBA bitmap input, first 3 PDF pages rendered by pdfx, pdfx cache cleanup) and its unavailable implementation, bound by platform through Riverpod.
- **Requirement refs**: RQ-OCR-001, RQ-OCR-002, RQ-OCR-007, RQ-OCR-008
- **ADR refs**: ADR-OCR-001 (DEC-OCR-001, DEC-OCR-003, DEC-OCR-004, DEC-OCR-005, DEC-OCR-012)
- **Acceptance Criteria**:
  - Given a platform other than Android
  - When the service provider is read
  - Then the service reports itself unavailable
  - Given a PDF of 5 pages
  - When it is prepared for recognition
  - Then exactly 3 page images are passed to the recognizer
  - And the image recognition receives in-memory pixels only
  - Given `*.pdf` files and a `pdf_renderer_cache` folder at the root of the temporary directory, and a `flutins_tmp` folder
  - When a PDF recognition ends, or the cleanup runs at start
  - Then the `*.pdf` files and the `pdf_renderer_cache` folder are deleted and `flutins_tmp` is kept
- **Dependencies**: TASK-OCR-001
- **Assignee**: AI
- **Verification**: `flutter test test/data/recognition`: 9 passed, 0 failed, 0 skipped (5-page PDF: pages [1, 2, 3] rendered at 2000 px, 3 engine calls, document closed, cache cleaned once, also on open failure with RecognitionException; image: engine receives 4x2 RGBA bitmap, 32 bytes, first pixel [255, 0, 0, 255]; non-image bytes: RecognitionException; cleaner on Android deletes root *.pdf and pdf_renderer_cache, keeps notes.txt and flutins_tmp/export.pdf; cleaner off Android deletes nothing; provider on Linux: isAvailable false). `flutter analyze`: No issues found. Full suite: 608 passed. Not verified: ML Kit and pdfx calls on a device (TASK-OCR-009).
- **Assumptions**: The new camera photo is passed as encoded bytes (`recogniseImage`), its picker file deleted by the caller (TASK-OCR-008); startup cleanup runs in main after the storage maintenance, a failure never blocking the start; the cleaner sweeps nothing outside Android (shared `%TEMP%` on Windows). 20 stale generated `.g.dart` files rewritten by build_runner (old IDs such as D-85 in doc comments) were restored, not committed: out of scope.

### TASK-OCR-003: Implement barcode reading service
- **Tier**: M
- **Status**: Done
- **Description**: Add the `BarcodeReadingService` domain interface, its ML Kit implementation (all formats, in-memory input) and its unavailable implementation.
- **Requirement refs**: RQ-OCR-003, RQ-OCR-007, RQ-OCR-008
- **ADR refs**: ADR-OCR-001 (DEC-OCR-002, DEC-OCR-003, DEC-OCR-004)
- **Acceptance Criteria**:
  - Given a platform other than Android
  - When the service provider is read
  - Then the service reports itself unavailable
  - Given decoded barcode values returned by the scanner
  - When the service reads a photo
  - Then it returns the non-empty distinct values in scanner order
- **Dependencies**: TASK-OCR-002
- **Assignee**: AI
- **Verification**: `flutter test test/data/recognition`: 12 passed, 0 failed, 0 skipped (scanner values [SN123456, null, '', 3700123456789, SN123456] -> [SN123456, 3700123456789], engine receives a 2x2 bitmap; non-image bytes -> RecognitionException; provider on Linux: isAvailable false). `flutter analyze`: No issues found. Full suite: 611 passed. Not verified: ML Kit decoding on a device (TASK-OCR-009).
- **Assumptions**: Values are trimmed before de-duplication; the service method is named `read` (domain `BarcodeReadingService`).

### TASK-OCR-004: Implement item field extractor
- **Tier**: M
- **Status**: Done
- **Description**: Add the `RecognitionLanguageRules` interface, its English and French rule sets, the `RecognitionLanguages` registry and the pure-Dart `ItemFieldExtractor` deriving name, category, brand, model, serial number, purchase place, purchase price, purchase date and warranty end date candidates from a recognised text with one rule set.
- **Requirement refs**: RQ-OCR-004, RQ-OCR-012
- **ADR refs**: ADR-OCR-001 (DEC-OCR-006, DEC-OCR-009)
- **Acceptance Criteria**:
  - Given the text of a French invoice sample with seller, date, "Total TTC", product line and "N° de série"
  - When the values are extracted
  - Then each of these fields has the expected candidate
  - Given an English rating label sample with "Model" and "S/N"
  - Then the model and serial number candidates hold the label values
  - Given a text with no keyword of any proposed category
  - Then no category candidate is produced
  - Given the date "12/03/2026"
  - Then the French rules give 12 March 2026 and the English rules give 3 December 2026
  - Given a test rule set registered for a third language
  - Then the extractor applies its labels without code change
  - Given a setting naming no registered language and an application language without rule set
  - Then the English rules are in effect
- **Dependencies**: None
- **Assignee**: AI
- **Verification**: `flutter test test/domain/recognition/`: 13 passed, 0 failed, 0 skipped (French invoice: 9 fields; English label: model, serial, no place; English invoice: price 1249.50, dates 2026-12-03 / 2028-12-03; no category on unrelated text; custom category by name; "12/03/2026" fr 12 March / en 3 December; impossible 31/02 ignored; third-language rule set applied; registry codes [en, fr]; setting, application language and English fallback). `flutter analyze`: No issues found. Full suite: 599 passed.
- **Assumptions**: Category searched in the name candidate first, then in the whole text; without a name label, the name is "brand model"; the seller is taken from the first plain line only when a price or a date was found; amounts need two decimals; brand on a photo is found only after a brand label (no brand dictionary).

### TASK-OCR-005: Implement recognised value application
- **Tier**: M
- **Status**: Done
- **Description**: Add `ItemFormController.applyRecognisedValues`, copying confirmed candidates into the form draft fields without saving.
- **Requirement refs**: RQ-OCR-005
- **ADR refs**: ADR-OCR-001 (DEC-OCR-007), ADR-OBJ-002
- **Acceptance Criteria**:
  - Given a form draft with a filled brand
  - When a serial number and a purchase price candidate are applied
  - Then the draft holds both values and the brand is unchanged
  - And the item repository received no save
- **Dependencies**: TASK-OCR-004
- **Assignee**: AI
- **Verification**: `flutter test test/presentation/item_form/item_form_recognition_test.dart`: 2 passed, 0 failed, 0 skipped (brand Samsung kept, serial SN-42 and price 1299.99 applied, repository `watchItems` empty; all 7 other fields applied, purchase date to `acquisitionDate`). `flutter analyze`: No issues found. Full suite: 613 passed.
- **Assumptions**: The purchase date candidate fills `acquisitionDate`; the method copies every candidate it receives (the selection is made by the review sheet, TASK-OCR-006); the form text fields own controllers initialised once, so the visible refresh after application is handled by the integration (TASK-OCR-007). `item_form_controller.g.dart` regenerated (provider hash, doc comment IDs refreshed by the generator).

### TASK-OCR-006: Implement candidate review sheet
- **Tier**: M
- **Status**: Done
- **Description**: Add the modal review sheet listing each candidate with its field, editable value, current form value and selection, with a recognition language selector listing the registered languages that derives the candidates again from the kept text, built from design-system tokens and localised in French and English.
- **Requirement refs**: RQ-OCR-005, RQ-OCR-006, RQ-OCR-011, RQ-OCR-012, RQ-DSN-001, RQ-LNG-001
- **ADR refs**: ADR-OCR-001 (DEC-OCR-006, DEC-OCR-007, DEC-OCR-009), ADR-DSN-001, ADR-LNG-001
- **Acceptance Criteria**:
  - Given candidates for an empty serial number and a filled brand
  - When the sheet opens
  - Then the serial number is selected and the brand is not
  - When the user corrects the serial number and confirms
  - Then the sheet returns only the corrected serial number
  - Given a sheet opened with the French rules
  - When the user selects English
  - Then the candidates are derived again from the same text with the English rules
  - And no recognition service is called and the setting is unchanged
  - And the raw visual literal check test of DEC-DSN-003 passes
- **Dependencies**: TASK-OCR-005
- **Assignee**: AI
- **Verification**: `flutter test test/presentation/item_form/recognition test/core/theme/design_system_check_test.dart`: 13 passed, 0 failed, 0 skipped (serial selected / brand with current value not selected; corrected serial SN-99 returned alone; cancel returns null; no language selector without text; French "Mar 12, 2026" becomes "Dec 3, 2026" after selecting English, apply returns 2026-12-03; third registered language "DE" offered; raw visual literal check passes). `flutter analyze`: No issues found. Full suite: 619 passed.
- **Assumptions**: 13 ARB keys added at once for TASK-OCR-006 to TASK-OCR-010 (fr and en); a language without translated name shows its code in upper case; several candidates of one field (barcodes) allow one selection; date values are edited with the date picker; an emptied value is not applied. The sheet has no access to the recognition services or the settings, so a language change cannot call them.

### TASK-OCR-007: Add document recognition action
- **Tier**: M
- **Status**: Done
- **Description**: Add a recognition action to each image or PDF document of the documents section, running recognition, extraction and review, or the empty result message.
- **Requirement refs**: RQ-OCR-001, RQ-OCR-006, RQ-OCR-007
- **ADR refs**: ADR-OCR-001 (DEC-OCR-003, DEC-OCR-007)
- **Acceptance Criteria**:
  - Given an available recognition service and an attached PDF document
  - When the user requests its recognition
  - Then the review sheet opens with the extracted candidates
  - Given a recognition returning no candidate
  - Then the "no value found" message is displayed and the form is unchanged
  - Given an unavailable service or a document that is neither image nor PDF
  - Then no recognition action is displayed
- **Dependencies**: TASK-OCR-002, TASK-OCR-006
- **Assignee**: AI
- **Verification**: `flutter test test/presentation/item_form/recognition/document_recognition_test.dart`: 6 passed, 0 failed, 0 skipped (PDF: 1 PDF recognition, review opens, Apply closes it and the Brand text field shows "Sony"; JPG: image recognition used; empty text and failing service: "No value found", no review; unavailable service and .docx: no action). `flutter analyze`: No issues found. Full suite: 632 passed.
- **Assumptions**: Recognisable images: .jpg .jpeg .png .webp .bmp .gif; a failure is reported like an empty result (RQ-OCR-006); the identification and purchase sections are rebuilt after application (new key) because their text controllers are initialised once; the purchase date is always filled in the form (`acquisitionDate` defaults to today), so its candidate is never preselected (RQ-OCR-005). Deviation: the widget tests of this task were written after the production code, not before (test-first rule).

### TASK-OCR-008: Add photo recognition actions
- **Tier**: M
- **Status**: Done
- **Description**: Add to the item form the text recognition and barcode reading actions on a new camera photo or on an attached photo, without attaching the new photo to the item.
- **Requirement refs**: RQ-OCR-002, RQ-OCR-003, RQ-OCR-006, RQ-OCR-007
- **ADR refs**: ADR-OCR-001 (DEC-OCR-002, DEC-OCR-003, DEC-OCR-007), ADR-MED-001
- **Acceptance Criteria**:
  - Given available services
  - When the user reads a barcode on a new photo
  - Then the review sheet proposes the decoded value as serial number
  - And the item photos are unchanged and the picker file is deleted
  - Given unavailable services
  - Then neither action is displayed
- **Dependencies**: TASK-OCR-003, TASK-OCR-006
- **Assignee**: AI
- **Verification**: `flutter test test/presentation/item_form/recognition/photo_recognition_test.dart`: 4 passed, 0 failed, 0 skipped (barcode on a new camera photo: review opens, after Apply the serial number field shows SN123456, item photos empty, picker file deleted; no barcode: "No value found"; text on an attached photo: 1 image recognition, review opens; unavailable services: no action). `flutter analyze`: No issues found. Full suite: 636 passed. Not verified: camera and ML Kit on a device (TASK-OCR-009).
- **Assumptions**: The actions sit at the top of the identification section; the source sheet lists the camera (when available) and the attached photos; with neither, nothing opens. Test tooling: the camera tests alternate real-time waits (`tester.runAsync`) and pumps until the review or the message appears, because each real file I/O step (read, then delete) resumes only on the next pump; diagnosed with a delegated agent at the user's request, after 3 failures of this check (user lifted the two-failure limit for the session). A `use_build_context_synchronously` warning was fixed by awaiting the camera availability before opening the sheet.

### TASK-OCR-009: Verify recognition on Android device
- **Tier**: M
- **Status**: Not Started
- **Description**: Run the recognition on an Android device: airplane mode, response time on a photo and a single-page PDF, bitmap pixel order, APK size increase.
- **Requirement refs**: RQ-OCR-008, RQ-OCR-009
- **ADR refs**: ADR-OCR-001 (DEC-OCR-004, DEC-OCR-005)
- **Acceptance Criteria**:
  - Given an Android device in airplane mode
  - When 5 photo and 5 single-page PDF recognitions run
  - Then each displays its review or message within 5 seconds
  - And the recognised text of a known sample is correct
- **Dependencies**: TASK-OCR-007, TASK-OCR-008
- **Assignee**: Human
- **Verification**:
- **Assumptions**:

### TASK-OCR-010: Add recognition language setting
- **Tier**: M
- **Status**: Done
- **Description**: Add the nullable `AppSettings.recognitionLanguageCode`, its settings store row and a settings screen choice listing "application language" and the registered recognition languages; the item form opens the review with the language in effect.
- **Requirement refs**: RQ-OCR-010, RQ-OCR-012, RQ-SET-002, RQ-SET-003, RQ-DSN-001, RQ-LNG-001
- **ADR refs**: ADR-OCR-001 (DEC-OCR-009, DEC-OCR-010), ADR-DAT-004, ADR-DSN-001, ADR-LNG-001
- **Acceptance Criteria**:
  - Given default settings
  - Then the recognition language is "application language"
  - When the user selects English and the settings are reloaded from the store
  - Then the recognition language is English
  - Given the settings screen with a test rule set registered for a third language
  - Then the third language is offered
- **Dependencies**: TASK-OCR-004
- **Assignee**: AI
- **Verification**: `flutter test test/data/repositories/recognition_language_setting_test.dart test/presentation/settings`: 21 passed, 0 failed, 0 skipped (default null; English saved and reloaded from the store; back to null removes the row; unknown stored code decoded as null; settings dropdown shows "Application language", selecting English stores `en`, a third registered language "DE" is offered; existing settings tests unchanged). `flutter analyze`: No issues found. Full suite: 626 passed. The review opening with the language in effect is wired by TASK-OCR-007 and TASK-OCR-008.
- **Assumptions**: Stored codes are validated against `RecognitionLanguages.standard`; the dropdown sits under the interface language; the registry is exposed by `recognitionLanguagesProvider` (overridable). `settings_controller.g.dart` regenerated (provider hash, doc comment ID refreshed).
