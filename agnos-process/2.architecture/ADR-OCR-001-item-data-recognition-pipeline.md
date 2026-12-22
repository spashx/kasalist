# ADR-OCR-001: Item data recognition pipeline

## Status
Accepted

## Context
Motivating requirements: RQ-OCR-001 (document text recognition), RQ-OCR-002 (photo text recognition), RQ-OCR-003
(barcode serial number reading), RQ-OCR-004 (item field value extraction), RQ-OCR-005 (candidate review before
application), RQ-OCR-006 (empty result notification), RQ-OCR-007 (recognition action absence outside Android),
RQ-OCR-008 (recognised data confinement), RQ-OCR-009 (recognition response time), RQ-OCR-010 (recognition language
setting), RQ-OCR-011 (recognition language change in review), RQ-OCR-012 (recognition language extensibility). Builds on ADR-MED-001 (media
acquisition), ADR-MED-002 (encrypted media store, DEC-MED-007, DEC-MED-011), ADR-OBJ-002 (item edit interface),
ADR-LNG-001 (localisation), ADR-DAT-004 (settings store, DEC-DAT-013) and the design system ADR-DSN-001 (RQ-DSN-001) for the review screen.

Forces, verified in session OCR:
- Primary platforms are Windows and Android (RQ-NFR-001). The application declares no INTERNET permission
  (`android/app/src/main/AndroidManifest.xml`) and keeps every media file encrypted (RQ-SEC-003, RQ-SEC-004).
- pub.dev, 2026-12-18: `google_mlkit_text_recognition` 1.0.3 and `google_mlkit_barcode_scanning` 1.0.3 declare the
  platforms android and ios only, and require Dart ^3.12.0 and Flutter >= 3.44.0; the project declares Dart ^3.11.3.
  Their Android build files depend on `com.google.mlkit:text-recognition:16.0.1` and
  `com.google.mlkit:barcode-scanning:17.3.0`, the artifacts that bundle the model in the APK (Latin script only by
  default, per the plugin README).
- `google_mlkit_image_labeling` 1.0.3 depends on `com.google.mlkit:linkfirebase` (its Android build file).
- `InputImage.fromBitmap` (google_mlkit_commons) takes raw pixels in memory; `InputImage.fromFilePath` takes a file.
- maven.google.com, inspected in session OCR: the `text-recognition` 16.0.1 archive holds its models
  (`assets/mlkit-google-ocr-models/.../Latn_ctc/...`) and `barcode-scanning` 17.3.0 holds its models
  (`assets/mlkit_barcode_models/*.tflite`); neither manifest declares a permission. Their transitive dependency
  `com.google.mlkit:common` 18.11.0 pulls `com.google.android.datatransport:transport-backend-cct` 2.3.3, whose
  manifest declares `INTERNET` and `ACCESS_NETWORK_STATE`, and `transport-runtime` 2.2.6, which declares
  `ACCESS_NETWORK_STATE`. Purpose of this transport (usage logging to Google): not verified, Google documentation
  not reachable from the session.
- `pdfx` 2.11.1 declares android and windows, opens a document from bytes (`PdfDocument.openData`) and renders a
  page to image bytes (`page.render`).
- Item categories proposed by the form are `predefinedCategories(l10n)` (12 localised entries,
  `lib/presentation/common/enum_labels.dart`) plus the categories already used in the inventory.
- The text recognizer takes a script (`TextRecognizer(script: TextRecognitionScript.latin)`, plugin README), not a
  language: the recognition language can only steer the interpretation of the text (labels, date order, amount
  format, keywords), not the engine.
- Settings are one string row per `AppSettings` field; adding a setting needs no migration (DEC-DAT-013). The
  application languages are `SupportedLanguages.codes` = en, fr (`lib/domain/entities/app_settings.dart`).

## Decision

### DEC-OCR-001: ML Kit bundled text recognizer
- **Statement**: The recognition service SHALL use the `google_mlkit_text_recognition` plugin with its bundled Latin script model for on-device text recognition (RQ-OCR-001, RQ-OCR-002, RQ-OCR-008).
- **Rationale**: Only mature Flutter text recognition plugin found that works offline with a model shipped in the APK; Latin script covers French and English invoices. Evidence: pub.dev metadata and plugin build file read in session OCR.

### DEC-OCR-002: ML Kit bundled barcode scanner
- **Statement**: The recognition service SHALL use the `google_mlkit_barcode_scanning` plugin, all formats enabled, for on-device barcode decoding of a still photo (RQ-OCR-003, RQ-OCR-008).
- **Rationale**: Same toolkit and input type as DEC-OCR-001; a still photo avoids a live camera screen and a camera plugin (user answer of session OCR). Evidence: plugin build file read in session OCR.

### DEC-OCR-003: Platform-gated recognition interfaces
- **Statement**: The domain layer SHALL expose `TextRecognitionService` and `BarcodeReadingService` interfaces with an `isAvailable` flag, bound through Riverpod to the ML Kit implementations on Android and to unavailable implementations elsewhere, for platform gating of every recognition action (RQ-OCR-007).
- **Rationale**: Keeps ML Kit out of the domain and of the Windows build path; widgets read `isAvailable` instead of testing the platform; tests inject fakes (DEC-NFR-007).

### DEC-OCR-004: In-memory bitmap recognition input
- **Statement**: The recognition service SHALL decode the decrypted image bytes read from `MediaStore.read`, and the PDF page images, into raw RGBA pixels in memory and SHALL pass them through `InputImage.fromBitmap`, for recognition without any decrypted image file on disk (RQ-OCR-008, RQ-SEC-004).
- **Rationale**: `exportToTemp` copies (DEC-MED-011) would leave a plaintext file until deletion; memory input removes it. A photo just taken for recognition is read from the picker file, which is deleted after the recognition. Pixel order: the Android side of `google_mlkit_commons` 1.0.3 reads the bytes as R, G, B, A (`InputImageConverter.kt`, `createBitmapFromRawData`, read in session OCR); device confirmation in TASK-OCR-009. PDFs are the exception handled by DEC-OCR-012.

### DEC-OCR-005: First-pages PDF rasterisation
- **Statement**: The recognition service SHALL render with `pdfx` the first 3 pages of a PDF document, longest edge 2000 px, as the recognition input of a PDF (RQ-OCR-001, RQ-OCR-009).
- **Rationale**: One recognition path for scanned and digital PDFs; invoices hold the purchase data on their first pages; the page and size limits bound the time of RQ-OCR-009. The limits are a proposal of session OCR, to confirm by the device measurement of TASK-OCR-009.

### DEC-OCR-006: Rule-based field extractor
- **Statement**: The domain layer SHALL expose a pure-Dart `ItemFieldExtractor` applying the labelled-line patterns, date and amount parsing and per-category keyword table of one `RecognitionLanguageRules` (DEC-OCR-009), for candidate value derivation from a recognised text (RQ-OCR-004, RQ-OCR-011).
- **Rationale**: Deterministic, offline and unit-testable without a device; the extractor holds the algorithm, the language rule set holds the words and formats (marque / brand, modèle / model, n° de série / S/N, total TTC / total, garantie / warranty...). A category candidate is produced only from the keyword table or an exact name match with a proposed category. The review calls the extractor again on the kept text when its language changes (RQ-OCR-011).

### DEC-OCR-007: Candidate review sheet
- **Statement**: The item form SHALL present recognition candidates in a modal review sheet built from design-system tokens, and SHALL apply the confirmed values through one `ItemFormController.applyRecognisedValues` call, for user-controlled pre-filling (RQ-OCR-005, RQ-OCR-006).
- **Rationale**: The form keeps its single source of state (ADR-OBJ-002); values are only drafted, so discard and save keep their current behaviour (RQ-OBJ-013).

### DEC-OCR-009: Registered language rule sets
- **Statement**: The domain layer SHALL expose a `RecognitionLanguageRules` interface (language code, field labels, date order, decimal and thousands separators, category keywords keyed by predefined category) with one implementation per language, English and French, listed in one `RecognitionLanguages` registry that the extractor, the settings screen and the review read, for recognition language extensibility (RQ-OCR-012).
- **Rationale**: Adding a language is one new class, one registry entry, its tests and its translated name; nothing else enumerates languages. Category keywords are keyed by the predefined category identity and resolved to the localised category name by the presentation layer, so a French rule set can propose a category in an English interface.

### DEC-OCR-010: Optional recognition language setting
- **Statement**: The `AppSettings` entity SHALL hold a nullable `recognitionLanguageCode`, null meaning the application language, persisted as one row of the settings store, for the recognition language choice (RQ-OCR-010).
- **Rationale**: Same pattern as `languageCode`; no database migration (DEC-DAT-013); the setting travels in the backup. The language in effect is the setting when it names a registered language, else the resolved application language, else English when the application language has no rule set.

### DEC-OCR-011: Network permission removal
- **Statement**: The Android application manifest SHALL remove with `tools:node="remove"` the `INTERNET` and `ACCESS_NETWORK_STATE` permissions merged from the ML Kit dependencies, for recognised data confinement (RQ-OCR-008).
- **Rationale**: The models are bundled, so the recognition needs no network; without the permission the operating system blocks any socket of the application, whatever a library attempts. Evidence: dependency manifests read on maven.google.com in session OCR. Not verified yet: that the recognition still runs without the permission; TASK-OCR-009 checks it on a device.

### DEC-OCR-012: PDF renderer cache cleanup
- **Statement**: The PDF rasteriser SHALL delete on Android, after each PDF recognition and at each application start, the `*.pdf` files at the root of the application temporary directory and its `pdf_renderer_cache` folder, for removal of the decrypted copies left by `pdfx` (RQ-OCR-008, RQ-SEC-004).
- **Rationale**: On Android, `pdfx` 2.11.1 `openData` writes the bytes to `cacheDir/<random>.pdf` and never deletes it, because `PdfRenderer` needs a file; rendered pages go through `cacheDir/pdf_renderer_cache` (`Messages.kt` lines 202-206 and 359-364, read in session OCR). `getTemporaryDirectory` is `cacheDir` on Android (`path_provider_android` 2.3.1). The application's own temporary files live in the `flutins_tmp` sub-folder (DEC-MED-011), never at the root, so the cleanup touches only `pdfx` files. Never on Windows, where the temporary directory is the user's shared `%TEMP%`. Consequence accepted by the user (session OCR): the decrypted PDF exists in the private cache for the duration of one recognition.

### DEC-OCR-008: Dart SDK constraint raise
- **Statement**: The project SHALL declare the Dart SDK constraint ^3.12.0, Flutter 3.44 or later, for compatibility with the ML Kit plugins (DEC-OCR-001, DEC-OCR-002).
- **Rationale**: Required by the plugin constraints read on pub.dev; no earlier plugin version accepts Dart 3.11 (versions 0.16.0 to 1.0.3 read in session OCR).

## Consequences
- Easier: recognition works offline, keeps the encryption guarantees, and its extraction rules are unit-tested.
- Harder: Windows users get no recognition until a second engine is chosen in a later ADR; the APK grows by the
  bundled models (universal release APK 127.9 MB, against 76.1 MB for the last pre-OCR release APK, session OCR).
- Constrained: the Flutter toolchain of every developer moves to 3.44 or later.
- Constrained: the ML Kit libraries add a network permission to the application (DEC-OCR-011).
- Harder: a decrypted PDF stays in the application private cache during its recognition (DEC-OCR-012).
- Constrained: no code outside `RecognitionLanguages` may list the recognition languages (RQ-OCR-012).
- Harder: on Windows, `pdfx` downloads pdfium from GitHub (bblanchon/pdfium-binaries) at build time and ships it,
  although PDF recognition runs on Android only (`pdfx` windows/CMakeLists.txt, read in session OCR).
- New dependencies: `google_mlkit_text_recognition`, `google_mlkit_barcode_scanning`, `pdfx`.

## Alternatives Considered
- Cloud OCR (Google Cloud Vision, Azure): better accuracy, rejected by the user (session OCR): network access, API
  key, invoices sent to a third party.
- Tesseract through FFI: also covers Windows, rejected for this version: native build per platform and trained data
  files to ship, unproven Flutter integration.
- `google_mlkit_image_labeling` for the product type: rejected by the user (session OCR): generic English labels and
  a Firebase dependency.
- `mobile_scanner` live scanning: rejected by the user (session OCR): new camera screen and plugin.
- PDF text layer extraction (`pdfrx`): rejected: requires Flutter >= 3.50 in its latest version and a second path
  for scanned PDFs.
- `exportToTemp` file input: rejected by DEC-OCR-004.

## Diagram

```mermaid
classDiagram
    class TextRecognitionService {
        <<interface>>
        +bool isAvailable
        +recogniseImage(bytes) RecognisedText
        +recognisePdf(bytes) RecognisedText
    }
    class BarcodeReadingService {
        <<interface>>
        +bool isAvailable
        +readBarcodes(bytes) List~String~
    }
    class MlKitTextRecognitionService
    class MlKitBarcodeReadingService
    class UnavailableRecognitionServices
    class ItemFieldExtractor {
        +extract(text, rules, categories) List~FieldCandidate~
    }
    class RecognitionLanguageRules {
        <<interface>>
        +String languageCode
        +labels
        +dateOrder
        +categoryKeywords
    }
    class EnglishRecognitionRules
    class FrenchRecognitionRules
    class RecognitionLanguages {
        +List~RecognitionLanguageRules~ all
        +effective(settingCode, appLanguageCode) RecognitionLanguageRules
    }
    class AppSettings {
        +String? recognitionLanguageCode
    }
    class FieldCandidate {
        +RecognisedField field
        +String value
    }
    class MediaStore {
        <<interface>>
        +read(storageKey) bytes
    }
    class ItemFormController {
        +applyRecognisedValues(candidates)
    }
    TextRecognitionService <|.. MlKitTextRecognitionService
    TextRecognitionService <|.. UnavailableRecognitionServices
    BarcodeReadingService <|.. MlKitBarcodeReadingService
    BarcodeReadingService <|.. UnavailableRecognitionServices
    ItemFieldExtractor --> FieldCandidate
    ItemFieldExtractor ..> RecognitionLanguageRules
    RecognitionLanguageRules <|.. EnglishRecognitionRules
    RecognitionLanguageRules <|.. FrenchRecognitionRules
    RecognitionLanguages o-- RecognitionLanguageRules
    RecognitionLanguages ..> AppSettings : setting
    MlKitTextRecognitionService ..> MediaStore : bytes
    ItemFormController ..> FieldCandidate
```

```mermaid
sequenceDiagram
    actor User
    participant Form as Item form
    participant Store as MediaStore
    participant OCR as TextRecognitionService
    participant Ext as ItemFieldExtractor
    participant Sheet as Review sheet
    participant Ctrl as ItemFormController
    User->>Form: Recognise document
    Form->>Store: read(storageKey)
    Store-->>Form: decrypted bytes (memory)
    Form->>OCR: recognisePdf / recogniseImage
    OCR-->>Form: recognised text
    Form->>Ext: extract(text, effective rules, categories)
    Ext-->>Form: candidates
    alt no candidate or failure
        Form-->>User: No value found message
    else candidates
        Form->>Sheet: show(candidates, current values)
        opt language changed in review
            User->>Sheet: select another language
            Sheet->>Ext: extract(same text, selected rules, categories)
            Ext-->>Sheet: new candidates
        end
        User->>Sheet: select, correct, confirm
        Sheet->>Ctrl: applyRecognisedValues(selected)
    end
```
