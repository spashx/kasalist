#!/usr/bin/env bash
# RQ-SGN-002 / RQ-NFR-009 / ADR-WEB-002: functions shared by the release scripts. Sourced, not run.

# Prints the build-tools folder: BUILD_TOOLS_DIR when set, else the newest stable one of ANDROID_HOME.
# RQ-SGN-002
build_tools_dir() {
  if [ -n "${BUILD_TOOLS_DIR:-}" ]; then
    printf '%s\n' "$BUILD_TOOLS_DIR"
    return
  fi
  local version
  version=$(find "${ANDROID_HOME:?ANDROID_HOME is not set}/build-tools" -mindepth 1 -maxdepth 1 -printf '%f\n' |
    grep -E '^[0-9]+(\.[0-9]+)*$' | sort -V | tail -1)
  printf '%s\n' "$ANDROID_HOME/build-tools/$version"
}

# Prints a GitHub error annotation and stops the script.
# RQ-SGN-002
fail() {
  echo "::error::$1" >&2
  exit 1
}
