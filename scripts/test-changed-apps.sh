#!/usr/bin/env bash
# Test scripts/changed-apps.sh in a temporary repository, with more apps than the 300 files of the GitHub API.
set -euo pipefail

script="$(cd "$(dirname "$0")" && pwd)/changed-apps.sh"
work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT

check() {
  if [[ "$2" != "$3" ]]; then
    echo "FAIL: $1: expected '$2', got '$3'"
    exit 1
  fi
  echo "ok: $1"
}

commit() {
  git -C "${work}/origin" add -A
  git -C "${work}/origin" -c user.name=test -c user.email=test@localhost commit --quiet --message "$1"
  git -C "${work}/origin" rev-parse HEAD
}

git init --quiet "${work}/origin"
git -C "${work}/origin" config uploadpack.allowAnySHA1InWant true
for i in $(seq -w 1 520); do
  mkdir -p "${work}/origin/apps/app${i}/ci"
  echo 1 | tee "${work}/origin/apps/app${i}/Dockerfile" > "${work}/origin/apps/app${i}/ci/main.yaml"
done
first="$(commit first)"

for dir in "${work}"/origin/apps/*/; do echo 2 > "${dir}Dockerfile"; done
bulk="$(commit bulk)"

echo 3 > "${work}/origin/apps/app007/ci/main.yaml"
echo 3 > "${work}/origin/apps/app007/Dockerfile"
rm -r "${work}/origin/apps/app008"
echo 3 > "${work}/origin/apps/README.md"
echo 3 > "${work}/origin/README.md"
small="$(commit small)"

echo 4 > "${work}/origin/README.md"
none="$(commit none)"

# A shallow clone, like the checkout in the workflow
git clone --quiet --depth=1 "file://${work}/origin" "${work}/clone"
cd "${work}/clone"

check "no app changed" "[]" "$("${script}" "${small}" "${none}")"
check "one app, without the removed app and other files" '["app007"]' "$("${script}" "${bulk}" "${none}")"
check "a push with several commits" 519 "$("${script}" "${first}" "${none}" | jq length)"
git fetch --quiet --depth=1 origin "${bulk}"
check "all apps of a bulk change" 520 "$("${script}" "${first}" "${bulk}" | jq length)"
if "${script}" 0000000000000000000000000000000000000000 "${none}" >/dev/null 2>&1; then
  echo "FAIL: an unknown base commit must be an error"
  exit 1
fi
echo "ok: an unknown base commit is an error"
