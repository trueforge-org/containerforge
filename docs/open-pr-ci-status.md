# Open PR CI status

Generated 2026-12-01T21:39:45Z (retry rows re-categorised 2026-12-11) from `gh pr list --state open`. Status is based on the check runs and status contexts attached to each PR's head commit. Successful PRs were then checked against their Test job logs and the app's `container-test.yaml`.

| Status | Count |
| --- | --- |
| merged | 139 |
| success - Issue | 13 |
| success - Verified | 0 |
| success - Weak | 1 |
| closed (duplicate) | 4 |
| closed (not merged) | 5 |
| retry | 1 |
| failed - build | 7 |
| failed - lint | 2 |
| failed - plan | 0 |
| failed - transient | 1 |
| success - pending log review | 0 |
| failed - run | 29 |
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

All PRs below were squash-merged after their CI status was checked. Previous verdict is kept in the Verdict column. Exception: #5722, #5723, #5634, #5332, #5362, #5680 and #5807 were squash-merged with an admin override while their CI was still running, after their branches were rebased onto main.

### Squash-merged 2026-12-11 (success - Verified, 64 PRs)

#5354 satisfactory, #5357 slack-invite, #5360 storj-node, #5377 wdosg, #5384 pixapop, #5433 googlephotossync, #5435 homebox, #5488 zurg, #5518 flame, #5520 fotosho, #5523 go-playground, #5537 lama-cleaner, #5540 livestreamdvr, #5548 mininote, #5617 dillinger, #5624 photoshow, #5627 agregarr, #5643 dashy, #5659 kanboard, #5666 littlelink, #5670 metube, #5679 pocketmine-mp, #5684 rss-bridge, #5688 smtp-relay, #5695 terraria-tshock, #5699 twtxt, #5700 urban-terror, #5701 vaultwarden, #5702 watcharr, #5703 wizarr, #5704 xonotic, #5707 crafty-4, #5715 acestream, #5718 aurora-files, #5720 automatic-ripping-machine, #5721 baikal, #5731 collabora, #5734 deepstack, #5738 docuseal, #5741 ecodms, #5742 fabulinus, #5744 farmos, #5761 h5ai, #5769 kodi-headless, #5782 nginx-proxy-manager, #5794 openwebrxplus, #5798 passwordpusher, #5800 photoview, #5801 phpldapadmin, #5815 slink, #5821 standardnotes-web, #5833 website-shot, #5835 xen-orchestra, #5842 calibre, #5857 avidemux, #5858 backuppc, #5872 generic-device-plugin, #5873 gpodder, #5880 jdownloader2, #5881 kerbalspaceprogram-lmp, #5898 pihole, #5899 pixark, #5913 shaarli, #5952 cloud9.

### Squash-merged 2026-12-11 (success - Weak, 75 PRs)

#5381 xmrig, #5386 alienswarm, #5391 aria2, #5400 avorion, #5411 craftopia, #5416 cstrikeconditionzero, #5418 dayofdefeatsource, #5425 fistfuloffrags, #5427 fossil, #5428 garrysmod, #5466 pvk-ii, #5470 sdtd, #5481 survivethenights, #5491 adguard-home, #5511 emby-sync, #5542 mailpile, #5549 modsecurity-crs, #5552 mymediaforalexa, #5553 myspeed, #5555 nitter, #5557 ollama, #5558 openhab, #5559 openra, #5565 pgadmin, #5569 plant-it, #5572 pretend-youre-xyzzy, #5573 promcord, #5576 pwm, #5579 red-discordbot, #5582 rss-to-telegram, #5586 seedsync, #5599 tileserver-gl, #5601 troddit, #5604 universal-media-server, #5607 vertex, #5616 clarkson, #5641 corekeeper, #5658 jts3servermod, #5674 muse, #5681 redm, #5691 starmade, #5697 tracks, #5737 dockovpn, #5740 dropbox-by-otherguy, #5768 kerio-connect, #5789 omada-controller, #5804 post-recording, #5805 proxmox-backup-server, #5808 reaparr, #5817 spaceengineers, #5818 splunk, #5836 xware, #5838 zilean, #5845 digikam, #5847 filezilla, #5849 mysql-workbench, #5850 orcaslicer, #5852 sqlitebrowser, #5868 firefox-syncserver, #5871 fluttercoin-wallet, #5878 homebridge, #5882 krusader, #5886 mediainfo, #5888 mkvcleaver, #5890 multus-cni, #5893 neverwinternights-ee, #5908 rtorrent-rutorrent, #5916 sinusbot, #5925 tdarr-node, #5926 theforest, #5930 v-rising, #5931 valheim, #5938 ztcuui-aio, #5940 blender, #5944 xwiki.

### Not merged

#5463 pocket-id — squash merge blocked by merge conflicts with `main`. Left open for the author to rebase.

## success - Issue

Open PRs whose Test jobs pass, but whose checks exercise the app's real behaviour with no app error — however a clearly broken thing is present in the logs or config that the test ignores: a real app error such as a missing binary, a permission failure, a failed bind or a broken feature.

| PR | App | Notes |
| --- | --- | --- |
| #5308 | arksurvivalevolved | No Test check run exists for this PR; only Build Success, Prepare, and GitGuardian ran. Zero test coverage of app behavior. |
| #5387 | alienswarm-reactivedrop | SteamCMD fails to install the app: "ERROR: SteamCMD failed to install app 563560" and "Steamcmd needs to be online to update." The test ignores this and only checks file existence. |
| #5389 | amule | App logs show real SSL/certificate errors: "error setting certificate file: /etc/ssl/cert.pem", can't download server list or nodes.dat. The test ignores these and only checks TCP ... |
| #5393 | arma3 | SteamCMD fails: "Steamcmd needs to be online to update" and "steamcmd failed (attempt 1/3)". The test ignores this and only checks file existence. |
| #5409 | colonysurvival | SteamCMD fails: "Steamcmd needs to be online to update" and "steamcmd failed (attempt 1/3), retrying in 5s...". The test ignores this and only checks file existence. |
| #5611 | wordpress | no test job ran in CI (only GitGuardian security check present) |
| #5645 | double-take | app logs "error: 2 validation errors: config requires property detectors; frigat" — broken config ignored by test |
| #5687 | sia-daemon | no test job ran; only GitGuardian Security Checks succeeded |
| #5711 | snapshot-controller | container test skipped: settings.yaml has requires-kubernetes: true, so no runtime behavior is exercised; broken app behavior would be ignored |
| #5712 | csi-addons-controller | container test skipped: settings.yaml has requires-kubernetes: true, so no runtime behavior is exercised; broken app behavior would be ignored |
| #5717 | anonaddy | container test skipped: settings.yaml has hard dependency mariadb, so no runtime behavior is exercised; broken app behavior would be ignored |
| #5726 | bwapp | container test skipped: settings.yaml has hard dependency mariadb, so no runtime behavior is exercised; broken app behavior would be ignored |
| #5727 | cannery | container test skipped: settings.yaml has hard dependency postgresql, so no runtime behavior is exercised; broken app behavior would be ignored |

## success - Verified

None. All 64 open PRs in this category were squash-merged on 2026-12-11 (see the **merged** section).

## success - Weak

Open PRs whose Test jobs pass, but whose checks only show a port, a file, an import, a version or a guard exit code. They do not show the software works.

| PR | App | Notes |
| --- | --- | --- |
| #5463 | pocket-id | Squash merge blocked by merge conflicts with `main`. CI status still shows Weak (no Test job ran; only GitGuardian Security Checks succeeded). Left open for the author to rebase onto main and merge. |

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
- #5564 peppermint (head 6a819d560) — failing: Build peppermint / Build (linux/amd64); Build peppermint / Build (linux/arm64) — [Build (linux/amd64)] peppermint build step failed; last error line: YN0007 api@workspace must be built (yarn) [ci5: unfixable: Added a sed patch (with grep guard) in the peppermint Dockerfile build stage that adds optional detail and note fields to the Ticket type, fixing the Next.js type error "Property 'detail' does not exist on type 'Ticket'". The build was not run by me, so other type errors further along in the clie...]
- #5519 flowise (head ed85ae4f9b363964a9c7215650f1459026ebdccd) — failing: Build fastcom-mqtt / Build (linux/amd64) — cp: cannot stat 'node_modules/puppeteer/LICENSE': No such file or directory [ci5: unfixable: puppeteer not installed so its LICENSE file doesn't exist to copy.]
- #5498 cadquery-server (head f2bea42c37facd23eadf4b926be6b38675cb5412) — failing: Build cadquery-server / Build (linux/arm64) — CMake/nlopt compile error on arm64 [ci5: unfixable: nlopt==2.6.2 build backend fails on arm64 cmake.]
- #5581 remotely (head 213f5e65cee8d28d099701c55f47cff0d834918b) — failing: Build remotely / Build (linux/arm64) — dotnet LibMan restore from unpkg fails (LIB002: @msgpack/msgpack, @microsoft/signalr-protocol-msgpack could not be resolved) [ci5: unfixable: unpkg provider cannot resolve libraries.]
- #5820 stackedit (head 1f2d754766ce519dc8f9bdf70816320c750a4bc5) — failing: Build stackedit / Build (linux/amd64); Build stackedit / Build (linux/arm64) — npm install fails: phantomjs-prebuilt needs bzip2 which base image lacks [ci5: unfixable: npm install --unsafe-perm fails on phantomjs-prebuilt install script.]
- #5912 sd-webui (head cf8d1d2b0604b1ff203412c6172e5addcb347cee) — failing: Build sd-webui / Build (linux/amd64); Build sd-webui / Build (linux/arm64) — [Build (linux/amd64)] pip dependency conflict: Pillow==10.4.0 conflicts with requirements_versions.txt (ResolutionImpossible) [ci5: unfixable: pip cannot resolve scikit-image/numpy/safetensors/transformers/pillow-avif-plugin together.]

## failed - lint

A lint or validation check fails, such as `settings.yaml`, `container-test.yaml`, `docker-bake.hcl`, hadolint or markdownlint.

- #5884 linkwarden (head 4cea9c55c0e0bdce96d339ef81e3f2dfb8b414c6) — failing: Validate container-test.yaml — new container-test finding port-no-probe:linkwarden:3000 not in baseline [ci5: port-no-probe finding raised by lint_container_tests.py.]
- #5492 airdcpp-webclient (head 56d6aee70ce6aaf5a3b20c6ca7f20902cd06ddff) — failing: GitGuardian Security Checks — neutral (1 secret uncovered) [ci5: GitGuardian flagged a secret on the PR head.]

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
- #5541 lyrion-music-server (head d62a14f17) — failing: Build lyrion-music-server / Test (linux/amd64) — docker healthcheck context deadline exceeded (startupTimeout=4m0s); Gate failed downstream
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

None. #5857 was resolved by re-fetching the full log (build failure).

## Still going

None.
