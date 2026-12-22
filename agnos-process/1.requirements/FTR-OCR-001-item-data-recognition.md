# FTR-OCR-001: Item data recognition

## Overview
On-device recognition of item data from the documents and photos of an item, to pre-fill the item form: text
recognition on an attached image or PDF document (invoice, warranty), text recognition on a photo of the device
(brand plate, rating label) and barcode reading of the serial number. Recognised values are proposed field by field
and applied to the form only after the user's review. Android only in this first version; Windows keeps the form
unchanged. The language used to interpret the recognised text follows the application language or a
language chosen in the settings, and can be changed in the review. Requirements RQ-OCR-001 to RQ-OCR-012.
Source: user request of 2026-12-18 (session OCR) and its clarification answers (Android first, on-device processing,
images and PDF, review before application, purchase date included, category from text keywords, barcode decoded
from a photo) and its follow-up request of the same day (recognition language setting: application language or a
specific language, English and French first, extensible, changeable in the review).

## Stakeholders
- **Owner**: Project stakeholder (product owner)
- **Consumers**: Application user (item owner), item form (FTR-OBJ-001), item media attachments (FTR-MED-001),
  settings screen (FTR-SET-001)

---

## Functional Requirements

### RQ-OCR-001: Document text recognition
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user requests a recognition on an image or PDF document attached to the item in the item form, the application SHALL recognise the text of the image, or of the first pages of the PDF up to the page limit set by ADR-OCR-001, on the device.
- **Rationale**: Invoices and warranty documents hold most of the values the user otherwise types by hand.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an item form on Android with an attached invoice in PDF format
  - When the user requests a recognition on this document
  - Then the text of its first pages is recognised
  - And the candidate review of RQ-OCR-005 opens with the values found
  - Given a document that is neither an image nor a PDF
  - Then no recognition action is presented for it
- **Dependencies**: RQ-MED-003, RQ-MED-010, RQ-OCR-004, RQ-OCR-005, ADR-OCR-001, ADR-MED-002

### RQ-OCR-002: Photo text recognition
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user requests a recognition on a photo, taken with the camera or chosen among the photos attached to the item, the application SHALL recognise the text of the photo on the device.
- **Rationale**: The brand, model and serial number are printed on the device itself, on its front or rating label.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an item form on Android
  - When the user takes a photo of a rating label and requests its recognition
  - Then the text of the photo is recognised
  - And the candidate review of RQ-OCR-005 opens with the values found
  - And the photo taken for the recognition is not attached to the item
- **Dependencies**: RQ-MED-001, RQ-OCR-004, RQ-OCR-005, ADR-OCR-001

### RQ-OCR-003: Barcode serial number reading
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user requests a barcode reading on a photo, taken with the camera or chosen among the photos attached to the item, the application SHALL decode the barcodes of the photo on the device and SHALL propose each decoded value as a serial number candidate.
- **Rationale**: The serial number is usually printed as a barcode on the back of the device, and reading it avoids typing errors.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an item form on Android
  - When the user takes a photo of a barcode and requests its reading
  - Then the decoded value is proposed as the serial number in the candidate review of RQ-OCR-005
  - And the photo taken for the reading is not attached to the item
- **Dependencies**: RQ-MED-001, RQ-OCR-005, ADR-OCR-001

### RQ-OCR-004: Item field value extraction
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL derive from a recognised text candidate values for the item name, category, brand, model, serial number, purchase place, purchase price, purchase date and warranty end date, applying the labels, date order, amount format and category keywords of the recognition language in effect (RQ-OCR-010, RQ-OCR-011), the category candidate being taken only among the categories the item form proposes.
- **Rationale**: A raw text is of no use to the user: only values mapped to the item fields can pre-fill the form.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the recognised text of an invoice holding a seller name, a date, a total amount, a product line and a serial number
  - When the values are extracted
  - Then the purchase place, purchase date, purchase price, name, brand, model and serial number candidates hold these values
  - Given a recognised text holding a keyword of a proposed category
  - Then this category is the category candidate
  - Given a recognised text holding no keyword of any proposed category
  - Then no category candidate is produced
  - Given the recognised text of an English invoice dated "12/03/2026" with the recognition language English
  - Then the purchase date candidate is 3 December 2026
- **Dependencies**: RQ-OBJ-001, RQ-LNG-002, RQ-OCR-010, ADR-OCR-001

### RQ-OCR-005: Candidate review before application
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN a recognition or a barcode reading produces at least one candidate value, the application SHALL display a review listing for each candidate its field, its editable value and the current form value, with a selection preselected only when the form field is empty, and SHALL copy into the form only the selected values when the user confirms.
- **Rationale**: Recognition makes errors, and a value the user already entered must never be replaced without consent.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an item form with an empty serial number and a filled brand
  - When a recognition produces a serial number and a brand candidate
  - Then the serial number candidate is selected and the brand candidate is not
  - When the user corrects the serial number value and confirms
  - Then the corrected serial number is copied into the form and the brand is unchanged
  - And nothing is saved before the user saves the form
  - When the user cancels the review
  - Then the form is unchanged
- **Dependencies**: RQ-OBJ-013, RQ-DSN-001, ADR-DSN-001, RQ-LNG-001, ADR-LNG-001, ADR-OCR-001

### RQ-OCR-006: Empty result notification
- **Category**: Functional
- **EARS Type**: Unwanted-behavior
- **Statement**: IF a recognition or a barcode reading produces no candidate value, or fails, THEN the application SHALL display a message stating that no value was found and SHALL leave the form unchanged.
- **Rationale**: The user must know the recognition ran, and a failure must not lose the form data.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an item form on Android
  - When the user requests a barcode reading on a photo without barcode
  - Then a message states that no value was found
  - And the form is unchanged
- **Dependencies**: RQ-LNG-001, ADR-LNG-001, ADR-OCR-001

### RQ-OCR-007: Recognition action absence outside Android
- **Category**: Functional
- **EARS Type**: State-driven
- **Statement**: WHILE the application runs on a platform other than Android, the application SHALL NOT present any recognition or barcode reading action.
- **Rationale**: The on-device recognition libraries chosen by ADR-OCR-001 exist for Android only; an action that cannot run must not be offered.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the application running on Windows
  - When the user opens an item form with an attached image document
  - Then no recognition or barcode reading action is presented
- **Dependencies**: RQ-NFR-001, ADR-OCR-001

### RQ-OCR-010: Recognition language setting
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL let the user choose in the settings the recognition language among "application language", the default, and each supported recognition language, English and French in this version, and SHALL use the chosen language, or the application language for the default, as the recognition language in effect at the opening of each review.
- **Rationale**: A user of the application in French may hold invoices written in English.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the application in French and the recognition language "application language"
  - When a recognition runs
  - Then the French rules interpret the text
  - When the user sets the recognition language to English in the settings
  - And a recognition runs
  - Then the English rules interpret the text
  - And the choice is kept after a restart of the application
- **Dependencies**: RQ-SET-002, RQ-SET-003, RQ-LNG-001, ADR-LNG-001, RQ-DSN-001, ADR-DSN-001, ADR-OCR-001

### RQ-OCR-011: Recognition language change in review
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user selects another recognition language in the candidate review, the application SHALL derive again the candidate values from the same recognised text with the rules of the selected language, without a new recognition and without changing the setting of RQ-OCR-010.
- **Rationale**: The language of a document is known only when the user sees it; changing it must not require leaving the form.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a review opened with the French rules on an English invoice
  - When the user selects English in the review
  - Then the candidates are replaced by those derived with the English rules
  - And no new recognition is run
  - And the recognition language setting is unchanged
- **Dependencies**: RQ-OCR-004, RQ-OCR-005, RQ-OCR-010, ADR-OCR-001

---

## Non-Functional Requirements

### RQ-OCR-008: Recognised data confinement
- **Category**: Non-Functional
- **NFR Type**: Security
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL perform every recognition and barcode reading on the device, without any network request, and SHALL delete each decrypted temporary copy made for it as soon as the recognition ends.
- **Metric**: Network requests issued by a recognition = 0; decrypted temporary copies remaining after a recognition = 0.
- **Measurement Method**: Inspection of the merged Android manifest (no INTERNET permission); unit test of the recognition service asserting the deletion of its temporary copy; recognition run on a device in airplane mode.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an Android device in airplane mode
  - When the user requests a recognition on an attached invoice
  - Then the candidate review opens
  - And no decrypted copy of the invoice remains in the temporary directory
- **Dependencies**: RQ-SEC-003, RQ-SEC-004, ADR-MED-002, ADR-OCR-001

### RQ-OCR-009: Recognition response time
- **Category**: Non-Functional
- **NFR Type**: Performance
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL display the candidate review or the empty result message within 5 seconds of a recognition request on a single photo or a single-page document.
- **Metric**: Time from the recognition request to the review or message display <= 5 s, on an Android 8.0 or later device.
- **Measurement Method**: Manual timing on an Android device, 5 runs on a photo and 5 runs on a single-page PDF invoice; the threshold is a proposal of session OCR, not measured yet.
- **Priority**: Should
- **Acceptance Criteria**:
  - Given an Android device and an attached single-page invoice
  - When the user requests a recognition on it
  - Then the candidate review opens within 5 seconds
- **Dependencies**: RQ-NFR-001, ADR-OCR-001

### RQ-OCR-012: Recognition language extensibility
- **Category**: Non-Functional
- **NFR Type**: Maintainability
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL allow a new recognition language to be added by writing one language rule set and registering it, without change to the field extractor, the settings screen or the candidate review.
- **Metric**: Files changed to add a recognition language = the new rule set, its registration, its tests and the translated language name; changes to the extractor, settings screen and review = 0.
- **Measurement Method**: Unit test iterating over the registered languages (each one offered in the settings and in the review); code review of the change adding a language.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a test rule set registered for a third language
  - When the settings screen and the review are built
  - Then both offer the third language
  - And the extractor applies its rules without code change
- **Dependencies**: RQ-OCR-004, RQ-OCR-010, RQ-OCR-011, ADR-OCR-001
