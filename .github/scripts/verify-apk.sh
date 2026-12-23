#!/usr/bin/env bash
# RQ-NFR-009 / RQ-SGN-001 / ADR-WEB-002 / DEC-WEB-007: fails when an APK is not the expected application version.
# Usage: verify-apk.sh <apk>
# Environment: APPLICATION_ID, APP_LABEL, VERSION_NAME, VERSION_CODE, ANDROID_HOME or BUILD_TOOLS_DIR.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
# shellcheck source=build-tools.sh
. "$here/build-tools.sh"

badging=$("$(build_tools_dir)/aapt2" dump badging "$1")
package=$(grep '^package:' <<<"$badging")
label=$(grep '^application-label:' <<<"$badging" || true)

# Fails unless the package line holds the attribute $1 with the value $2.
# RQ-NFR-009
expect_attribute() {
  grep -qF " $1='$2'" <<<"$package" || fail "APK $1 is not $2: $package"
}

expect_attribute name "$APPLICATION_ID"
expect_attribute versionName "$VERSION_NAME"
expect_attribute versionCode "$VERSION_CODE"
[ "$label" = "application-label:'$APP_LABEL'" ] || fail "APK label is not $APP_LABEL: $label"
echo "APK identity verified: $APPLICATION_ID $VERSION_NAME ($VERSION_CODE), $APP_LABEL"
