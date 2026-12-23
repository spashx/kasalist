#!/usr/bin/env bash
# RQ-WEB-003 / ADR-WEB-002 / DEC-WEB-009: publishes the release files, first as a draft, then for everyone.
# Usage: publish-release.sh <release folder> <notes file>
# Environment: REPOSITORY, GH_TOKEN (contents: write), TAG, SHA.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
release="$1"
notes="$2"

bash "$here/assert-not-released.sh" "$TAG"

published=false
# Deletes the draft left by a failure, never a published release.
# RQ-WEB-003
cleanup() {
  [ "$published" = false ] || return 0
  if [ "$(gh release view "$TAG" --repo "$REPOSITORY" --json isDraft --jq .isDraft 2>/dev/null)" = true ]; then
    gh release delete "$TAG" --repo "$REPOSITORY" --yes || echo "::warning::delete the draft $TAG by hand" >&2
  fi
}
trap cleanup EXIT

gh release create "$TAG" "$release"/* \
  --repo "$REPOSITORY" \
  --draft \
  --target "$SHA" \
  --title "KasaList $TAG" \
  --notes-file "$notes" \
  --generate-notes

expected=$(find "$release" -type f | wc -l)
uploaded=$(gh release view "$TAG" --repo "$REPOSITORY" --json assets --jq '.assets | length')
if [ "$uploaded" -ne "$expected" ]; then
  echo "::error::$uploaded of $expected files attached to the draft" >&2
  exit 1
fi

gh release edit "$TAG" --repo "$REPOSITORY" --draft=false --latest
published=true
echo "$TAG published"
