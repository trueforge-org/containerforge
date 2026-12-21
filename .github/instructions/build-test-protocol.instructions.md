---
description: "Standardised build, run, and test protocol for all ContainerForge agents and AI runners. Per-container loop: build → fix → run → parse logs → fix → test → fix. Defines log-success criteria and the rules for apps whose container tests CI skips (`x-forgetool.skip`). Applies to any work touching apps/<app>/."
applyTo: "apps/**"
paths:
  - "apps/**"
---

# Build, Run & Test Protocol (apps/**)

This is the **single source of truth** for how every agent, subagent, and AI runner builds, runs, and tests a container in this repo. All agents listed in `.github/agents/` and any ad-hoc AI workflow MUST follow this protocol exactly. If another instruction or agent file conflicts with this one on the build/run/test loop, this file wins.

It is intentionally orchestration-only. File-shape rules still live in the matching files in `.github/instructions/`.

## Two test systems (transitional)

Every app carries a legacy set (`settings.yaml` + `container-test.yaml`) and a new set (`docker-compose.yaml` + `healthchecks.yaml` + optional `ci/*.yaml`). Both work for now. Edit BOTH sets for anything that exists in both (ports, env, volumes, dependencies, probes, skips, timeouts, runners/overlays), keep the probes in `container-test.yaml` and `healthchecks.yaml` identical, and never delete the legacy files yet. CI uses `--dir` when the pinned forgetool supports it and the app has a `docker-compose.yaml`, and otherwise runs the legacy test with the skip rules from `settings.yaml`. New apps get both sets until the legacy system is dropped. See `docs/testing-and-healthchecks.md`.

## Universal rules

- **Per-container only.** Always operate on exactly one `apps/<app>/` at a time. Never batch builds or tests across apps. Never parallelise across apps.
- **Strict order.** Always: bake-print → build → run+log-check → test. Do not skip a step. Do not advance until the current step is clean.
- **Smallest correct fix.** When a step fails, diagnose the real cause and apply the minimum change inside `apps/<app>/`. No drive-by refactors, no formatting-only edits, no dependency bumps unrelated to the failure.
- **Never weaken real assertions.** Do not delete, comment out, loosen, or stub an existing assertion in `healthchecks.yaml`, `container-test.yaml`, `docker-compose.yaml` or `ci/` to make CI green. Fix the defect. Bypassing a test that cannot reasonably run is allowed, and is not weakening it (see [Tests that cannot reasonably run in CI](#tests-that-cannot-reasonably-run-in-ci)).
- **Upstream downloads at build time are allowed.** A build MAY download upstream releases, binaries, source code and packages. Pin them to `VERSION`. Checksum verification is optional, and hard-coded checksums or SHAs are not allowed (see `dockerfile.instructions.md`).
- **Ignore upstream licenses.** Never stop, fail or add a test because of a missing, unknown or unverified license.
- **Round limit.** Per app, cap the build↔run↔test loop at **10 rounds**. If still failing, stop and record as `unfixable` with the last error. Do not loop indefinitely.
- **Clean up.** Always `docker rm -f` and `docker volume rm` your scratch container/volume between rounds and before moving on.
- **Commit cadence on PRs.** When operating on an existing PR branch, commit and push after **every successful fix that turns a step green** (one Conventional Commit per app per fix wave). Do not stack uncommitted fixes across apps. Never `--force` push, never amend pushed commits.

## The loop (per app)

Run these in order. Each step has a pass criterion and a fail action. Do not move on until the pass criterion is met.

### 0. Read instructions
Before editing anything in `apps/<app>/`, load every instruction file in `.github/instructions/` matching the file types you will touch (Dockerfile, docker-bake, docker-compose, compose-testing (`healthchecks.yaml` and `ci/`), the legacy container-test and settings-yaml files, start-script, plus python-runtime / go-runtime when relevant). Read them; don't paraphrase from memory.

### 1. Bake print
```sh
cd apps/<app>
docker buildx bake --print
```
- **Pass:** exits 0 with a valid plan.
- **Fail:** fix `docker-bake.hcl` and/or `Dockerfile` (version alignment, target wiring, renovate annotations) per the bake/Dockerfile instructions, then retry.

### 2. Build
```sh
docker buildx bake --set image-local.platform=linux/amd64 image-local
```
- **Pass:** image built, no errors.
- **Fail:** fix the real cause (missing dep, broken upstream URL, base-image API change, version mismatch, read-only-rootfs regression at build time). Retry from step 1.
- Only attempt arm64 if the failure is arm64-specific.

### 3. Run and parse logs
```sh
docker run --rm -d --name <app>-probe --read-only --tmpfs /tmp:rw,exec \
  -v <app>-probe-config:/config <image>:<version>
docker logs -f <app>-probe   # tail until idle / startup complete
```
- `/tmp` must be mounted with `rw,exec`. A plain `--tmpfs /tmp` is `noexec`, so bundled runtimes that load shared objects or native modules from `/tmp` (Mono, Node native addons) fail with "failed to map segment". Keep the probe on that mount so it matches how the image runs.
- **Pass criterion ("indicates success"):** ALL of:
  1. Container is still running after a reasonable startup window (process did not exit).
  2. Logs contain at least one positive readiness signal — e.g. `listening on`, `ready`, `started`, `serving HTTP`, `database connection established`, app's documented "ready" line, or the declared port is open (`ss -ltn` / TCP probe).
  3. Logs contain **no** fatal/critical errors, no repeated stack traces, no "exiting" / "shutting down" lines that aren't part of normal idle behavior.
- **Fail action:** capture the first ~100 log lines, diagnose, fix the real cause inside `apps/<app>/` (commonly `start.sh` seeding, env defaults, `/config` first-run logic, read-only-rootfs writes), then retry from step 1.
- **`/config` MUST be a mounted, read-write volume in every test run.** Always pass `-v <app>-probe-config:/config` (a named volume, read-write). Never rely on the image's own `/config` directory, and never run a probe without this mount, since the app writes its state there.
- **Always test empty-`/config` startup.** `/config` is empty at container start. Use a fresh named volume per round; remove it between rounds.
- **Cleanup:** `docker rm -f <app>-probe; docker volume rm <app>-probe-config`.

### 4. Test suite
Mirror what CI does in `.github/actions/app-tests/action.yaml` (forgetool). When the local forgetool supports `--dir`, use the new system:
```sh
forgetool containers test \
  --image <image>:<version> \
  --dir apps/<app>
```
When the local forgetool is older, use the legacy system:
```sh
forgetool containers test \
  --image <image>:<version> \
  --config apps/<app>/container-test.yaml
```
Run the one your forgetool supports, and keep the other set edited in sync. The `--dir` command runs `docker-compose.yaml` plus each `ci/*.yaml` overlay as its own compose project (the base alone when there is no `ci/`), with the image under test replacing the app image. Add `--scenario <name>` to run one scenario. Add `--render` to print the transformed compose projects without Docker, which is handy to reproduce a failure with `docker compose -f - up`. A local run needs a Docker daemon.

If `forgetool` is unavailable locally, run the container per step 3 and validate the assertions from `healthchecks.yaml` (identical to `container-test.yaml`) by hand (TCP/HTTP/file/process checks). Do not invent your own loose assertions.

- **Pass:** all assertions pass.
- **Fail:** fix the real cause. Never weaken an existing assertion. Retry from step 1 if the fix touched build artifacts, otherwise retry from step 3.

## Tests that cannot reasonably run in CI

Some apps cannot reasonably be tested in CI. Bypassing their full tests is allowed, but **a weak test is preferred over skipping the tests completely**. Use the first option that works:

1. **Weak test (preferred).** Keep every check that works without the missing thing, and drop only the `tcp`/`http` probes for ports that never open without it. Good weak checks:
   - `filePaths` for the binary, `start.sh`, the installer (for example `steamcmd.sh`) and the seeded `/config` files
   - a oneshot `ci/` overlay that executes the binary, such as `<app> --version` or `--help`, and checks its output (`x-forgetool.test.expectedOutput`)
   - a `tcp` or `http` probe for any port that does open without the missing thing, such as a web UI or a status page
   - a healthcheck that checks the process is running

   This needs the container to start, or at least to stay up long enough, without the missing thing.
2. **Skip the container tests.** Only when the container cannot start at all without the missing thing, set `x-forgetool.skip: "<reason>"` in `docker-compose.yaml` and the matching `settings.yaml` flag (`skip-container-tests`, `requires-kubernetes` or `dependencies`) so CI skips the tests on either system. Keep the real assertions in `healthchecks.yaml` and `ci/`.

| Reason | Weak test, if the app starts without it | Skip, if it cannot start |
| --- | --- | --- |
| Needs a database or another service that is a ContainerForge app (postgresql, mariadb, valkey, ...) | not a bypass: add it as a service with `depends_on: condition: service_healthy` and wire it (and list it in `settings.yaml` `dependencies` for the legacy system) | `skip` only while the wiring is unfinished |
| Needs Kubernetes | files and `--version` overlay | `x-forgetool.skip: "<reason>"` |
| Needs an API key, token or account that CI cannot provide | files, oneshot overlay, any port that opens without it | `x-forgetool.skip: "<reason>"` |
| Downloads a huge amount at runtime (for example a game server fetching gigabytes through SteamCMD) | files for `start.sh` and the installer, and a oneshot overlay | `x-forgetool.skip: "<reason>"` |
| Needs hardware CI does not have (GPU, USB, devices) | files, oneshot overlay, any port that opens without it | `x-forgetool.skip: "<reason>"` |

A weak test lands in `success - Weak` in `docs/open-pr-ci-status.md`. That is expected for these apps.

A bypass is never allowed for an app that is simply broken. Build it and run it locally first, and say in the PR what was not tested and why.

### Apps with `x-forgetool.skip` (CI skips container tests)

An app whose `docker-compose.yaml` (or a `ci/` overlay) sets `x-forgetool.skip: "<reason>"` does not run those scenarios. `forgetool containers test --dir` reports the reason and exits cleanly. On the legacy path CI applies the `settings.yaml` flags instead, so keep both skip declarations aligned. Apps migrated mechanically from the old layout carry `skip: "dependencies not wired yet: ..."` when they have dependency services.

For these apps:

1. **Steps 1 and 2 (bake print, image build) are still mandatory.**
2. Keep `healthchecks.yaml` and `ci/` as they are. Never weaken, remove or no-op an assertion to get a local run to pass.
3. If a local run in step 3 fails only because the cluster, key or hardware is missing, record that failure reason in the PR instead of changing the test. Any other failure is a real defect and goes through the normal loop.

### Wiring dependencies (porting and maintenance)

For an app with `skip: "dependencies not wired yet: ..."`:

1. Wire `environment` (host = service name, user, database, password) between the app and each dependency service in `docker-compose.yaml`. Use the same `${VAR:-changeme}` on both sides.
2. Run `forgetool containers test --image <image>:<version> --dir apps/<app>` (or `--render` and `docker compose -f - up`) and confirm the stack starts and the probes pass.
3. Remove the `skip` and widen `healthchecks.yaml` to what now works (the old `# narrowed:` limits are gone).

For all other apps, write proper functional tests as before.

## Failure classification (when triggered by CI)

When invoked by an agent that consumes CI failures (e.g. PR Fix, Release Autofix), classify each failed check **before** entering the loop:

- **Real failure → run the loop.** Build errors, container test failures with correct assertions, runtime errors in logs, schema/lint failures on `docker-compose.yaml` / `healthchecks.yaml` / `ci/*.yaml` / `docker-bake.hcl` / `start.sh`.
- **Infra noise → skip and record.** Attestation/provenance/cosign, manifest-list merge, registry rate-limits / 5xx / TLS handshake timeouts, runner died/cancelled, cache restore/save failures.

When in doubt, fetch `gh run view <run-id> --log-failed --job <job-id>` and read the last ~200 lines.

## PR-mode commit cadence

When working on an existing PR branch:
- After each app turns green locally end-to-end (steps 1–4 all pass), immediately:
  ```sh
  git add apps/<app>/
  git commit -m "fix(<app>): <short root cause>"
  git push origin <pr-head-ref>
  ```
- One Conventional Commit per app per fix wave. Do NOT bundle multiple apps into one commit. Do NOT wait for CI to re-run before moving to the next app.
- WIP commits (`fix(<app>): wip <reason>`) are allowed only when handing off mid-loop is safer than holding uncommitted state.

## Pre-completion checklist (per app)

1. `docker buildx bake --print` exits 0.
2. `image-local` build succeeds.
3. Container starts on `--read-only --tmpfs /tmp:rw,exec` with an **empty** `/config` volume, and logs indicate success per step 3.
4. `healthchecks.yaml` assertions and every `ci/` scenario all pass via the same mechanism CI uses (or the legacy `container-test.yaml` run when the local forgetool is old), and the legacy and new files agree.
5. No assertion was weakened.
6. Scratch containers/volumes were cleaned up.
7. (PR mode) The fix is committed and pushed in its own per-app commit.
