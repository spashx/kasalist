# ADR-NFR-005: Product name change

## Status
Accepted

## Context
The stakeholder renamed the product from "Flutins" to "KasaList" in session YOL (RQ-NFR-008). Every place where
the user reads the product name must change: launcher label, window title, in-app title, about dialog, lock
screen, PDF report, exported file names, website and README. Installed versions must keep their data: an
upgrade over a version named "Flutins" has to find its database, its encryption keys, its media and the user's
backups (RQ-NFR-005, RQ-BCK-002, RQ-SEC-001).

The former name appears in two kinds of places, which the sources read in this session separate:

1. **Displayed text**: `AppConstants.appName` (app bar, about dialog, lock screen, `MaterialApp.title`), the
   localised `appTitle` (PDF report cover and footer through `report_texts_builder.dart`), three other en/fr
   strings, the share subject, the export file prefixes `flutins_report_` / `flutins_export_` / `flutins-backup-`,
   `android:label`, the Windows window title (`windows/runner/main.cpp`) and `FileDescription`, the CI release
   artifact names, the website (texts, title, meta, Open Graph, alt texts, wordmark, screenshots, report sample,
   Open Graph image) and the README.
2. **Identifiers that locate or decode stored data**:
   - Android keeps an application's data, its Keystore entries and its upgrade path under the application id
     `com.spashx.flutins`; a new id would install a second, empty application.
   - The SQLCipher database file `flutins.db`, the secure-storage keys `flutins_db_encryption_key` and
     `flutins_media_encryption_key`, the temporary folder `flutins_tmp` and the backup container identifiers
     (`format` = `flutins-backup`, verifier `flutins-backup-v1`, extension `.flutinsbackup`, DEC-BCK-001) are
     read back by name.
   - On Windows, `path_provider_windows` 2.3.0 builds the application support directory as
     `%APPDATA%\<CompanyName>\<ProductName>` from the executable VERSIONINFO resource, and falls back to the
     executable name only when `ProductName` is missing (`_getApplicationSpecificSubdirectory`).
     `flutter_secure_storage_windows` 3.1.2 (the only version ever locked in `pubspec.lock`) stores its
     DPAPI-encrypted file `flutter_secure_storage.dat` in that same directory; its Credential Manager entry,
     whose name derives from `BINARY_NAME`, is read only with `WindowsOptions(useBackwardCompatibility: true)`,
     which the application never sets. The database (`database_factory.dart`) and the media root
     (`media_paths.dart`) live in that directory too.
   - The Dart package name `flutins` is a build identifier (`package:flutins/` imports, generated code) that the
     user never sees.

The renaming touches UI texts, platform runners, CI and the website: it is cross-cutting (Tier L). ADR-DSN-001
is unaffected: no visual value changes.

## Decision

### DEC-NFR-026: Shared display-name constant for user surfaces
- **Statement**: The application SHALL expose the product name "KasaList" through `AppConstants.appName` and the localised `appTitle` (en and fr) for every user-visible surface, with the Android `android:label`, the Windows window title and `FileDescription`, the website and the README written with the same name.
- **Rationale**: One constant and one localisation key already fed the app bar, about dialog, lock screen and PDF report (grep of `appName` / `appTitle` in `lib/`); changing them renames every in-app surface at once, and `product_identity_test.dart` asserts the platform files.

### DEC-NFR-027: Frozen Windows data-directory identity
- **Statement**: The Windows runner SHALL keep `CompanyName` "com.spashx" and `ProductName` "flutins" in `Runner.rc` for locating the application data directory, while the executable is renamed `kasalist.exe` (`BINARY_NAME`, `InternalName`, `OriginalFilename`).
- **Rationale**: `path_provider_windows` 2.3.0 and `flutter_secure_storage_windows` 3.1.2 derive `%APPDATA%\com.spashx\flutins` from these two values only (source read in `~/.pub-cache`); the executable name is used only when `ProductName` is absent, so renaming it is data-safe whereas renaming `ProductName` would orphan the database, the media and the encryption keys.

### DEC-NFR-028: Frozen technical identifiers for upgrade compatibility
- **Statement**: The application SHALL keep the identifiers that locate or decode stored data under the former name: Dart package `flutins`, Android application id and namespace `com.spashx.flutins`, database file `flutins.db`, secure-storage keys, temporary folder `flutins_tmp`, backup format name, verifier and `.flutinsbackup` extension, website language storage key, SonarCloud project key, and the repository and site URLs.
- **Rationale**: Each of them is read back by name by an installed version, a saved backup, a returning visitor or an external service; none is shown to the user as the product name. A restore of a backup named `flutins-backup-<n>.flutinsbackup` is covered by `backup_service_impl_test.dart`.

### DEC-NFR-029: KasaList prefix for produced file names
- **Statement**: The export services SHALL name new files with the `kasalist` prefix (`kasalist_report_<timestamp>.pdf`, `kasalist_export_<timestamp>.zip`, `kasalist-backup-<n>.flutinsbackup`), and the CI SHALL publish the artifacts and release assets as `kasalist-android-apk`, `kasalist-windows-x64`, `kasalist-<tag>-android.apk` and `kasalist-<tag>-windows-x64.zip`.
- **Rationale**: RQ-NFR-008 requires exported file names to start with "kasalist"; restore never reads the backup file name (`BackupServiceImpl.restore` checks the manifest `format` and verifier, and the restore picker has no extension filter), and the website download links point to `releases/latest`, not to an asset name.

## Consequences
- Every in-app surface, the report and the exported files show "KasaList"; old backups and installed data stay
  readable without any migration code.
- Two names coexist in technical places: the repository, the Dart package, the Android id, the Windows data
  directory `%APPDATA%\com.spashx\flutins` and the backup extension keep "flutins". The README states this.
- The Windows Explorer "Product name" property of `kasalist.exe` still reads "flutins"; Task Manager and the
  window title show `FileDescription` / the title, "KasaList".
- A future change of `CompanyName`, `ProductName` or the Android id needs a data migration and a new decision.
- Occurrences of "flutins" left after the renaming (case-insensitive search outside `build/`, `.dart_tool/`,
  `.git/`, `agnos-process/`), all kept by category:

| Category | Occurrences | Reason kept |
|---|---|---|
| Dart package | `pubspec.yaml` `name: flutins`, `package:flutins/` imports, `FlutinsApp` root widget class, mockito header | Build identifier, never displayed (DEC-NFR-028) |
| Android identity | `applicationId` / `namespace` `com.spashx.flutins`, Kotlin package `com.spashx.flutins`, `AppConstants.packageId` | Upgrade path, data and Keystore (DEC-NFR-028) |
| Windows data directory | `Runner.rc` `ProductName` "flutins"; CMake `project(flutins)` (internal build project, not the executable) | Data directory and DPAPI key file (DEC-NFR-027) |
| Stored data names | `flutins.db`, `flutins_db_encryption_key`, `flutins_media_encryption_key`, `flutins_tmp` | Read back by name (DEC-NFR-028) |
| Backup format | `flutins-backup`, `flutins-backup-v1`, `.flutinsbackup` | Restore of existing backups (DEC-NFR-028, DEC-BCK-001) |
| External services | SonarCloud key `spashx_flutins` (`sonar-project.properties`, `.vscode/settings.json`), repository and site URLs `spashx/flutins`, website language key `flutins.site.language` | Bound to the GitHub repository, the SonarCloud project and visitors' stored choice (DEC-NFR-028) |
| Tests | Legacy-name assertions of `product_identity_test.dart` and `backup_service_impl_test.dart`, temporary test folder names (`flutins_test_`, ...) | Guard the kept identifiers; never shown to a user |
| History | README note "formerly named Flutins" | Describes the renaming |
- The Windows build cannot be run in the Linux session: `Runner.rc` and `CMakeLists.txt` are checked by
  `product_identity_test.dart` and by the Windows job of the CI.

## Alternatives Considered
- **Rename everything, Android id and package included**: rejected, Android would install a separate empty
  application and lose the Keystore key; the Dart package rename would touch every source file for no
  user-visible gain.
- **Rename `ProductName` and migrate the Windows data directory at start-up**: rejected, it needs new migration
  code for the database, media and the DPAPI key file, with a failure mode that loses the key, for a value the
  user only sees in the file properties dialog.
- **Keep `flutins.exe`**: rejected, the executable name is visible in the release archive and Task Manager, and
  path_provider ignores it while `ProductName` is set.
- **Rename the backup extension to `.kasalistbackup`**: rejected, DEC-BCK-001 defines `.flutinsbackup` as the
  container format; two extensions for one format would confuse users holding old backups.

## Diagram

```mermaid
classDiagram
    class AppConstants {
        +appName = "KasaList"
        +packageId = "com.spashx.flutins"
    }
    class AppLocalizations {
        +appTitle = "KasaList"
    }
    class RunnerRc {
        FileDescription = "KasaList"
        OriginalFilename = "kasalist.exe"
        CompanyName = "com.spashx"
        ProductName = "flutins"
    }
    class ExportFileNames {
        kasalist_report_
        kasalist_export_
        kasalist-backup-
    }
    class StoredDataIdentifiers {
        flutins.db
        flutins_db_encryption_key
        flutins_media_encryption_key
        flutins-backup format
        flutinsbackup extension
    }
    class WindowsDataDirectory {
        AppData/com.spashx/flutins
    }
    AppConstants <.. HomeScreen : title
    AppConstants <.. AboutDialog : applicationName
    AppLocalizations <.. ReportTexts : appName
    RunnerRc --> WindowsDataDirectory : CompanyName + ProductName
    WindowsDataDirectory o-- StoredDataIdentifiers
```

```mermaid
sequenceDiagram
    participant User
    participant App as KasaList (kasalist.exe)
    participant PP as path_provider_windows
    participant FS as AppData/com.spashx/flutins
    participant SS as flutter_secure_storage
    User->>App: start after upgrade from Flutins
    App->>PP: getApplicationSupportDirectory()
    PP->>PP: read VERSIONINFO CompanyName, ProductName
    PP-->>App: AppData/com.spashx/flutins
    App->>SS: read flutins_db_encryption_key
    SS->>FS: flutter_secure_storage.dat (DPAPI)
    SS-->>App: existing key
    App->>FS: open flutins.db with PRAGMA key
    App-->>User: window "KasaList" with the former inventory
    User->>App: restore flutins-backup-123.flutinsbackup
    App->>App: check manifest format "flutins-backup" and verifier
    App-->>User: inventory restored
```
