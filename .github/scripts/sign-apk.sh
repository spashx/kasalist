#!/usr/bin/env bash
# RQ-SGN-001 / RQ-SGN-002 / RQ-SGN-003 / ADR-WEB-002 / DEC-WEB-007 / DEC-WEB-008
# Replaces the signature of an APK by the permanent one and checks the certificate obtained.
# Without the key, or with another certificate, it fails and leaves no output APK.
# Usage: sign-apk.sh <input apk> <output apk>
# Environment: ANDROID_KEYSTORE_BASE64, ANDROID_KEYSTORE_PASSWORD, ANDROID_KEY_ALIAS, ANDROID_KEY_PASSWORD,
#              ANDROID_CERT_SHA256, RUNNER_TEMP, ANDROID_HOME or BUILD_TOOLS_DIR.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
# shellcheck source=build-tools.sh
. "$here/build-tools.sh"

input="$1"
output="$2"

missing=()
for name in ANDROID_KEYSTORE_BASE64 ANDROID_KEYSTORE_PASSWORD ANDROID_KEY_ALIAS ANDROID_KEY_PASSWORD ANDROID_CERT_SHA256; do
  [ -n "${!name:-}" ] || missing+=("$name")
done
[ ${#missing[@]} -eq 0 ] || fail "signing settings missing: ${missing[*]} (see RELEASING.md)"

expected=$(printf '%s' "$ANDROID_CERT_SHA256" | tr -d ': \r\n' | tr '[:upper:]' '[:lower:]')
[[ "$expected" =~ ^[0-9a-f]{64}$ ]] || fail "ANDROID_CERT_SHA256 is not a SHA-256 fingerprint"

# Also removed by an always() step of release.yaml.
keystore="${RUNNER_TEMP:?RUNNER_TEMP is not set}/release-keystore"
verified=false
# Removes the key file, and the APK unless its certificate was verified.
# RQ-SGN-002 / RQ-SGN-003
cleanup() {
  rm -f "$keystore"
  [ "$verified" = true ] || rm -f "$output"
}
trap cleanup EXIT

(umask 077 && printf '%s' "$ANDROID_KEYSTORE_BASE64" | tr -d ' \r\n' | base64 --decode >"$keystore") ||
  fail "ANDROID_KEYSTORE_BASE64 is not valid base64"

tools=$(build_tools_dir)
"$tools/apksigner" sign \
  --ks "$keystore" \
  --ks-key-alias "$ANDROID_KEY_ALIAS" \
  --ks-pass env:ANDROID_KEYSTORE_PASSWORD \
  --key-pass env:ANDROID_KEY_PASSWORD \
  --v2-signing-enabled true \
  --v3-signing-enabled true \
  --v4-signing-enabled false \
  --out "$output" \
  "$input" || fail "the APK could not be signed (key file, alias or password)"

report=$("$tools/apksigner" verify --verbose --print-certs "$output") || fail "the signature of the APK is not valid"
for scheme in v2 v3; do
  grep -qE "^Verified using $scheme scheme .*: true$" <<<"$report" || fail "the APK has no $scheme signature"
done

# Every certificate printed must be the expected one.
actual=$(sed -nE 's/^.*certificate SHA-256 digest: ([0-9a-f]{64})$/\1/p' <<<"$report" | sort -u)
[ "$actual" = "$expected" ] || fail "APK certificate ${actual:-unknown} differs from the expected one $expected"

verified=true
echo "APK signed, certificate SHA-256 $actual"
