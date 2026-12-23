#!/usr/bin/env bash
# RQ-SGN-002 / RQ-SGN-003 / ADR-WEB-002 / DEC-WEB-010: creates a throwaway key for the rehearsal, and hands the
# signing settings to the next steps. The real key is never used here.
# Environment: RUNNER_TEMP, GITHUB_ENV.
set -euo pipefail

KEY_ALIAS=rehearsal
keystore="$RUNNER_TEMP/rehearsal-keystore"
trap 'rm -f "$keystore"' EXIT

ANDROID_KEYSTORE_PASSWORD=$(openssl rand -hex 16)
export ANDROID_KEYSTORE_PASSWORD
keytool -genkeypair -keystore "$keystore" -storetype PKCS12 -storepass:env ANDROID_KEYSTORE_PASSWORD \
  -alias "$KEY_ALIAS" -keyalg RSA -keysize 2048 -validity 1 -dname "CN=KasaList rehearsal"
# The fingerprint comes from keytool, not from apksigner, so that both tools are compared.
fingerprint=$(keytool -exportcert -keystore "$keystore" -storepass:env ANDROID_KEYSTORE_PASSWORD -alias "$KEY_ALIAS" |
  sha256sum | cut -d' ' -f1)

{
  echo "ANDROID_KEYSTORE_BASE64=$(base64 -w0 "$keystore")"
  echo "ANDROID_KEYSTORE_PASSWORD=$ANDROID_KEYSTORE_PASSWORD"
  echo "ANDROID_KEY_ALIAS=$KEY_ALIAS"
  echo "ANDROID_KEY_PASSWORD=$ANDROID_KEYSTORE_PASSWORD"
  echo "ANDROID_CERT_SHA256=$fingerprint"
} >>"$GITHUB_ENV"
