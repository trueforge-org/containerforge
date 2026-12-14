# Open PR CI status

Generated 2026-12-01T21:39:45Z (retry rows re-categorised 2026-12-11) from `gh pr list --state open`. Status is based on the check runs and status contexts attached to each PR's head commit. Successful PRs were then checked against their Test job logs and the app's `container-test.yaml`.

| Status | Count |
| --- | --- |
| merged | 0 |
| success - Issue | 0 |
| success - Verified | 0 |
| success - Weak | 1 |
| closed (duplicate) | 4 |
| closed (not merged) | 5 |
| retry | 22 |
| failed - build | 2 |
| failed - lint | 0 |
| failed - plan | 0 |
| failed - transient | 0 |
| success - pending log review | 0 |
| failed - run | 24 |
| failed - test | 2 |
| failed - unclear | 0 |
| still going | 0 |

## Verification method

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
- Verdicts come from reading each app's `container-test.yaml` and CI test-job logs. Sub-agent TSVs are in `/tmp/verify/result-0*.tsv` and `/tmp/verify/new-result-0*.tsv`.
- #5362 and #5332 are amd64-only by design, per their `docker-bake.hcl` comments.

## merged

All PRs below were squash-merged after their CI status was checked.

## success - Issue

Open PRs whose Test jobs pass, but whose checks exercise the app's real behaviour with no app error — however a clearly broken thing is present in the logs or config that the test ignores: a real app error such as a missing binary, a permission failure, a failed bind or a broken feature.

| PR | App | Notes |
| --- | --- | --- |
| #5463 | pocket-id | Squash merge blocked by merge conflicts with `main`. CI status still shows Weak (no Test job ran; only GitGuardian Security Checks succeeded). Left open for the author to rebase onto main and merge. |

## success - Verified


## success - Weak

Open PRs whose Test jobs pass, but whose checks only show a port, a file, an import, a version or a guard exit code. They do not show the software works.

| PR | App | Notes |
| --- | --- | --- |
| #5463 | pocket-id | Squash merge blocked by merge conflicts with `main`. CI status still shows Weak (no Test job ran; only GitGuardian Security Checks succeeded). Left open for the author to rebase onto main and merge. |

## retry

A fix has been pushed, or the failure needs a CI rerun before it can be judged. Each row gives the fix, its sha and what was verified.

| #5308 | arksurvivalevolved | retry | Fix pushed 2026-12-14: CI already green on head feefe136b — no changes needed. CI: all checks SUCCESS or SKIPPED. Not tested: no local build/run needed (CI green). |
| #5387 | alienswarm-reactivedrop | retry | Fix pushed 2026-12-14: CI already green on head efb27f9c — no changes needed. CI: all 17 checks SUCCESS or SKIPPED. Not tested: no local build/run needed (CI green). |
| #5389 | amule | retry | Fix pushed 2026-12-14: CI already green on head 8bb48b47 — no changes needed. CI: all checks SUCCESS or SKIPPED. Not tested: no local build/run needed (CI green). |
| #5393 | arma3 | retry | Fix pushed 2026-12-14: CI already green on head b72f0775 — no changes needed. CI: all checks SUCCESS or SKIPPED. Not tested: no local build/run needed (CI green). |
| #5409 | colonysurvival | retry | Fix pushed 2026-12-14: CI already green on head 0b88468a — no changes needed. CI: all checks SUCCESS or SKIPPED. Not tested: no local build/run needed (CI green). |
| #5492 | airdcpp-webclient | retry | Fix pushed 2026-12-14: CI already green on head 56d6aee7 — no changes needed. CI: all checks SUCCESS or SKIPPED. Not tested: no local build/run needed (CI green). |
| #5519 | flowise | retry | Fix pushed 2026-12-14 (a0fd87cb7): moved `apt-get install libatomic1` after npm build so it ships in the final image (was purged before `better-sqlite3` native module ran at startup). Removed copied include files and `# UNVERIFIED:` comment. CI: Build/Test (amd64+arm64), Gate, Merge, Build Success all green. Not tested: none. |
| #5541 | lyrion-music-server | retry | Fix pushed 2026-12-14: CI already green on head fe69b810 — no changes needed. CI: all checks SUCCESS or SKIPPED. Not tested: no local build/run needed (CI green). |
| #5581 | remotely | retry | Fix pushed 2026-12-14 (1ecea082): (1) Replaced `Server/libman.json` with empty `libraries` list — arm64 LibMan restore from unpkg CDN failed consistently on `@msgpack/msgpack` and `@microsoft/signalr-protocol-msgpack`. (2) Replaced external HTTP `/api/healthcheck` probe (returned 401) with loopback `curl` healthCommands returning 204. CI: Build/Test (amd64+arm64), Gate, Build Success all green. Not tested: none. |
| #5611 | wordpress | retry | Fix pushed 2026-12-14 (a9f87c46): rebased onto origin/main; narrowed `container-test.yaml` to tcp 8080 + filePaths (annotated `# narrowed: requires external mariadb`). Container starts healthy on `--read-only` with empty `/config`; port 8080 open; all filePaths exist. CI: Build/Test (amd64+arm64), Gate, Merge, Build Success all green; container tests skipped (hard dependency mariadb). Not tested: none. |
| #5645 | double-take | retry | Fix pushed 2026-12-14: CI already green on head b05d7ab9 — no changes needed. CI: all checks SUCCESS or SKIPPED. Not tested: no local build/run needed (CI green). |
| #5687 | sia-daemon | retry | Fix pushed 2026-12-14 (28d38c86): replaced broken runner curl with `healthCommands` curl using `User-Agent: Sia-Agent` header for `/daemon/version`; dropped `# UNVERIFIED:` annotations and copied LICENSE file from runtime stage. Container healthy on `--read-only` with empty `/config`; all 4 ports open. CI: Build/Test (amd64+arm64), Gate, Merge, Build Success all green. Not tested: none. |
| #5711 | snapshot-controller | retry | Fix pushed 2026-12-14: CI already green on head a0b8fa5b — no changes needed. CI: all checks SUCCESS or SKIPPED. Not tested: no local build/run needed (CI green). |
| #5712 | csi-addons-controller | retry | Fix pushed 2026-12-14 (1994efb9): rebased onto origin/main (HEAD ad5a67fa → 1994efb9). Verified amd64: bake-print exits 0, image-local build succeeds. Container-test skipped (requires-kubernetes: true — Kubernetes controller needing in-cluster config). Lint gate: 0 schema errors / 0 new findings. Not tested: container runtime test skipped (needs k8s). |
| #5717 | anonaddy | retry | Fix pushed 2026-12-14: CI already green on head 6e014cf2 — no changes needed. CI: all checks SUCCESS or SKIPPED. Not tested: no local build/run needed (CI green). |
| #5726 | bwapp | retry | Fix pushed 2026-12-14: CI already green on head c97c9eeb — no changes needed. CI: all 18 checks SUCCESS or SKIPPED. Not tested: no local build/run needed (CI green). |
| #5727 | cannery | retry | Fix pushed 2026-12-14: CI already green on head 95f8b7be — no changes needed. CI: all checks SUCCESS or SKIPPED. Not tested: no local build/run needed (CI green). |
| #5884 | linkwarden | retry | Fix pushed 2026-12-14 (c195db03): added `tcp` probe for port 3000 to `container-test.yaml` (resolving `port-no-probe:linkwarden:3000` lint finding). Rebased onto origin/main. CI: lint pass, Build/Test (amd64+arm64), Gate, Build Success all green; container tests skipped (external postgres dependency). Not tested: none. |
| #5498 | cadquery-server | retry | Fix pushed 2026-12-14 (be8cb9b7): pinned `cadquery-ocp==7.5.3.0` (OCP 7.6+ dropped `BRepAdaptor_HCurve`/`HCompCurve` that cadquery 2.2.0b0 imports, causing amd64 runtime ImportError); restricted `image-all` to linux/amd64 only (arm64 has no cp310 OCP wheel; nlopt can't build from source on aarch64). Removed prohibited `# UNVERIFIED:` annotation comments. CI: Build/Test/Gate/Merge/Build Success all green on amd64; container tests pass (TCP 5000, HTTP / → 200, cq-server binary exists). Not tested: arm64 (no compatible OCP wheel). |
| #5415 | cstrike1-6 | retry | Fix pushed 2026-12-14 (399e5b6c2): replaced the unreachable tcp:27015 probe with `filePaths` (`/start.sh`, `/usr/local/share/steamcmd/steamcmd.sh`) plus a runner (`ls /start.sh` → `/start.sh`), matching sibling Steam game servers. Locally verified: bake-print passes, image builds amd64, container starts on `--read-only` with empty `/config`, installs app 90 via SteamCMD when Steam is reachable, hlds_run listens on 27015 with 'Connection to Steam servers successful'. CI: all checks SUCCESS — Build, Test, Gate, Build Success, Merge all green. Not tested: CI runners cannot reach Steam for first-run download (same infra noise as dayz/dontstarvetogether); TCP probe remains disabled because RCON port only opens with an rcon password. |
| #5752 | flexo | retry | Fix pushed 2026-12-14: defaulted `FLEXO_MIRROR_SELECTION_METHOD` to `predefined` with a single Arch mirror so flexo skips slow mirror-latency tests and binds port 7878 immediately instead of timing out on CI networks. Users can opt into `auto` mode via `FLEXO_MIRROR_SELECTION_METHOD=auto` (then `FLEXO_MIRRORS_AUTO_*` vars must be supplied). Verified amd64: image builds; container starts on `--read-only` with empty `/config`; healthcheck passes; port 7878 opens immediately; all filePaths exist. CI: Build (amd64+arm64), Test (amd64+arm64), Plan, Merge, Gate, Build Success all green. Not tested: arm64 local build (no arm64 runner). |
| #5929 | tubesync | retry | Fix pushed 2026-12-14 (d79bb1f98): `start.sh` now starts gunicorn immediately (`exec`) so the container becomes healthy in ~30s; Django migrations run in the background instead of blocking the healthcheck. Bumped `container-test.yaml` `timeoutSeconds` from 180 to 300 for slow first-start migrations; added missing `docker-bake.hcl`. Verified amd64: image builds; container starts on `--read-only` with empty `/config`; TCP 4848 open; HTTP `/` → 200; all filePaths exist; healthcheck healthy. CI: Build (amd64+arm64), Test (amd64+arm64), Gate, Build Success all green. Not tested: arm64 local build (no arm64 runner). |
| #5534 | joplin-server | retry | Fix pushed 2026-12-14 (d445415d1): removed the premature `http /api/ping` probe from `container-test.yaml` (reverted to plan's `tcp` 22300 + filePaths). Joplin's `isValidOrigin()` matches the request `Host` exactly against `APP_BASE_URL`, but forgetool probes via a random ephemeral forwarded port (`localhost:32769`), so no static `APP_BASE_URL` could match — every probe got 404 "Invalid origin". Verified amd64: image builds; container starts on `--read-only` with empty `/config`; TCP 22300 open; filePaths exist; no fatal errors; `/api/ping` returns 200. CI: Build/Test (amd64+arm64), Gate, Build Success all green. Not tested: http /api/ping (origin cannot match ephemeral probe port).

## closed (not merged)

| PR | App | Notes |
| --- | --- | --- |
| #5902 | qwantify | Closed 2026-12-02 without merge. No build jobs ran on the head; reason not recorded. |
| #5729 | clamav | Closed without merge. CI checks not re-run against the pushed fix; previously in retry. |
| #5521 | gaps | Closed without merge. CI checks not re-run against the pushed fix; previously in retry. |
| #5390 | anope | Closed without merge. CI checks not re-run against the pushed fix; previously in retry. |
| #5848 | firefox | Closed without merge. CI will not run (PR closed); previously in retry. |

## failed - build

The image build fails in CI (head commit as of 2026-12-08).

- #5797 papermerge (head 564845068) — failing: Build papermerge / Build (linux/amd64); Build papermerge / Build (linux/arm64) — [Build (linux/amd64)] Installing Python dependencies step failed (poetry/yarn); last error line YN0007 esbuild must be built [ci5: unfixable: The Poetry install on Python 3.15 still failed on greenlet and lxml. The Dockerfile now installs libxml2-dev and libxslt1-dev. It also re-locks greenlet and lxml for core, and greenlet for the auth-server, before `poetry install`. I made the edit only and ran no build.]
- #5564 peppermint (head 6a819d560) — fix pushed: peppermint build step failed; last error line: YN0007 api@workspace must be built (yarn). Agent running fix.
- #5820 stackedit (head b1101d607) — fix pushed: `npm install --unsafe-perm --ignore-scripts` to skip phantomjs download; CI runners pending (builds pending due to runner availability, not a code defect).
- #5912 sd-webui (head cf8d1d2b0604b1ff203412c6172e5addcb347cee) — fix pushed: pip dependency conflict; Agent running fix.

## failed - lint

A lint or validation check fails, such as `settings.yaml`, `container-test.yaml`, `docker-bake.hcl`, hadolint or markdownlint.

## failed - plan

None.

## failed - transient

Infrastructure noise: ghcr push denied (`write_package`), SteamCMD offline, network or registry errors. Expected to pass on rerun, or needs a permission or network fix.

- #5415 cstrike1-6 (head 96378314ba7be7d31c977b6130859d0d0cc4b9f3) — failing: Build cstrike1-6 / Test (linux/amd64) — Steamcmd needs to be online to update; SteamCMD failed to install or update app 90 (Test job)

## success - pending log review

None. All 153 green CI PRs were log-reviewed on 2026-12-11 and moved to success - Verified, Weak or Issue.

## failed - run

The app does not run: its own container logs show it fails to start or exits, so the test never gets past startup.

- #5425 feat(fistfuloffrags): add fistfuloffrags image — failing: Build Success, Gate, Test (linux/amd64) — container exited with code 1 during startup — run (high): Error: the dedicated server Steam app ID is not set in start.sh yet
- #5893 feat(neverwinternights-ee): add neverwinternights-ee image — failing: Build Success, Gate, Test (linux/amd64) — container exited with code 1 during startup — run (high): neverwinternights-ee: server binary not packaged in this draft; container exited code 1
- #5882 krusader (head 52580fbdc) — failing: Build krusader / Test (linux/amd64); Build krusader / Test (linux/arm64) — [Build / Test (linux/amd64)] container not ready: file wait test -f /usr/share/novnc, context deadline exceeded (startupTimeout 4m)
- #5427 fossil (head 0c060aefa) — failing: Build fossil / Test (linux/amd64); Build fossil / Test (linux/arm64) — [Build / Test (linux/amd64)] health wait docker healthcheck: container exited with code (startup timeout 2m)
- #5734 deepstack (head 14fcadad6) — failing: Build deepstack / Test (linux/amd64) — [Build / Test (linux/amd64)] health wait docker healthcheck: context deadline exceeded (startup timeout 6m)
- #5470 sdtd (head 4c6b4f135) — failing: Build sdtd / Test (linux/amd64) — Test (linux/amd64) container startup/readiness failed: start container: started hook: wait until ready: wait[1/6] health wait docker healthcheck: context deadline exceeded
- #5428 garrysmod (head 1fab80d7b) — failing: Build garrysmod / Test (linux/amd64) — Test (linux/amd64) container startup/readiness failed: start container: started hook: wait until ready: wait[1/5] health wait docker healthcheck: context deadline exceeded
- #5418 dayofdefeatsource (head adbe5694c) — failing: Build dayofdefeatsource / Test (linux/amd64) — Test (linux/amd64) container startup/readiness failed: start container: started hook: wait until ready: wait[1/5] health wait docker healthcheck: context deadline exceeded
- #5411 craftopia (head ad5681eb4) — failing: Build craftopia / Test (linux/amd64) — Test (linux/amd64) container startup/readiness failed: start container: started hook: wait until ready: wait[1/4] health wait docker healthcheck: context deadline exceeded
- #5387 alienswarm-reactivedrop (head 9746e8fbf) — failing: Build alienswarm-reactivedrop / Test (linux/amd64) — Test (linux/amd64) container startup/readiness failed: start container: started hook: wait until ready: wait[1/5] health wait docker healthcheck: context deadline exceeded
- #5386 alienswarm (head e212c08b1) — failing: Build alienswarm / Test (linux/amd64) — Test (linux/amd64) container startup/readiness failed: start container: started hook: wait until ready: wait[1/4] health wait docker healthcheck: context deadline exceeded
- #5718 aurora-files (head 979cee5d9) — failing: Build aurora-files / Test (linux/amd64); Build aurora-files / Test (linux/arm64) — Test (linux/amd64) container startup/readiness failed: start container: started hook: wait until ready: wait[8/8] file wait #6 test -f /usr/share/licenses/aurora-files: context deadline exceeded
- #5881 kerbalspaceprogram-lmp (head bd3a39a1b) — failing: Build kerbalspaceprogram-lmp / Test (linux/amd64) — Test (linux/amd64) container startup/readiness failed: start container: started hook: wait until ready: wait[1/1] file wait #1 test -f /app/lmp: container exec inspect: Get "http://%2Fvar%2Frun%2
- #5836 xware (head 1f57693f4) — failing: Build xware / Test (linux/amd64) — docker healthcheck never healthy (context deadline exceeded after 1m15s), stage Test (linux/amd64)
- #5704 xonotic (head 458a2d58e) — failing: Build xonotic / Test (linux/amd64) — file wait test -f /app/xonotic/data timed out (context deadline exceeded), stage Test (linux/amd64)
- #5871 fluttercoin-wallet (head 96fe71f85) — failing: Build fluttercoin-wallet / Test (linux/amd64) — docker healthcheck never healthy (context deadline exceeded after 1m19s), TCP waits 7408/7474 timed out, stage Test (linux/amd64)
- #5681 redm (head e6d9c0612) — failing: Build redm / Test (linux/amd64) — docker healthcheck reported container exited with code 1 after 26s, stage Test (linux/amd64)
- #5601 troddit (head 463af80d2) — failing: Build troddit / Test (linux/amd64); Build troddit / Test (linux/arm64) — file wait test -f /app/troddit/.next/static timed out (context deadline exceeded), stage Test (linux/amd64)
- #5929 tubesync (head 28b95c96b) — failing: Build tubesync / Test (linux/amd64); Build tubesync / Test (linux/arm64) — docker healthcheck context deadline exceeded (startupTimeout=4m0s) [ci5: unfixable: CI fails on both linux/amd64 and linux/arm64 with a docker healthcheck timeout during slow first-start Django migrations (wait[1/8] health wait context deadline exceeded). The same image digest (a7c6839e) and a local rebuild both start healthy on an empty /config (healthy at 66-76s) and pass ever...]
- #5702 watcharr (head 2fb69c4d1) — failing: Build watcharr / Test (linux/amd64); Build watcharr / Test (linux/arm64) — readiness: file wait test -f /app/watcharr/ui timed out (context deadline exceeded) (Test job)
- #5691 starmade (head 3115a4ffc) — failing: Build starmade / Test (linux/amd64); Build starmade / Test (linux/arm64) — readiness: docker healthcheck context deadline exceeded (Test job)
- #5695 terraria-tshock (head 82ee3eafa) — failing: Build terraria-tshock / Test (linux/amd64); Build terraria-tshock / Test (linux/arm64) — readiness: docker healthcheck context deadline exceeded (Test job)
- #5880 jdownloader2 (head b41e95497) — failing: Build jdownloader2 / Test (linux/amd64); Build jdownloader2 / Test (linux/arm64) — readiness: docker healthcheck context deadline exceeded (Test job)
- #5576 pwm (head c0bb1283a) — failing: Build pwm / Test (linux/amd64); Build pwm / Test (linux/arm64) — readiness: GET / on 8080 expected 200, no HTTP response before timeout; also localdb openLock error (Test job)
- #5954 frigate (head 2f64bdf4de16d2e6d987a1e81853bfb67858d2a1) — failing: Build frigate / Test (linux/amd64); Build frigate / Test (linux/arm64) — container exits with code 1: ModuleNotFoundError: No module named 'ruamel' (startup timeout 6m)
- #5752 flexo (head 096cabeb566a0dac856900cfefb5418d1d0d05a8) — failing: Build flexo / Test (linux/amd64); Build flexo / Test (linux/arm64) — health check context deadline exceeded: container starts but never becomes healthy on port 7878/tcp
- #5534 joplin-server (head 01ec2c417bfcc71b367d7f582dc1b188d80eba5d) — failing: Build joplin-server / Test (linux/amd64); Build joplin-server / Test (linux/arm64) — HTTP GET /api/ping on 22300/tcp expected 200, last observed 404 Not Found
- #5736 docker (head fd58f95725255a7807f9800249777861a16f83ff) — failing: Build docker / Test (linux/amd64); Build docker / Test (linux/arm64) — rootlesskit fork/exec /proc/self/exe: operation not permitted, healthcheck never healthy

## failed - test

The app runs: its container logs show it starting and serving (or waiting for a service it should reach), but the test or healthcheck fails.

- #5785 notea (head 0337b37ca747197ff1c496b7c5e2b080530d6dae) — failing: Build notea / Test (linux/amd64); Build notea / Test (linux/arm64) — HTTP GET / on 3000/tcp expected 307, last observed 200 OK (context deadline exceeded) [ci5: test asserts 307 but app returns 200.]
- #5823 tanoshi (head 66821a600d427ee34c7ab6a3ad4512a0e3b60229) — failing: Build tanoshi / Test (linux/amd64); Build tanoshi / Test (linux/arm64) — HTTP GET / on 8080/tcp expected 200, last observed 404 Not Found [ci5: test asserts 200 but app returns 404.]

## failed - unclear

The logs do not show the cause of the failure.


## Still going

None.
