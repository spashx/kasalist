#!/usr/bin/env bash
# RQ-WEB-003 / ADR-WEB-002 / DEC-WEB-006: turns the artifacts of the main build into release files.
# The Android APK, still to be signed, is left out of the release folder on purpose.
# Usage: package-assets.sh <artifacts folder> <output folder>
#   <output folder>/main-build.apk    APK of the main build, input of sign-apk.sh
#   <output folder>/release/          Windows zip
# Environment: VERSION (3.1.0+5), SHORT_SHA, TAG.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
# shellcheck source=build-tools.sh
. "$here/build-tools.sh"

artifacts=$(cd "$1" && pwd)
mkdir -p "$2/release"
output=$(cd "$2" && pwd)
suffix="${VERSION:?}-${SHORT_SHA:?}"

apk="$artifacts/kasalist-android-$suffix/kasalist-$suffix.apk"
[ -f "$apk" ] || fail "artifact kasalist-android-$suffix with its APK not found in the main build"
cp "$apk" "$output/main-build.apk"

windows="$artifacts/kasalist-windows-x64-$suffix"
[ -f "$windows/kasalist.exe" ] || fail "artifact kasalist-windows-x64-$suffix with kasalist.exe not found in the main build"
staging=$(mktemp -d)
trap 'rm -rf "$staging"' EXIT
cp -R "$windows" "$staging/kasalist"
(cd "$staging" && zip -q -r -X "$output/release/kasalist-$TAG-windows-x64.zip" kasalist)
ls -l "$output" "$output/release"
