# PLAN-OCR-001: Item form recognition pre-fill

## Overview
Delivers the on-device recognition of item data on Android: text recognition of attached documents (image, PDF) and
of photos, barcode reading of the serial number, extraction of candidate field values and their review before they
pre-fill the item form. Windows keeps the form without recognition action.

## References
- **Requirements**: RQ-OCR-001, RQ-OCR-002, RQ-OCR-003, RQ-OCR-004, RQ-OCR-005, RQ-OCR-006, RQ-OCR-007, RQ-OCR-008, RQ-OCR-009, RQ-DSN-001, RQ-LNG-001
- **ADRs**: ADR-OCR-001, ADR-MED-002, ADR-OBJ-002, ADR-DSN-001, ADR-LNG-001

This plan implements the tasks in the format specified below.
---

## Tasks

### TASK-OCR-001: Add recognition dependencies
- **Tier**: L
- **Status**: Not Started
- **Description**: Raise the Dart SDK constraint to ^3.12.0 and add `google_mlkit_text_recognition`, `google_mlkit_barcode_scanning` and `pdfx`; check that the merged Android manifest holds no network permission.
- **Requirement refs**: RQ-OCR-001, RQ-OCR-002, RQ-OCR-003, RQ-OCR-008
- **ADR refs**: ADR-OCR-001 (DEC-OCR-001, DEC-OCR-002, DEC-OCR-005, DEC-OCR-008)
- **Acceptance Criteria**:
  - Given the updated pubspec
  - When `flutter pub get` and `flutter analyze` run
  - Then both succeed and the existing test suite passes
  - Given the Android debug build
  - When its merged manifest is inspected
  - Then it declares no INTERNET permission
- **Dependencies**: None
- **Assignee**: AI (Android build: Human if no Android SDK is available to the agent)
- **Verification**:
- **Assumptions**:

### TASK-OCR-002: Implement text recognition service
- **Tier**: L
- **Status**: Not Started
- **Description**: Add the `TextRecognitionService` domain interface, its ML Kit implementation (in-memory bitmap input, first 3 PDF pages rendered by pdfx) and its unavailable implementation, bound by platform through Riverpod.
- **Requirement refs**: RQ-OCR-001, RQ-OCR-002, RQ-OCR-007, RQ-OCR-008
- **ADR refs**: ADR-OCR-001 (DEC-OCR-001, DEC-OCR-003, DEC-OCR-004, DEC-OCR-005)
- **Acceptance Criteria**:
  - Given a platform other than Android
  - When the service provider is read
  - Then the service reports itself unavailable
  - Given a PDF of 5 pages
  - When it is prepared for recognition
  - Then exactly 3 page images are passed to the recognizer
  - And no file is written to the temporary directory
- **Dependencies**: TASK-OCR-001
- **Assignee**: AI
- **Verification**:
- **Assumptions**:

### TASK-OCR-003: Implement barcode reading service
- **Tier**: M
- **Status**: Not Started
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
- **Verification**:
- **Assumptions**:

### TASK-OCR-004: Implement item field extractor
- **Tier**: M
- **Status**: Not Started
- **Description**: Add the pure-Dart `ItemFieldExtractor` deriving name, category, brand, model, serial number, purchase place, purchase price, purchase date and warranty end date candidates from a recognised text.
- **Requirement refs**: RQ-OCR-004
- **ADR refs**: ADR-OCR-001 (DEC-OCR-006)
- **Acceptance Criteria**:
  - Given the text of a French invoice sample with seller, date, "Total TTC", product line and "N° de série"
  - When the values are extracted
  - Then each of these fields has the expected candidate
  - Given an English rating label sample with "Model" and "S/N"
  - Then the model and serial number candidates hold the label values
  - Given a text with no keyword of any proposed category
  - Then no category candidate is produced
- **Dependencies**: None
- **Assignee**: AI
- **Verification**:
- **Assumptions**:

### TASK-OCR-005: Implement recognised value application
- **Tier**: M
- **Status**: Not Started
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
- **Verification**:
- **Assumptions**:

### TASK-OCR-006: Implement candidate review sheet
- **Tier**: M
- **Status**: Not Started
- **Description**: Add the modal review sheet listing each candidate with its field, editable value, current form value and selection, built from design-system tokens and localised in French and English.
- **Requirement refs**: RQ-OCR-005, RQ-OCR-006, RQ-DSN-001, RQ-LNG-001
- **ADR refs**: ADR-OCR-001 (DEC-OCR-007), ADR-DSN-001, ADR-LNG-001
- **Acceptance Criteria**:
  - Given candidates for an empty serial number and a filled brand
  - When the sheet opens
  - Then the serial number is selected and the brand is not
  - When the user corrects the serial number and confirms
  - Then the sheet returns only the corrected serial number
  - And the raw visual literal check test of DEC-DSN-003 passes
- **Dependencies**: TASK-OCR-005
- **Assignee**: AI
- **Verification**:
- **Assumptions**:

### TASK-OCR-007: Add document recognition action
- **Tier**: M
- **Status**: Not Started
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
- **Verification**:
- **Assumptions**:

### TASK-OCR-008: Add photo recognition actions
- **Tier**: M
- **Status**: Not Started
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
- **Verification**:
- **Assumptions**:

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
