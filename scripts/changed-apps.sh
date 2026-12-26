#!/usr/bin/env bash
# Print the apps that changed between two commits, as a JSON array.
# Uses git and not the GitHub API: the compare API returns at most 300 files, without an error.
# Usage: scripts/changed-apps.sh <base commit> <head commit>
set -euo pipefail

base="$1"
head="$2"

# The checkout is shallow, so the base commit is usually not there yet
if ! git cat-file -e "${base}^{commit}" 2>/dev/null; then
  git fetch --quiet --no-tags --depth=1 origin "${base}"
fi

files="$(git diff --name-only --no-renames "${base}" "${head}" -- apps)"

# Only app folders that still exist: a removed app cannot be built
while IFS=/ read -r _ app rest; do
  if [[ -n "${rest}" ]] && git cat-file -e "${head}:apps/${app}" 2>/dev/null; then
    printf '%s\n' "${app}"
  fi
done <<< "${files}" | LC_ALL=C sort -u | jq --raw-input . | jq --slurp --compact-output .
