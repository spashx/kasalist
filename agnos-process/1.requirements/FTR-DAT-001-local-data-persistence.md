# FTR-DAT-001: Local data persistence

## Overview
Storage of the application data in a local SQLite database, encrypted by default. Requirements
RQ-DAT-001 and RQ-DAT-002. The encryption key is RQ-SEC-001 and the location of the database file is
RQ-SEC-002 (FTR-SEC-001); schema migration is RQ-NFR-005 (FTR-NFR-001).
Legacy: top-level-requirements-ai-reviewed.md v3.0 §3.2; top-level-requirements.draft.md §3 item 2; top-level-requirements-ai-reviewed-implementation-status.md Appendix B, Appendix C ISS-003; functional-analysis-v1.fr.md B4

## Stakeholders
- **Owner**: Project stakeholder (product owner)
- **Consumers**: Repositories of the data layer, every feature that reads or writes inventory data, settings store (FTR-SET-001), backup (FTR-BCK-001)

---

## Functional Requirements

None

---

## Non-Functional Requirements

### RQ-DAT-001: Local data record storage ratio
- **Category**: Non-Functional
- **NFR Type**: Portability
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL store all application data records (items, tags, custom properties, settings) in a local SQLite3 database, media files being stored as files outside the database (RQ-SEC-002).
- **Metric**: 100 % of application data records persisted in one local SQLite3 database file on the device; 0 media file content in the database; 0 remote storage access
- **Measurement Method**: Database tests on an in-memory SQLite3 database (`test/helpers/test_database.dart`, `test/data/database/app_database_migration_test.dart`); inspection of the data layer for any storage other than the local database
- **Priority**: Must
- **Acceptance Criteria**:
  - Given an item with tags and custom properties saved by the user
  - When the application is restarted without network access
  - Then the item, its tags and its custom properties are read back from the local SQLite3 database
- **Dependencies**: RQ-SEC-002, ADR-NFR-001, ADR-DAT-001

### RQ-DAT-002: Encrypted database content ratio
- **Category**: Non-Functional
- **NFR Type**: Security
- **EARS Type**: Ubiquitous
- **Statement**: The application SHALL encrypt the SQLite3 database by default.
- **Metric**: 100 % of the database file content encrypted; opening the file without the key fails in 100 % of attempts
- **Measurement Method**: Database factory tests (`test/data/database/database_factory_test.dart`); attempt to open the database file with a plain SQLite3 client without the key on Windows and Android
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a fresh installation with no user configuration
  - When the application creates its database
  - Then the database file is encrypted
  - And a plain SQLite3 client cannot read it without the key
- **Dependencies**: RQ-DAT-001, RQ-SEC-001, ADR-NFR-001, ADR-DAT-001, ADR-DAT-003, ADR-MED-002, ADR-SEC-001
