# FTR-SGN-001: Android release signing

## Overview
Permanent signing identity of the released Android application, so that a new version installs over the former one
and the user keeps the inventory. Covers RQ-SGN-001 to RQ-SGN-003.

**Implementation state**: pipeline delivered (session UXE, ADR-WEB-002, PLAN-UXE-008), no key created yet. The release
workflow replaces the signature of the main build by the permanent one and refuses to publish without it.

Left to the stakeholder before the first release (RQ-WEB-003), as described in `RELEASING.md`:
1. Create the signing key once and keep offline copies.
2. Add the four `ANDROID_*` secrets and the variable `ANDROID_CERT_SHA256` in GitHub.
3. Run the "Release" workflow. RQ-SGN-001 can only be checked on a device with the second release.

State observed on 2026-12-23:
- `android/app/build.gradle.kts` signs the release build with the `debug` signing configuration.
- The Android Gradle Plugin 8.11.1 (`KeystoreHelper`, `GradleKeystoreHelper` sources) creates a random RSA key in
  `debug.keystore` when that file is absent; `flutter-build.yaml` neither provides nor caches that file.
- Deduced, not tested on two published APKs: each GitHub build carries a different certificate, and Android refuses
  to install one over the other. Uninstalling deletes the inventory unless a backup was made (RQ-BCK-001).

Places changed (ADR-WEB-002):

| Place | Change | Who | State |
|---|---|---|---|
| Signing key | Created once, offline copy kept | Stakeholder | To do |
| GitHub secrets and variable | Key file, alias, passwords, certificate fingerprint | Stakeholder | To do |
| `android/app/build.gradle.kts` | None: the release job signs the APK again (DEC-WEB-007) | - | Unchanged |
| `.github/workflows/release.yaml`, `.github/scripts/` | Signature, certificate check, publication | AI | Done |
| `.github/workflows/flutter-build.yaml` | Release job and `v*` trigger removed | AI | Done |
| `.gitignore` | Key files excluded | AI | Done |
| `RELEASING.md` | Key creation and release procedure | AI | Done |
| Release notes | Backup and one last reinstallation for APKs signed before | AI | Done |

## Stakeholders
- **Owner**: Project stakeholder (product owner), holder of the signing key
- **Consumers**: Users of the Android application; "Release" workflow

---

## Functional Requirements

### RQ-SGN-001: Android update over installed version
- **Category**: Functional
- **EARS Type**: Event-driven
- **Statement**: WHEN the user installs a released APK over an earlier released APK, the Android application SHALL update in place and keep the inventory.
- **Rationale**: Android accepts an update only when both APKs carry the same signing certificate.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given a released APK installed with one item recorded
  - When the APK of the next release is installed over it
  - Then the installation succeeds and the item is still present
- **Dependencies**: RQ-WEB-003, RQ-NFR-008, RQ-BCK-001

### RQ-SGN-002: Release refusal without permanent key
- **Category**: Functional
- **EARS Type**: Unwanted-behavior
- **Statement**: IF the permanent signing key is missing or the APK certificate differs from the expected one, THEN the continuous integration SHALL fail without publishing the GitHub release.
- **Rationale**: An APK published with another certificate could never be updated by the following ones.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given no signing key in the GitHub secrets, or a key whose certificate differs from `ANDROID_CERT_SHA256`
  - When the "Release" workflow runs on main
  - Then it fails and no release is published
- **Dependencies**: RQ-SGN-001, RQ-WEB-003, ADR-WEB-002

---

## Non-Functional Requirements

### RQ-SGN-003: Signing key confidentiality
- **Category**: Non-Functional
- **NFR Type**: Security
- **EARS Type**: Ubiquitous
- **Statement**: The repository SHALL hold neither the signing key nor its passwords, in any commit.
- **Metric**: 0 key file and 0 signing password in the repository history.
- **Measurement Method**: Secret scan of the whole history (gitleaks) and search of key file names in `git log --all`.
- **Priority**: Must
- **Acceptance Criteria**:
  - Given the whole history of the repository
  - When it is scanned for secrets and key files
  - Then none is found
- **Dependencies**: RQ-SGN-001
