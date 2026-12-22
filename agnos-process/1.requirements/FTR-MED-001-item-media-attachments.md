# FTR-MED-001: Item media attachments

## Overview
Acquisition, storage and lifecycle of the photos and documents attached to an inventory item: photo and
document picking (camera or file system, single or multiple files), gallery edition, main photo choice,
typed proof documents, photo normalisation on import and deletion of the stored files that are no longer
referenced. Requirements RQ-MED-001 to RQ-MED-014, including the reception of files shared by other applications and the file drop on Windows. Encryption of the stored files is covered by FTR-SEC-001.
Legacy: top-level-requirements-ai-reviewed.md v3.0 §2.4, §4.6; top-level-requirements.draft.md §2.4; features-v2.md FEAT-05, FEAT-10, FEAT-15; top-level-requirements-ai-reviewed-implementation-status.md Appendix B, Appendix C ISS-001, ISS-002, ISS-006; functional-analysis-v1.fr.md §1.5, B3, B12

## Stakeholders
- **Owner**: Project stakeholder (product owner)
- **Consumers**: Application user (item owner), item form, item detail view, export pipeline (FTR-EXP-001), backup (FTR-BCK-001)

---

## Functional Requirements

### RQ-MED-001: Photo source selection
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user adds a photo to an item, the application SHALL offer the choice between taking a photo with the device camera and selecting an image from the device file system, the file picker opening by default on the OS-defined user image directory.
- **Rationale**: Lets the user document an item either by capturing it on the spot or by reusing an existing image.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an open item form on a device with a camera
  - When the user adds a photo
  - Then the application offers the options "take a photo" and "select an image from the file system"
  - And the file-system option opens the picker on the OS-defined user image directory
- **Dependencies**: RQ-NFR-002, RQ-NFR-006, ADR-NFR-001, ADR-MED-001, ADR-NFR-003, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-MED-002: Camera option removal without camera
- **Category**: Functional
- **EARS Type**: State-driven
- **Statement**: WHILE no camera is detected on the device, the application SHALL hide the "take a photo" option.
- **Rationale**: Windows devices may have no camera, and an option that cannot work must not be offered.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a device on which no camera is detected
  - When the user adds a photo to an item
  - Then the "take a photo" option is not displayed
  - And the file-system option is displayed
- **Dependencies**: RQ-MED-001, RQ-NFR-002, RQ-NFR-006, ADR-NFR-001, ADR-MED-001, ADR-NFR-003, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-MED-003: Document selection from file system
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user adds a document to an item, the application SHALL let the user select a file from the device file system, the file picker opening by default on the OS-defined user documents directory, accepting any file type and several files at once, and SHALL NOT present a camera option.
- **Rationale**: Proof documents such as invoices are files the user already holds, not pictures to capture.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an open item form on a device with a camera
  - When the user adds a document
  - Then the file picker opens on the OS-defined user documents directory
  - And no camera option is presented
  - And files of any type can be selected, several at once
- **Dependencies**: RQ-NFR-002, RQ-NFR-006, ADR-NFR-001, ADR-MED-001, ADR-NFR-003, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-MED-004: Individual media deletion
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user requests the deletion of an additional photo or of a document of an item, the application SHALL ask for confirmation and remove only that media from the item once confirmed; the main photo SHALL offer no deletion, only replacement.
- **Rationale**: Gives the user a way to remove attached media, which the draft requirements did not provide. Aligned with the code by TASK-MIG-050 (RQ-MIG-008: code > v1.1 checkbox edit mode; DEC-MED-006 superseded by DEC-SCR-010).
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an item form with an additional photo and a document
  - When the user taps Delete on one of them and confirms
  - Then that media is removed from the item
  - And when the user cancels, the media stays
  - And the main photo shows no Delete button
- **Dependencies**: RQ-NFR-002, RQ-NFR-006, ADR-NFR-001, ADR-MED-001, ADR-NFR-003, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-MED-005: Media file deletion with item
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN an item is deleted, the application SHALL delete all media files stored for that item.
- **Rationale**: The first version left the media files of deleted items on disk, accumulating orphan files.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an item with stored photos and documents
  - When the item is deleted
  - Then no media file stored for that item remains on disk
- **Dependencies**: ADR-MED-002

### RQ-MED-006: Unreferenced media file cleanup
- **Category**: Functional
- **EARS Type**: Complex
- **Statement**: WHEN the user saves an item from which media attachments were removed or replaced, the application SHALL delete the corresponding stored files; WHEN the user discards the item form, the application SHALL delete the files imported during that editing session.
- **Rationale**: Removed, replaced or abandoned media files must not remain on disk once no item references them.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an item with a stored photo
  - When the user removes that photo and saves the item
  - Then the stored file of that photo is deleted
  - Given an item form in which the user imported a new document
  - When the user discards the form
  - Then the stored file of that document is deleted
- **Dependencies**: RQ-MED-004, ADR-MED-002

### RQ-MED-007: Imported photo normalisation
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user imports a photo, the application SHALL store it as a JPEG image whose longest edge does not exceed 2560 pixels, encoded with JPEG quality 85, with its orientation corrected.
- **Rationale**: Unresized camera images made stored files heavy, PDF reports large and the item list slow.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a 4000 x 3000 pixel photo whose orientation tag requests a rotation
  - When the user imports it
  - Then the stored image is a JPEG encoded with quality 85
  - And its longest edge is 2560 pixels
  - And its pixels are stored in the corrected orientation
  - Given a file picked as a photo that cannot be decoded as an image
  - When the user imports it
  - Then no media file is stored
  - And the import failure message is shown
- **Dependencies**: RQ-MED-001, ADR-MED-002

### RQ-MED-008: Multi-file picker selection
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL allow the user to select several photos, or several documents, in a single file-system picker operation.
- **Rationale**: The first version imported one file at a time, which made documenting an item slow.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an open item form
  - When the user selects three images in one file-system picker operation
  - Then the three photos are added to the item
  - And the same applies to several documents selected in one operation
- **Dependencies**: RQ-MED-001, RQ-MED-003, RQ-NFR-002, RQ-NFR-006, ADR-SCR-002, ADR-NFR-003, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-MED-009: Main photo designation
- **Category**: Functional
- **EARS Type**: Complex
- **Statement**: The application SHALL allow the user to set any additional photo of an item as its main photo; WHEN the user does so, the application SHALL turn the previous main photo into an additional photo.
- **Rationale**: The first version offered no way to choose which photo represents the item.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an item with a main photo A and an additional photo B
  - When the user sets B as the main photo
  - Then B is the main photo of the item
  - And A is an additional photo of the item
- **Dependencies**: RQ-NFR-002, RQ-NFR-006, ADR-SCR-002, ADR-NFR-003, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-MED-010: Document type assignment
- **Category**: Functional
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL allow the user to assign to each document one type among invoice, warranty, user manual, certificate / appraisal and other, with other as the default, and SHALL display the type next to the document.
- **Rationale**: An insurer expects typed proofs, and the purchase invoice could not be identified among generic documents.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an item to which the user adds a document
  - When the document is added
  - Then its type is "other"
  - When the user sets its type to "invoice"
  - Then the type "invoice" is displayed next to the document
- **Dependencies**: RQ-NFR-002, RQ-NFR-006, ADR-DAT-004, ADR-SCR-002, ADR-EXP-003, ADR-NFR-003, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-MED-011: Orphan media removal at startup
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the application starts and no backup restoration is pending, the application SHALL delete every stored media file that no item references.
- **Rationale**: Recovers the storage left by a crash between a file import and the item save (coded in lib/data/migration/startup_maintenance.dart, RQ-MIG-008 rule 3).
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a stored media file that no item references and no pending restoration
  - When the application starts
  - Then the file is deleted before the main screen is displayed
  - And given a pending restoration marker, when the application starts, no media file is deleted
- **Dependencies**: RQ-MED-006, RQ-BCK-006, RQ-MIG-008, ADR-MED-002

### RQ-MED-012: Photo thumbnail generation
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user imports a photo, the application SHALL store with it a JPEG thumbnail whose longest edge does not exceed 320 pixels, encoded with JPEG quality 80.
- **Rationale**: Keeps list and grid scrolling fluid without decoding full-size photos (coded in lib/data/media/photo_processor.dart, RQ-MIG-008 rule 3).
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a photo of 4000 x 3000 pixels
  - When the user imports it
  - Then a JPEG thumbnail of 320 x 240 pixels encoded with quality 80 is stored with the photo
- **Dependencies**: RQ-MED-007, RQ-MIG-008, ADR-MED-002

---

### RQ-MED-013: Shared file reception
- **Category**: Functional
- **EARS Type**: Complex
- **Statement**: WHILE the application runs on Android, WHEN the user shares image or PDF files to the application from another application, the system SHALL, after access unlocking when the lock is enabled (RQ-SEC-005), let the user choose between a new item and an existing item, and SHALL attach the shared images as photos (RQ-MED-007) and the shared PDF files as documents to that item.
- **Rationale**: Moving an invoice received by e-mail into an item needs several steps through the file system (UX proposal 6, session YOL).
- **Priority**: Should
- **Acceptance Criteria**:
  - Given the application installed on Android and an invoice PDF opened in another application
  - When the user shares the PDF to the application and chooses a new item
  - Then the item creation form opens with the PDF attached as a document
  - Given a shared photo
  - When the user chooses the existing item "Camera"
  - Then the photo is added to the photos of "Camera"
- **Dependencies**: RQ-MED-001, RQ-MED-003, RQ-MED-007, RQ-MED-008, RQ-SEC-005, RQ-NFR-001, RQ-NFR-002, RQ-NFR-006, RQ-DSN-001, ADR-DSN-001, ADR-MED-003

---

### RQ-MED-014: File drop attachment
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHILE the application runs on Windows, WHEN the user drops files onto the item form, the system SHALL attach the dropped image files as photos (RQ-MED-007) and the other dropped files as documents to the item being edited.
- **Rationale**: Dragging files from the file explorer is the natural way to attach files on a desktop (UX proposal 7, session YOL).
- **Priority**: Should
- **Acceptance Criteria**:
  - Given the item form open on Windows
  - When the user drops the files "invoice.pdf" and "front.jpg" onto the form
  - Then "front.jpg" is added to the photos and "invoice.pdf" to the documents of the item
- **Dependencies**: RQ-MED-001, RQ-MED-003, RQ-MED-007, RQ-MED-008, RQ-NFR-001, RQ-NFR-002, RQ-NFR-006, RQ-DSN-001, ADR-DSN-001, ADR-MED-003

---

## Non-Functional Requirements

None
