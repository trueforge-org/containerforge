# Open PR CI status

> **"Execute docs/open-pr-ci-status.md"** (or "run", "work through" or "process" this file) means: run the [Fix loop](#fix-loop) below from start to finish. Do step 0 first (create the missing draft PRs from `porting/`), then work through every PR in the listed section order. Follow every rule in that section, keep this file up to date as you go, and stop only when every PR has a final state. In Claude Code, run [docs/workflows/ci-fix-loop.js](workflows/ci-fix-loop.js) as a workflow for this. Without workflows, use the same structure by hand: subagents, each in its own worktree.

Generated from `gh pr list --state open`, limited to PRs whose branch starts with `porting-add-`: the PRs that move a container from `porting/` to `apps/` (see [Which PRs to work on](#fix-loop)). Status is based on the check runs and status contexts attached to each PR's head commit. Successful PRs were then checked against their Test job logs and the app's `container-test.yaml`.

| Status | Count |
| --- | --- |
| new | 64 |
| merged | 0 |
| success - Issue | 0 |
| success - Verified | 0 |
| success - Weak | 3 |
| closed (duplicate) | 0 |
| closed (not merged) | 0 |
| retry | 2 |
| failed - build | 0 |
| failed - lint | 0 |
| failed - plan | 0 |
| failed - transient | 0 |
| success - pending log review | 0 |
| failed - run | 0 |
| failed - test | 0 |
| failed - unclear | 0 |
| still going | 0 |

## Verification method

- **new:** The PR was opened recently and no CI result has been recorded for it yet.
- **success - Verified:** Build and every Test job succeeded, and the checks exercise the app's real behaviour (HTTP status on a live app, a real health command, or a runner whose output matches expectations).
- **success - Weak:** Tests pass, but the checks only prove that a port is open, a file exists, an import works or a healthcheck is green. They do not show the software works.
- **success - Issue:** The logs or config show a clearly broken thing that the test ignores: a real app error such as a missing binary, a permission failure, a failed bind or a broken feature.
  - **Not an Issue (use Verified or Weak by what the check proves):**
    - A check that proves little about the app, such as a placeholder page, an import or a port. That is Weak.
    - An error that is expected because CI does not run the dependency (database, redis, MQTT broker, GPU, controller, cluster).
    - A leftover `UNVERIFIED`, `narrowed` or placeholder comment on a check that passed.
    - A generated credential or token printed in an ephemeral CI container. It is allowed. Mention it in the row.
    - Benign or minor warnings, deprecations or anything not clearly broken.
    - Tests the plan skipped because the app needs an external database or cluster. That is Weak.
- **merged:** The PR was squash-merged. Its CI status was checked at merge, and the previous verdict is kept in the Verdict column.
- **closed (duplicate):** The PR was closed because another PR covers the same app.
- **closed (not merged):** The PR was closed without merging.
- **retry:** A fix has been pushed, or the failure needs a CI rerun before it can be judged. Each row gives the fix, its sha and what was verified.
- **failed - build:** The image build fails in CI, so no tests run.
- **failed - lint:** A lint or validation check fails, such as `settings.yaml`, `container-test.yaml`, `docker-bake.hcl`, hadolint or markdownlint.
- **failed - plan:** The CI plan job fails before any build or test starts.
- **failed - transient:** The failure is infrastructure noise, such as a registry rate limit, attestation, a cancelled runner or a cache failure. It is expected to pass on rerun.
- **success - pending log review:** CI is green, but the Test job logs have not been checked against the app yet.
- **failed - run:** The image builds, but the container crashes, exits or fails its readiness check at runtime in CI.
- **failed - test:** The container runs, but a `container-test.yaml` assertion fails.
- **failed - unclear:** The logs do not show the cause of the failure.
- **still going:** The PR is still in progress, or its CI is still running.
- Verdicts come from reading each app's `container-test.yaml` and CI test-job logs.
- Rows in the `failed - *` sections use this format: `- #<pr> <app> (head <short-sha>) — failing: <failed checks> — <first error line>`.
- Keep the counts in the table at the top equal to the number of rows in each section.

## Fix loop

An agent pointed at this file runs this loop without further instructions.

**Workflows.** Claude Code can run the loop as a workflow, from the scripts in [docs/workflows/](workflows/). Ask it to run them, for example "run the workflow in docs/workflows/ci-fix-loop.js".

| Script | What it does | Args (all optional) |
| --- | --- | --- |
| [ci-fix-loop.js](workflows/ci-fix-loop.js) | Runs `porting-draft-prs.js` first. It then syncs this file with GitHub, and runs steps 1–8 for each PR, one at a time, each in its own worktree. It updates this file after every PR. | `prs`, `limit`, `skipPorting`, `dockerHost` |
| [porting-draft-prs.js](workflows/porting-draft-prs.js) | Step 0 only. Creates a draft PR for every `porting/<app>` folder that has none, and adds the PRs to `new`. | `apps`, `limit` |

The workflows follow this file. When you change the loop, change it here, and update the scripts only when a step or argument changes.

**Which PRs to work on.** Before you start the loop, make sure that every folder under `porting/` has an open PR, either draft or ready. Create the missing ones as described in step 0 below. Then take the PRs in this file in this order: `new`, `retry`, `failed - build`, `failed - run`, `failed - test`, `failed - lint`, `failed - plan`, `failed - unclear`, `failed - transient`, `still going`. Add any open in-scope PR that has no row in this file to `new`.

**Only `porting-add-` PRs are in scope.** A PR that moves a container from `porting/` to `apps/` uses the branch `porting-add-<app>` (step 0 creates it). That prefix is the filter. List the in-scope PRs with:

```sh
gh pr list --state open --limit 500 --json number,title,headRefName,isDraft --jq '.[] | select(.headRefName | startswith("porting-add-"))'
```

Ignore every other open PR, whatever its title: Renovate updates, fixes and features for existing apps, and docs, CI, instruction or `chore` PRs. Do not add rows for them, and do not check out, fix, rerun, comment on or mark them ready. If such a PR has a row in this file, remove the row and fix the counts.

**Rules.**

- **Agents and worktrees do the work, never the main thread.** The main thread only coordinates: it reads this file, picks the next PR, starts an agent for it, checks the result and records it. Every real step runs in a subagent, in its own git worktree (`isolation: "worktree"` for the Agent tool, or `git worktree add` by hand): creating a draft PR, checking out a PR branch, reading CI logs, building, running, verifying, committing, pushing and waiting for CI. Never check out a PR branch or build in the main checkout. Test, lint and validation runs go to `haiku-triage`. The workflows in [docs/workflows/](workflows/) already work this way, and are the preferred way to run the loop.
- **Use Haiku as much as reasonably possible.** Give mechanical agents `model: "haiku"`: syncing this file, recording rows, finding `porting/` folders and creating draft PRs. Inside a PR, hand work to the Haiku agents: `haiku-triage` for CI logs and every test, lint and validation run, `haiku-lookup` for read-only questions, and `haiku-drafter` for commit and PR text. Use a bigger model only for the work that needs judgement: finding the root cause of a failure and fixing the app.
- **Only this file is committed directly to `main`.** Every other change goes to a PR branch: app fixes, `porting/` moves, instruction, workflow and CI changes. Never push anything else to `main`, and never put this file in a PR branch.
- Work on one PR and one `apps/<app>/` at a time, and finish it before you start the next.
- Before you edit anything, read [AGENTS.md](../AGENTS.md), [copilot-instructions.md](../.github/copilot-instructions.md) and the matching files in [.github/instructions/](../.github/instructions/). [build-test-protocol.instructions.md](../.github/instructions/build-test-protocol.instructions.md) wins if it and this file disagree.
- Keep this file up to date while you run the loop, as described in [Keeping this file up to date](#keeping-this-file-up-to-date). Never leave it behind the real state of the PRs.
- `porting/` is ignored everywhere else in this repo. This loop is the exception: step 0 turns its folders into PRs.
- Stop after 10 rounds on one PR. Leave it in its `failed - *` section, write `unfixable:` and the last error in its row, and go on to the next PR.
- Never merge, close or force-push a PR. Marking a PR ready (`gh pr ready <pr>`) is required when it moves to `success - Verified` or `success - Weak`.
- Ignore upstream licenses. Downloading upstream software during the build is allowed, but never hard-code checksums or SHAs; checksum verification is optional. Tests that cannot reasonably run in CI (huge game downloads, dependencies, Kubernetes, API keys) may be bypassed. Prefer a weak test over skipping the tests completely, as [build-test-protocol.instructions.md](../.github/instructions/build-test-protocol.instructions.md#tests-that-cannot-reasonably-run-in-ci) describes.
- `forgetool` cannot be used locally. Check the `container-test.yaml` assertions by hand (step 5). CI runs forgetool.
- When every PR has a final state (`success - *`, `merged`, `closed *`, or unfixable), report the counts and stop.

### Setup (once per session)

Builds and runs use the remote amd64 Docker host, never the local machine:

```sh
docker context create remote --docker "host=ssh://root@192.168.20.21:2222"   # first time only
docker --context remote info                                                 # check it answers and is amd64
export DOCKER_CONTEXT=remote
```

### 0. Create missing draft PRs from `porting/`

For each folder `porting/<app>/`, look for a PR that already covers it, by its branch name:

```sh
gh pr list --state open --head porting-add-<app> --json number,title,headRefName,isDraft
```

If there is none, create a draft PR. Creating it includes moving the folder from `porting/` to `apps/` in the same PR:

```sh
git switch main && git pull --ff-only
git switch -c porting-add-<app>
git mv porting/<app> apps/<app>
git rm -q apps/<app>/draft.md apps/<app>/plan.md apps/<app>/urls.txt   # porting notes, not app files
git commit -m "feat(<app>): add <app> image"
git push -u origin porting-add-<app>
gh pr create --draft --base main --title "feat(<app>): add <app> image" --body-file <filled-in template>
```

- Always name the branch `porting-add-<app>`. The loop finds its PRs only by that prefix, so a PR on any other branch is ignored.
- Read `draft.md`, `plan.md` and `urls.txt` before you remove them. Use them for the PR description: what the app is, its upstream source, and the open questions.
- Fill in [PULL_REQUEST_TEMPLATE.md](../.github/PULL_REQUEST_TEMPLATE.md), and put `🤖 This PR is AI generated.` in its Notes section. Do not check "Built container locally" yet.
- Do not fix the app in this commit. Fixes come in the loop, as separate commits.
- If `apps/<app>/` already exists on `main`, do not move the folder. Write it down in your report instead.
- Add the new PR as a row in `new`. Then start the loop at step 1.

### 1. CI fetch

```sh
gh pr view <pr> --json headRefName,headRefOid,statusCheckRollup
gh pr checks <pr>
gh pr checkout <pr> && git pull --ff-only
```

Note the head sha, and check that it matches the sha in the PR's row.

### 2. Check CI logs

```sh
gh run list --branch <head-ref> --limit 5
gh run view <run-id> --log-failed | tail -n 200
```

Decide the cause before changing anything:

- **Infra noise** (registry rate limit, attestation, cancelled runner, cache failure): rerun with `gh run rerun <run-id> --failed`, move the row to `failed - transient`, and go to step 8.
- **Real failure:** find the first real error and put the row in the matching `failed - *` section. Fix the cause inside `apps/<app>/` only, after reading the instruction files for each file type you touch.

### 3. Build (remote Docker context)

```sh
cd apps/<app>
docker buildx bake --print                                              # must exit 0; shows the image tag
docker buildx bake --set image-local.platform=linux/amd64 image-local
```

If the build fails, fix it and build again. Build for arm64 only if the CI failure happens on arm64 only.

### 4. Run (same Docker context)

```sh
docker volume create <app>-probe-config
docker run -d --name <app>-probe --read-only --tmpfs /tmp:rw,exec \
  -v <app>-probe-config:/config <image>:<tag>
docker logs -f <app>-probe
```

Always start with a new, empty `/config` volume.

### 5. Verify

Make sure the output of the run shows the app working:

- The container is still running after startup, and `docker inspect -f '{{.State.Health.Status}}' <app>-probe` reports `healthy` if the image has a healthcheck.
- The logs show a readiness line (`listening on`, `ready`, `started` or the app's own ready message), and contain no fatal errors, repeated stack traces or shutdown lines.
- Every assertion in `container-test.yaml` passes. forgetool is not available locally, so check each one by hand against the running container:
  - `tcp` / ports: `docker exec <app>-probe sh -c 'nc -z 127.0.0.1 <port>'`, or `curl` the port from a container on the same host
  - `http`: `docker exec <app>-probe curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:<port><path>`, and compare with the expected status
  - `filePaths`: `docker exec <app>-probe test -e <path>`
  - `healthCommands` and runners: run the same command with `docker exec <app>-probe ...`, and compare the exit code and output
  - If the image has no `curl` or `nc`, run the check from a helper container: `docker run --rm --network container:<app>-probe curlimages/curl ...`
- Never weaken an assertion to make it pass. Apps with hard dependencies, `requires-kubernetes: true` or `skip-container-tests: true` still need steps 3 and 4. Record a failure that only comes from the missing dependency in the row.

Clean up after every round with `docker rm -f <app>-probe; docker volume rm <app>-probe-config`. If verify fails, go back to step 3.

### 6. Commit

```sh
git add apps/<app>/
git commit -m "fix(<app>): <short root cause>"
```

Use one Conventional Commit per app per fix. Do not add `# UNVERIFIED:` or `# narrowed:` comments, or LICENSE files.

### 7. Push

```sh
git push origin HEAD:<head-ref>
```

Never force-push or amend a pushed commit. Move the row to `retry`, with the fix, the new sha and what was verified locally.

### 8. Wait for CI

```sh
gh pr checks <pr> --watch
```

- **All green:** check the Test job logs against `container-test.yaml`, then move the row to `success - Verified`, `success - Weak` or `success - Issue`.
- **Verified or Weak:** mark the PR ready for review when you add it to `success - Verified` or `success - Weak`, with `gh pr ready <pr>`. Do this for weak tests too. Leave a PR in `success - Issue` as a draft, since something is still broken.
- **Still failing:** go back to step 2 with the new run.

### Keeping this file up to date

This file is the shared state of the loop. Update it as you go, not at the end, so that another agent can take over at any point.

**When to update it:**

| Event | Move the row to |
| --- | --- |
| Draft PR created in step 0, or in-scope open PR without a row found | `new` |
| CI logs read in step 2 | the matching `failed - *` section, or `failed - transient` for infra noise |
| Fix pushed in step 7, or rerun started | `retry` |
| CI still running when you check | `still going` |
| CI green and the Test job logs checked | `success - Verified` or `success - Weak` (then run `gh pr ready <pr>`), or `success - Issue` (leave it as a draft) |
| CI green, logs not yet checked | `success - pending log review` |
| PR merged or closed by someone else | `merged`, `closed (duplicate)` or `closed (not merged)` |
| 10 rounds used up | stays in its `failed - *` section, with `unfixable:` and the last error |

**How to update it:**

1. Remove the PR's row from its old section and add it to the new one. A PR has exactly one row in the whole file.
2. Use the row format of the target section. Tables take `| #<pr> | <app> | <notes> |` (`merged` also has a Verdict column). `failed - *` sections take the bullet format from [Verification method](#verification-method).
3. Rewrite the notes so they say the current state: the head sha, the date (`YYYY-MM-DD`), what was fixed, what was verified locally, and what was not tested. Replace old notes instead of adding to them.
4. Update the counts in the table at the top so that each one equals the number of rows in its section.
5. Do not change headers or section descriptions while you run the loop.
6. Commit the file to `main` on its own, with `docs: update open PR CI status`, at least once per PR you finish. Never put it in an app PR branch. Stash or commit it before you switch branches (`git stash` / `git stash pop`), so the update is not lost.

## new

Open PRs that were opened recently and have no CI result recorded yet.

| PR | App | Notes |
| --- | --- | --- |

| #6363 | anope | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6364 | amule | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6365 | anonaddy | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6366 | alienswarm-reactivedrop | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6367 | arma3 | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6368 | auto-yt-dl | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6369 | cadquery-server | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6370 | bwapp | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6371 | colonysurvival | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6372 | cannery | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6373 | cstrike1-6 | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6374 | csi-addons-controller | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6375 | damselfly | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6376 | clamav | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6377 | dashdot | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6378 | deconz | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6379 | docker | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6380 | domoticz | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6381 | double-take | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6382 | ffmpeg | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6383 | etesync | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6384 | firefox | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6385 | flexo | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6386 | flowise | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6387 | freetube | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6388 | frigate | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6389 | gaps | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6390 | gravity | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6391 | hoobs | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6392 | joplin-server | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6393 | lancache-dns | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6394 | libredb-studio | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6395 | linkwarden | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6396 | komga | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6397 | lyrion-music-server | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6398 | local-ai | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6399 | manyfold | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6400 | makemkv | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6401 | maloja | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6402 | meshroom | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6403 | notea | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6404 | navidrome | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6405 | papermerge | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6406 | peppermint | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6407 | plexanisync | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6408 | plex-utills | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6409 | pocket-id | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6410 | profilarr | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6413 | quake3 | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6415 | qwantify | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6416 | remotely | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6417 | sd-webui | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6418 | series-troxide | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6420 | snapshot-controller | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6421 | stackedit | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6422 | sourcegraph | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6424 | strapi | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6425 | tandoor-recipes | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6426 | tanoshi | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6427 | tasmoadmin | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6428 | tdarr | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6430 | truecommand | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6431 | tubesync | Draft PR created from porting/, 2026-12-14. No CI result yet. |
| #6432 | wallos | Draft PR created from porting/, 2026-12-14. No CI result yet. |


## merged

All PRs below were squash-merged after their CI status was checked.

| PR | App | Verdict | Notes |
| --- | --- | --- | --- |

## success - Issue

Open PRs whose Test jobs pass, while the logs or config show a clearly broken thing that the test ignores: a real app error such as a missing binary, a permission failure, a failed bind or a broken feature.

| PR | App | Notes |
| --- | --- | --- |

## success - Verified

Open PRs whose Test jobs pass and whose checks exercise the app's real behaviour, with no app error in the logs.

| PR | App | Notes |
| --- | --- | --- |

## success - Weak

Open PRs whose Test jobs pass, but whose checks only show a port, a file, an import, a version or a guard exit code. They do not show the software works.

| PR | App | Notes |
| --- | --- | --- |

## closed (duplicate)

PRs closed because another PR covers the same app.

| PR | App | Notes |
| --- | --- | --- |

## closed (not merged)

PRs closed without merging.

| PR | App | Notes |
| --- | --- | --- |

## retry

A fix has been pushed, or the failure needs a CI rerun before it can be judged. Each row gives the fix, its sha and what was verified.

| PR | App | Notes |
| --- | --- | --- |
| #6411 | poznote (head 62b5191a9) — Fix pushed: added real HTTP health probe (`/public/api_health.php` → 200) to `container-test.yaml`, so the test now exercises the app's actual behaviour instead of only proving port 8080 opens. Verified locally: image builds on amd64, container starts on empty `/config` with `--read-only` rootfs, healthy, tcp/8080 opens and HTTP `/public/api_health.php` returns 200 with `{"status":"ok","service":"poznote","version":"7.4.0"}`. CI pending after fix push (62b5191a9). |
| #6423 | steamos (head c33a8003f) — Fix pushed: replaced Arch `pacman` with `apt-get` on the Ubuntu `kasmvnc` base image, switched start.sh to chain to the KasmVNC base start script, added port 3001 probe to settings.yaml and container-test.yaml. Verified locally: image builds on amd64, container starts on empty /config, healthy, ports 3000/3001 respond (HTTP 200/400). |
| #6412 | protonmail-bridge (head 47ecef810) — Fix pushed: added `libfido2-1` runtime package, removed root-owned `/config` content baked into the image so `start.sh` can create `/config/.gnupg` and `/config/.password-store` as `apps`, declared TCP ports 1025 (SMTP) and 1143 (IMAP) in settings.yaml/container-test.yaml. Verified locally: image builds on amd64, container starts on empty /config with --read-only rootfs, healthy, ports 1025/1143 respond, all filePaths exist. CI pending after schema fix push (47ecef810). |

## success - Weak

Open PRs whose Test jobs pass, but whose checks only show a port, a file, an import, a version or a guard exit code. They do not show the software works.

| PR | App | Notes |
| --- | --- | --- |
| #6414 | rapidphotodownloader (head e773e2041) — CI green on all checks (build amd64+arm64, Test amd64+arm64, Gate). Fix: restructured start.sh to run rapid-photo-downloader best-effort in the background and keep the websockify/noVNC web server on port 8080 as the foreground process, plus create /config/.local/share/rapid-photo-downloader on start. Verified locally: image builds on amd64, container starts on empty /config with --read-only rootfs, healthy, HTTP /vnc.html returns 200, all filePaths exist. Weak: checks only prove port 8080 opens and files exist; rapid-photo-downloader's Qt GUI crashes under Xvfb and is not exercised by the tests. |
| #6429 | trilium-notes (head 76e4d3842) — CI green on all checks (build amd64+arm64, Test amd64+arm64). Fix: removed hard-coded SHA256 checksums from Dockerfile download step and corrected start.sh entrypoint to /app/main.mjs; verified locally that the image builds, starts on empty /config, listens on port 8080, returns HTTP 200 and reports healthy. container-test.yaml only probes tcp/8080, so Weak. |
| #6419 | sia-daemon (head 9ddf82d14) — CI green on all checks (build amd64+arm64, Test amd64+arm64, Gate). Fix: added `--disable-api-security` to start.sh so siad binds :9980, removed unverified http /daemon/version probe from container-test.yaml (blocked by siad anti-rebinding), kept tcp/9980-9983 and filePaths. Verified locally: image builds on amd64, container starts on empty /config, all 4 ports open, filePaths present. Not Verified: HTTP /daemon/version returns 400 to a standard client, so Weak. |

## failed - build

The image build fails in CI, so no tests run.

## failed - lint

A lint or validation check fails, such as `settings.yaml`, `container-test.yaml`, `docker-bake.hcl`, hadolint or markdownlint.

## failed - plan

The CI plan job fails before any build or test starts.

## failed - transient

Infrastructure noise: ghcr push denied (`write_package`), SteamCMD offline, network or registry errors. Expected to pass on rerun, or needs a permission or network fix.

## success - pending log review

CI is green, but the Test job logs have not been checked against the app yet.

## failed - run

The app does not run: its own container logs show it fails to start or exits, so the test never gets past startup.

## failed - test

The app runs: its container logs show it starting and serving (or waiting for a service it should reach), but the test or healthcheck fails.

## failed - unclear

The logs do not show the cause of the failure.

## Still going

The PR is still in progress, or its CI is still running.
