# ADR-WEB-002: Release publication pipeline

## Status
Accepted

## Context
The download links of the website (RQ-WEB-002) need a published GitHub release (RQ-WEB-003). DEC-WEB-005 published it
from the build workflow on a `v*` tag, with two defects:

| Force | Consequence |
|---|---|
| The main build signs the APK with a debug key created at random on each runner (FTR-SGN-001) | An APK published this way could never be updated by the next one (RQ-SGN-001) |
| A tag builds everything a second time | The published binaries are not the ones built and tested on main |
| The signing key is irreplaceable (RQ-SGN-003) | It must reach as few jobs as possible, and none started by a pull request |
| A release is public at once, and its tag is hard to take back | Checks must come before the publication, and a failure must leave nothing public |

The stakeholder asked for a GitHub release made from the build of main (session UXE, 2026-12-23).

## Decision

### DEC-WEB-006: Manual release from main build artifacts
- **Statement**: The workflow `.github/workflows/release.yaml` SHALL use a manual trigger on the main branch and the artifacts of the latest successful "Flutter build" push run of main, or of the run given as input, for release publication without a second build (RQ-WEB-003).
- **Rationale**: The published binaries are the tested ones; version and commit are read from the commit of that run, so tag and files cannot disagree (RQ-NFR-009); a version whose tag or release exists is refused.

### DEC-WEB-007: APK re-signing with apksigner
- **Statement**: The publish job SHALL use `apksigner` to replace the debug signature of the APK by the permanent one, with the v2 and v3 schemes, for in-place Android updates (RQ-SGN-001).
- **Rationale**: Local trial with build-tools 36: same entries and CRC before and after, 16 KB alignment kept, only the certificate changes; `build.gradle.kts` and the build workflow never need the key.

### DEC-WEB-008: Signing key confined to publish job
- **Statement**: The release workflow SHALL expose the four `ANDROID_*` secrets only to the signing step of the publish job, and SHALL compare the certificate obtained with the repository variable `ANDROID_CERT_SHA256`, for key confidentiality and refusal of any other key (RQ-SGN-002, RQ-SGN-003).
- **Rationale**: Passwords pass through the environment, never on a command line; the key file lives in the runner temporary folder and is removed by the script and by an `always()` step; the fingerprint is public, so a variable keeps it readable by the owner.

### DEC-WEB-009: Draft-first publication with GitHub CLI
- **Statement**: The publish job SHALL use the GitHub CLI to create a draft release holding every file, then make it public, for all-or-nothing publication (RQ-WEB-003).
- **Rationale**: A draft is invisible to visitors and creates no tag; the script deletes its draft when a step fails; the CLI is installed on the runner, so the only job with `contents: write` runs no third-party action.

### DEC-WEB-010: Rehearsal on pull requests
- **Statement**: The release workflow SHALL apply the same scripts on the pull requests that change it, with a throwaway key and without publication, for verification before the merge (RQ-WEB-003, RQ-SGN-002).
- **Rationale**: A manual workflow can only be started once merged into main; the rehearsal also checks that a missing key and an unexpected certificate are refused.

## Consequences
- The owner creates the key once and adds four secrets and one variable (`RELEASING.md`); until then every run fails without publishing.
- Publishing a version is one button; a tag pushed by hand starts nothing.
- The logic lives in small scripts under `.github/scripts/`, which can be run on any computer with the Android build-tools.
- Build artifacts expire: an old main build may no longer be publishable.

| Decision | Risk | Mitigation |
|---|---|---|
| DEC-WEB-006 | A build newer than the selected one is still running | Warning naming both commits |
| DEC-WEB-007 | Key lost | Offline copies required by `RELEASING.md`; no technical remedy |
| DEC-WEB-008 | A person with write access to the repository changes the workflow to read the secrets | Review of the pull requests that touch `.github/`; branch protection of main is the owner's choice |
| DEC-WEB-009 | GitHub may refuse the workflow token a tag on an older commit when the workflow files changed since (not verified) | Publish the build of the current main commit |

## Alternatives Considered
- **Release on a `v*` tag (DEC-WEB-005)**: rejected, second build and random signature.
- **Release on every push to main**: rejected, one release per merge and no control of the version by the owner.
- **Release signing in Gradle during the main build**: rejected, the key would be exposed to a job that runs the whole build tool chain and its plugins on every push.
- **`softprops/action-gh-release`**: rejected, third-party code in the only job holding the key and the write permission.

## Diagram

Static view: workflows, scripts and settings (RQ-WEB-003, RQ-SGN-002, RQ-SGN-003).

```mermaid
classDiagram
    class FlutterBuild {
        <<flutter-build.yaml>>
        +artifact kasalist-android
        +artifact kasalist-windows-x64
    }
    class PrepareJob {
        <<release.yaml, read only>>
        +resolve-build.sh
        +package-assets.sh
        +verify-apk.sh
    }
    class RehearseJob {
        <<release.yaml, pull request>>
        +rehearsal-key.sh
        +sign-apk.sh
        +verify-apk.sh
        +finalize-assets.sh
    }
    class PublishJob {
        <<release.yaml, contents write>>
        +sign-apk.sh
        +verify-apk.sh
        +finalize-assets.sh
        +publish-release.sh
    }
    class SigningSettings {
        <<GitHub settings>>
        +4 ANDROID_ secrets
        +variable ANDROID_CERT_SHA256
    }
    class GitHubRelease {
        +tag vX.Y.Z
        +APK, Windows zip, SHA256SUMS.txt
    }
    PrepareJob ..> FlutterBuild : downloads (DEC-WEB-006)
    RehearseJob --> PrepareJob : needs
    PublishJob --> PrepareJob : needs
    PublishJob ..> SigningSettings : reads (DEC-WEB-008)
    PublishJob --> GitHubRelease : publishes (DEC-WEB-009)
```

Dynamic view: publication of a version (RQ-WEB-003, RQ-SGN-001, RQ-SGN-002).

```mermaid
sequenceDiagram
    actor Owner
    participant Prepare as prepare job
    participant Publish as publish job
    participant GitHub
    Owner->>Prepare: Run workflow on main
    Prepare->>GitHub: latest successful main build
    GitHub-->>Prepare: commit, version, artifacts
    alt tag or release already exists
        Prepare-->>Owner: failure, nothing published
    end
    Prepare->>Prepare: zip Windows, verify APK identity
    Prepare->>Publish: prepared files
    Publish->>Publish: sign APK, compare certificate
    alt key missing or other certificate
        Publish-->>Owner: failure, nothing published
    end
    Publish->>Publish: verify signed APK, checksums, notes
    Publish->>GitHub: draft with three files
    Publish->>GitHub: make the draft public
    GitHub-->>Owner: release vX.Y.Z, tag on the built commit
```
