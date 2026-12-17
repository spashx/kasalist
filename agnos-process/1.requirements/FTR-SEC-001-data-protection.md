# FTR-SEC-001: Data protection

## Overview
Protection of the inventory data held on the device: device-bound encryption key managed by the OS
keystore, private storage location of the database and media files with relocation of the files of a
previous version, encryption of media files at rest, confinement of decrypted copies to a purged
temporary directory, and an optional application lock based on device authentication.
Requirements RQ-SEC-001 to RQ-SEC-005. Database encryption itself is RQ-DAT-002 (FTR-DAT-001).
Legacy: top-level-requirements-ai-reviewed.md v3.0 §3.3 (with v2.0 amendment), §4.1, §4.9, Appendix A #12, #16; top-level-requirements.draft.md §3; features-v2.md FEAT-01, FEAT-11, FEAT-13; top-level-requirements-ai-reviewed-implementation-status.md Appendix B, Appendix C REV-D1..D12; functional-analysis-v1.fr.md B4, §3.15, §5 Lot 2

## Stakeholders
- **Owner**: Project stakeholder (product owner)
- **Consumers**: Application user (item owner), OS keystore, OS device authentication (biometrics, device credential), data layer (FTR-DAT-001), media pipeline (FTR-MED-001), export (FTR-EXP-001), backup (FTR-BCK-001), settings screen (FTR-SET-001)

---

## Functional Requirements

### RQ-SEC-005: Access locking by device authentication
- **Category**: Functional
- **EARS Type**: Complex
- **Statement**: WHERE the device supports biometric or device-credential authentication, the application SHALL offer an optional app lock, disabled by default; WHILE the app lock is enabled, the application SHALL require a successful authentication at launch and whenever the application returns to the foreground after more than 60 seconds in the background.
- **Rationale**: The inventory reveals which valuables a household owns, where they are and their serial numbers, so the user may want to restrict access to it.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a device that supports biometric or device-credential authentication and a fresh installation
  - When the user opens the settings
  - Then the app lock is offered and disabled
  - Given the app lock enabled
  - When the application is launched
  - Then no inventory content is shown before a successful authentication
  - Given the app lock enabled and the application in the background
  - When the application returns to the foreground after 61 seconds
  - Then a successful authentication is required
  - When the application returns to the foreground after 30 seconds
  - Then no authentication is required
  - Given a device that supports neither biometric nor device-credential authentication
  - When the user opens the settings
  - Then the app lock cannot be enabled
- **Dependencies**: RQ-SEC-001, RQ-NFR-002, RQ-NFR-006, ADR-SEC-001, ADR-NFR-003, DEC-DOS-004, RQ-DSN-001, ADR-DSN-001

### RQ-SEC-006: App lock activation authentication
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user enables the app lock from the settings screen, the application SHALL enable it only after a successful device authentication, and WHEN the user disables it, the application SHALL disable it without authentication.
- **Rationale**: Prevents enabling a lock that the user cannot open on this device (coded in lib/presentation/settings/settings_screen.dart, RQ-MIG-008 rule 3).
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the app lock disabled
  - When the user enables it and the device authentication fails
  - Then the app lock stays disabled
  - And when the user enables it and the authentication succeeds, the app lock is enabled
- **Dependencies**: RQ-SEC-005, RQ-SET-001, RQ-MIG-008, ADR-SEC-001

### RQ-SEC-007: Lock persistence after failed authentication
- **Category**: Functional
- **EARS Type**: Unwanted-behavior
- **Statement**: IF the device authentication of the lock screen fails or is cancelled, THEN the application SHALL stay locked and SHALL offer a new unlock attempt.
- **Rationale**: The inventory content must never be shown without a successful authentication (coded in lib/presentation/app_lock/app_lock_controller.dart and lock_screen.dart, RQ-MIG-008 rule 3).
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the lock screen displayed
  - When the user cancels the device authentication
  - Then the lock screen stays displayed with its unlock action
- **Dependencies**: RQ-SEC-005, RQ-MIG-008, ADR-SEC-001

---

## Non-Functional Requirements

### RQ-SEC-001: Encryption key exposure outside keystore
- **Category**: Non-Functional
- **NFR Type**: Security
- **EARS Type**: Complex
- **Statement**: The application SHALL use a device-specific, automatically generated encryption key, transparent to the user and managed by the OS keystore; WHILE the optional app lock (RQ-SEC-005) is disabled, the application SHALL NOT require any authentication screen at launch.
- **Metric**: Key generated on first launch with 0 user interaction; key stored only in the OS keystore (0 copy in application files or database); 0 authentication screen at launch while the app lock is disabled
- **Measurement Method**: Unit tests of the keystore service (`test/data/keystore/keystore_service_test.dart`); inspection of the application files for key material; launch test with the app lock disabled
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a first launch on a device
  - When the application starts
  - Then an encryption key is generated without any user input and stored in the OS keystore
  - And no authentication screen is displayed
  - Given an existing key in the OS keystore and the app lock disabled
  - When the application is launched again
  - Then the same key is used
  - And no authentication screen is displayed
- **Dependencies**: RQ-SEC-005, ADR-NFR-001, ADR-NFR-002, ADR-DAT-001, ADR-BCK-001, ADR-SEC-001

### RQ-SEC-002: Private-directory data file ratio
- **Category**: Non-Functional
- **NFR Type**: Security
- **EARS Type**: Complex
- **Statement**: The application SHALL store the database file and all media files in the application-private support directory of the operating system, not in the user's Documents folder; WHEN files from a previous version exist in the former location at the first launch after the upgrade, the application SHALL move them to the new location.
- **Metric**: 100 % of database and media files located under the application-private support directory; 0 application data file left in the former location after the first launch following the upgrade
- **Measurement Method**: Unit tests of the media paths, legacy storage migrator and startup maintenance (`test/data/media/media_paths_test.dart`, `test/data/migration/legacy_storage_migrator_test.dart`, `test/data/migration/startup_maintenance_test.dart`); file-system inspection after an upgrade on Windows and Android
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a fresh installation
  - When the user creates an item with a photo
  - Then the database file and the photo file are located in the application-private support directory
  - And nothing is written in the user's Documents folder
  - Given a database file and media files of a previous version in the former location
  - When the upgraded application is launched for the first time
  - Then these files are found in the application-private support directory
  - And they no longer exist in the former location
- **Dependencies**: RQ-DAT-001, ADR-DAT-004, ADR-MED-002

### RQ-SEC-003: Encrypted media file ratio
- **Category**: Non-Functional
- **NFR Type**: Security
- **EARS Type**: Complex
- **Statement**: The application SHALL encrypt every stored media file with AES-256-GCM using a device-specific key held in the OS keystore; WHEN plaintext media files from a previous version exist at the first launch after the upgrade, the application SHALL encrypt them.
- **Metric**: 100 % of stored media files encrypted with AES-256-GCM; 0 plaintext media file in storage after the first launch following the upgrade
- **Measurement Method**: Unit tests of the media cipher, encrypted media store and legacy storage migrator (`test/data/media/media_cipher_test.dart`, `test/data/media/encrypted_media_store_test.dart`, `test/data/migration/legacy_storage_migrator_test.dart`); inspection of stored files for image or PDF signatures
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a photo imported by the user
  - When its stored file is read without the media key
  - Then the content is not a readable image
  - And decrypting it with the device media key held in the OS keystore returns the image
  - Given plaintext media files of a previous version
  - When the upgraded application is launched for the first time
  - Then every one of these files is stored encrypted
- **Dependencies**: RQ-SEC-001, RQ-SEC-002, ADR-MED-002, ADR-SEC-001

### RQ-SEC-004: Decrypted media copy leakage
- **Category**: Non-Functional
- **NFR Type**: Security
- **EARS Type**: Complex
- **Statement**: The application SHALL write decrypted copies of media, needed for export, sharing or opening, only in a dedicated temporary directory; WHEN the application starts, the application SHALL empty that directory.
- **Metric**: 0 decrypted media copy written outside the dedicated temporary directory; 0 file left in that directory after application start
- **Measurement Method**: Unit tests of the media paths, encrypted media store, export services and startup maintenance (`test/data/media/media_paths_test.dart`, `test/data/media/encrypted_media_store_test.dart`, `test/data/services/pdf_export_service_impl_test.dart`, `test/data/services/zip_export_service_impl_test.dart`, `test/data/migration/startup_maintenance_test.dart`)
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an item with a document
  - When the user opens, shares or exports that document
  - Then its decrypted copy is written only in the dedicated temporary directory
  - Given files left in the dedicated temporary directory by a previous run
  - When the application starts
  - Then the dedicated temporary directory is empty
- **Dependencies**: RQ-SEC-003, ADR-NFR-004, ADR-MED-002, ADR-EXP-003
