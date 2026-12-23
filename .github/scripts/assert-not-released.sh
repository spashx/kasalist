#!/usr/bin/env bash
# RQ-WEB-003 / ADR-WEB-002 / DEC-WEB-006: fails when the tag or the release of a version already exists.
# Usage: assert-not-released.sh <tag>      Environment: REPOSITORY (owner/name), GH_TOKEN.
set -euo pipefail

tag="$1"
refs=$(gh api "repos/$REPOSITORY/git/matching-refs/tags/$tag" --jq '.[].ref')
releases=$(gh api --paginate "repos/$REPOSITORY/releases" --jq '.[].tag_name')

if grep -qxF "refs/tags/$tag" <<<"$refs" || grep -qxF "$tag" <<<"$releases"; then
  echo "::error::$tag already exists (tag, release or draft). Raise the version in pubspec.yaml, or delete a leftover draft." >&2
  exit 1
fi
