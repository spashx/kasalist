#!/usr/bin/env bash
# RQ-WEB-003 / ADR-WEB-002 / DEC-WEB-009: checks the set of release files, then writes checksums and notes.
# Usage: finalize-assets.sh <release folder> <notes file>
# Environment: TAG, SHA, ANDROID_CERT_SHA256.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
# shellcheck source=build-tools.sh
. "$here/build-tools.sh"

notes=$(realpath -m "$2")
cd "$1"
apk="kasalist-$TAG-android.apk"
zip="kasalist-$TAG-windows-x64.zip"
sums=SHA256SUMS.txt

files=("$apk" "$zip")
for file in "${files[@]}"; do
  [ -s "$file" ] || fail "release file $file is missing"
done
sha256sum "${files[@]}" >"$sums"
[ "$(find . -type f | wc -l)" -eq $((${#files[@]} + 1)) ] || fail "unexpected file in the release folder: $(ls)"

cat >"$notes" <<NOTES
## Installation

| Platform | File | How to install |
|---|---|---|
| Android 8.0 or later | \`$apk\` | Open the file on the device and allow the installation from this source. |
| Windows (64-bit) | \`$zip\` | Extract the archive and run \`kasalist.exe\`. The application is not signed: SmartScreen warns at the first start. |

An Android version installed from a build older than the first release has another signature: make a backup in the
application, uninstall it, install this file, then restore the backup. Uninstalling without a backup deletes the
inventory.

Built from commit $SHA. File checksums: \`$sums\`. SHA-256 of the Android signing certificate:
\`$ANDROID_CERT_SHA256\`.

NOTES
cat "$sums"
