# Releasing KasaList

<!-- RQ-WEB-003 / RQ-SGN-001 / RQ-SGN-002 / RQ-SGN-003 / ADR-WEB-002 -->

The **Release** workflow (`.github/workflows/release.yaml`) publishes a GitHub release from the binaries that the
"Flutter build" workflow already produced on `main`. Nothing is rebuilt. Only the signature of the Android APK is
replaced by the permanent one, because the build signs it with a random debug key.

A release holds three files:

| File | Content |
|---|---|
| `kasalist-vX.Y.Z-android.apk` | Android application, signed with the permanent key |
| `kasalist-vX.Y.Z-windows-x64.zip` | Windows application, not signed |
| `SHA256SUMS.txt` | Checksums of both files |

## Once: create the signing key

Android installs an update only when it carries the same signature as the installed version. **The key cannot be
replaced**: if it is lost, or if its password is forgotten, users have to uninstall KasaList before installing the
next version.

1. In a folder **outside the repository**, create the key (`keytool` comes with any Java installation and with
   Android Studio). It asks for one password; use a long one made of unaccented letters and digits.

   ```
   keytool -genkeypair -keystore kasalist-release.p12 -storetype PKCS12 -alias kasalist -keyalg RSA -keysize 4096 -validity 10000 -dname "CN=KasaList"
   ```

2. Copy `kasalist-release.p12` to at least two offline places, and keep the password in a password manager. GitHub
   never shows a secret again, so it is not a backup.
3. Read the fingerprint of the certificate: the line `SHA256:` printed by this command. It is not a secret.

   ```
   keytool -list -v -keystore kasalist-release.p12 -alias kasalist
   ```

4. Convert the key file to text.

   - Windows (PowerShell): `[Convert]::ToBase64String([IO.File]::ReadAllBytes("$PWD\kasalist-release.p12")) | Set-Clipboard`
   - Linux: `base64 -w0 kasalist-release.p12`
   - macOS: `base64 -i kasalist-release.p12 | pbcopy`

5. On GitHub, open **Settings > Secrets and variables > Actions** of the repository.

   In the **Secrets** tab, add four repository secrets:

   | Secret | Value |
   |---|---|
   | `ANDROID_KEYSTORE_BASE64` | Text obtained at step 4 |
   | `ANDROID_KEYSTORE_PASSWORD` | Password of the key file |
   | `ANDROID_KEY_ALIAS` | `kasalist` |
   | `ANDROID_KEY_PASSWORD` | Same password (a PKCS12 file has only one) |

   In the **Variables** tab, add one repository variable:

   | Variable | Value |
   |---|---|
   | `ANDROID_CERT_SHA256` | Fingerprint read at step 3, with or without the colons |

Never commit the key file. `.gitignore` excludes `*.p12`, `*.jks`, `*.keystore` and `key.properties` as a safety net.

## For each release

1. Raise `version` in `pubspec.yaml`, for example from `3.1.0+5` to `3.2.0+6`. The number after `+` must always
   increase, otherwise Android refuses the update. The current version can be used for the first release.
2. Merge into `main` and wait until "Flutter build" succeeds on `main`.
3. Open **Actions > Release > Run workflow**, keep the branch `main`, and run it. Leave `run_id` empty to publish the
   latest successful build of `main`. To publish another one, enter the number found in the address of its run.

The workflow creates the tag `vX.Y.Z` on the commit of that build. Do not create the tag by hand.

## When the workflow refuses

In each case below, nothing is published.

| Message | What to do |
|---|---|
| `signing settings missing` | Add the secrets or the variable it names |
| `APK certificate ... differs from the expected one` | The key file or `ANDROID_CERT_SHA256` is not the right one. Do not change the variable just to pass: compare it with the backup of the key first |
| `the APK could not be signed` | Check the alias, both passwords and the text of the key file |
| `vX.Y.Z already exists` | Raise the version, or delete a leftover draft in the Releases page |
| `artifacts of run ... not available` | The build artifacts have expired: start a new build by merging into `main` |
| `a release can only be published from the main branch` | Select `main` in "Run workflow" |

## Rehearsal

A pull request that changes `release.yaml` or `.github/scripts/` runs the same steps on the latest build of `main`,
with a throwaway key and without publishing. It never receives the secrets.
