#!/usr/bin/env bash
# RQ-WEB-003 / ADR-WEB-002 / DEC-WEB-006: selects the main build to publish and reads its identity.
# Environment: REPOSITORY, GH_TOKEN, RUN_ID (optional: latest successful run when empty),
#              REHEARSAL (true|false), GITHUB_OUTPUT.
# Outputs: run_id, sha, short_sha, version (3.1.0+5), version_name, version_code, tag.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
# shellcheck source=build-tools.sh
. "$here/build-tools.sh"

WORKFLOW=flutter-build.yaml
BRANCH=main
RUN_FIELDS='[.id, .head_sha, .path, .event, .head_branch, .conclusion // "none"] | @tsv'

run_id="${RUN_ID:-}"
if [ -n "$run_id" ]; then
  [[ "$run_id" =~ ^[0-9]+$ ]] || fail "run_id must be a number"
  run=$(gh api "repos/$REPOSITORY/actions/runs/$run_id" --jq "$RUN_FIELDS")
else
  run=$(gh api "repos/$REPOSITORY/actions/workflows/$WORKFLOW/runs?branch=$BRANCH&event=push&status=success&per_page=1" \
    --jq ".workflow_runs[] | $RUN_FIELDS")
fi
[ -n "$run" ] || fail "no successful run of $WORKFLOW found on $BRANCH"

IFS=$'\t' read -r run_id sha path event branch conclusion <<<"$run"
[ "${path%%@*}" = ".github/workflows/$WORKFLOW" ] || fail "run $run_id is not a run of $WORKFLOW"
if [ "$event" != push ] || [ "$branch" != "$BRANCH" ]; then
  fail "run $run_id is not a push build of $BRANCH"
fi
[ "$conclusion" = success ] || fail "run $run_id did not succeed"

pubspec=$(gh api -H "Accept: application/vnd.github.raw" "repos/$REPOSITORY/contents/pubspec.yaml?ref=$sha")
version=$(awk '/^version:/ {print $2}' <<<"$pubspec" | tr -d '\r')
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+\+[0-9]+$ ]] || fail "pubspec.yaml version is not X.Y.Z+N: $version"
version_name="${version%%+*}"
tag="v$version_name"

head_sha=$(gh api "repos/$REPOSITORY/commits/$BRANCH" --jq .sha)
if [ "$head_sha" != "$sha" ]; then
  echo "::warning::the selected build is commit ${sha::7}, but $BRANCH is now at ${head_sha::7}"
fi

if [ "$REHEARSAL" = true ]; then
  bash "$here/assert-not-released.sh" "$tag" || echo "::notice::the rehearsal goes on, but $tag could not be published"
else
  bash "$here/assert-not-released.sh" "$tag"
fi

{
  echo "run_id=$run_id"
  echo "sha=$sha"
  echo "short_sha=${sha::7}"
  echo "version=$version"
  echo "version_name=$version_name"
  echo "version_code=${version##*+}"
  echo "tag=$tag"
} | tee -a "$GITHUB_OUTPUT"
