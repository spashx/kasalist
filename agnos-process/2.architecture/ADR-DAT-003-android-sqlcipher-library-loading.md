# ADR-DAT-003: Android SQLCipher library loading

## Status
Accepted

## Context
Motivating requirements: RQ-DAT-002 (encrypted database), RQ-NFR-001 (Android target). Related decisions:
DEC-DAT-001 (Drift), DEC-DAT-002 (SQLCipher).

Observed failure: the Android release build (`flutter build apk --release`) crashed at startup with
`dlopen failed: library "/data/data/com.spashx.flutins/lib/libsqlite3.so" not found`, inside
`database_factory.dart` where `NativeDatabase.createInBackground` initialises the SQLite FFI binding.

Root cause, two compounding issues:
1. Isolate boundary. `createInBackground` spawns a background Dart isolate in which the `sqlite3` FFI bindings
   call `dlopen("libsqlite3.so")` by default, while `sqlcipher_flutter_libs` ships `libsqlcipher.so`. Isolates
   do not share global memory: an `open.overrideFor()` call in the main isolate is invisible to the background
   isolate.
2. Bare `dlopen` failure. With `extractNativeLibs=false` (default for release builds targeting API 23+), native
   libraries stay compressed inside the APK, so a bare `dlopen("libsqlcipher.so")` can fail. The fallback is the
   absolute path `/data/data/<packageId>/lib/libsqlcipher.so`, the package identifier being read from
   `/proc/self/cmdline` (same pattern as `package:sqlite3` for `libsqlite3.so`).

Note: `applyWorkaroundToOpenSqlite3OnOldAndroidVersions()` of `sqlcipher_flutter_libs` <= 0.6.x no longer exists;
from v0.7.0 the package is a tombstone and the API is `open.overrideFor()` from `package:sqlite3/open.dart`.

Why it was not caught earlier: unit and widget tests run against the `sqlite3_flutter_libs` stub on the Windows
test host, which never exercises the Android native-library resolution; the release APK was the first run on a
real Android device.

## Decision

### DEC-DAT-009: Background isolate library override
- **Statement**: The database factory SHALL apply `open.overrideFor(OperatingSystem.android, openSqlcipherLibrary)` through the `isolateSetup` callback of `NativeDatabase.createInBackground` for loading `libsqlcipher.so` inside the background isolate.
- **Rationale**: The override must run in the same isolate that calls `dlopen`; `isolateSetup` runs there before the database is opened. Evidence: crash analysis of the release APK, fixed in `lib/data/database/database_factory.dart` (`_overrideSqliteLibraryForAndroid`, `openSqlcipherLibrary` with `/proc/self/cmdline` fallback).

## Consequences
- Positive: the application starts on Android and opens the SQLCipher database; the Windows path is unaffected
  (`isolateSetup` is `null` off Android); no new dependency (`sqlite3` is already transitive through `drift`).
- Constraints: `openSqlcipherLibrary` and `_overrideSqliteLibraryForAndroid` must stay top-level functions (not
  closures) so that Dart can send them to the isolate. Any second database factory on Android must pass the same
  `isolateSetup`. Calling `open.overrideFor` more than once per isolate is harmless but redundant.
- Testing: `test/data/database/database_factory_test.dart` (RQ-DAT-002) checks on a non-Android host that
  `openSqlcipherLibrary()` throws `ArgumentError` (rethrow branch) and not `FileSystemException` (the
  `/proc/self/cmdline` fallback is not entered).
- Verification: rebuild the release APK, install on a device, confirm startup without `dlopen` crash.

## Alternatives Considered
- `open.overrideFor()` in the main isolate: rejected, invisible to the background isolate (first failure).
- `applyWorkaroundToOpenSqlite3OnOldAndroidVersions()`: rejected, removed from `sqlcipher_flutter_libs` >= 0.7.0.
- Bare `dlopen("libsqlcipher.so")` without fallback: rejected, fails when native libraries are not extracted
  (second failure).

## Diagram

```mermaid
classDiagram
    class DatabaseFactory {
        <<library database_factory.dart>>
        +createEncryptedDatabase(String encryptionKey) Future~AppDatabase~
        +openSqlcipherLibrary() DynamicLibrary
        -_overrideSqliteLibraryForAndroid() void
    }
    class NativeDatabase {
        +createInBackground(File file, isolateSetup, setup) QueryExecutor
    }
    class OpenDynamicLibrary {
        <<sqlite3 open>>
        +overrideFor(OperatingSystem os, loader) void
    }
    class AppDatabase
    DatabaseFactory --> NativeDatabase : creates executor
    DatabaseFactory --> OpenDynamicLibrary : registers loader
    DatabaseFactory --> AppDatabase : returns
```

```mermaid
sequenceDiagram
    participant App as main()
    participant F as database_factory.dart
    participant BG as Background isolate
    participant O as sqlite3 open
    App->>F: createEncryptedDatabase(key)
    F->>BG: NativeDatabase.createInBackground(isolateSetup: _overrideSqliteLibraryForAndroid)
    BG->>BG: isolateSetup()
    BG->>O: open.overrideFor(android, openSqlcipherLibrary)
    BG->>O: open sqlite
    O->>O: openSqlcipherLibrary()
    alt bare dlopen succeeds
        O->>O: DynamicLibrary.open('libsqlcipher.so')
    else extractNativeLibs=false
        O->>O: read /proc/self/cmdline -> packageId
        O->>O: DynamicLibrary.open('/data/data/<id>/lib/libsqlcipher.so')
    end
    O-->>BG: DynamicLibrary
    BG->>BG: setup(): PRAGMA key
    BG-->>F: database ready
    F-->>App: AppDatabase
```

Legacy: ADR-015 (D-15-1)
