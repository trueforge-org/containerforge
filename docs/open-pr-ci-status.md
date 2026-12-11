# Open PR CI status

Generated 2026-12-01T21:39:45Z (retry rows re-categorised 2026-12-11) from `gh pr list --state open`. Status is based on the check runs and status contexts attached to each PR's head commit. Successful PRs were then checked against their Test job logs and the app's `container-test.yaml`.

| Status | Count |
| --- | --- |
| merged | 0 |
| success - Issue | 22 |
| success - Verified | 0 |
| success - Weak | 0 |
| closed (duplicate) | 4 |
| closed (not merged) | 5 |
| retry | 1 |
| failed - build | 7 |
| failed - lint | 2 |
| failed - plan | 0 |
| failed - transient | 1 |
| success - pending log review | 153 |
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

## success - Issue

| PR | App | Notes |
| --- | --- | --- |
| #5874 | gravity | Test ignores app's failed unix socket bind. Minor but real for rootless runtime. UNVERIFIED auth comment still in config. |
| #5775 | local-ai | UNVERIFIED comment still on the healthz check. ffmpeg WARN logged and ignored (audio conversion fails). |
| #5664 | libredb-studio | Sample seeding and auth bootstrap both skipped because /app/data is not writable. Test passes anyway. Needs a writable /config or data path, or a check that these succeed. |
| #5660 | komga | Dockerfile has no kepubify step, so Kobo kepub conversion is broken. Same on both platforms. |
| #5461 | plexanisync | Startup traceback (IndexError in check_token_expiry, sync failed) on both arches is ignored; the passing check is only python --version. |
| #5863 | dashdot | UNVERIFIED marker on the HTTP / check (it passed with 200), and container logs show app errors (missing speedtest module, os-release ENOENT) the test ignores. |
| #5885 | makemkv | Container logs show makemkvcon failing to load libdriveio.so.0, which the test ignores; only HTTP, TCP and file checks ran. |
| #5921 | tandoor-recipes | Django warns the Vite manifest is missing (frontend assets absent), which the test ignores; only /openapi 200 is checked. |
| #5733 | damselfly | HTTP GET / 200 on 6363 is real; log ERROR 'Unable to start process: magick' (binary missing) is ignored by the test. Timeout comment stale. |
| #5451 | navidrome | /ping 200 on 4533 is real; logs warn transcoding will fail, ffmpeg is not installed in the image (Dockerfile), a genuinely broken feature. Stale /ping comment. |
| #5865 | deconz | tcp 8080/8443 and HTTP / pass, but start.sh logs 'sh: 1: udevadm: not found' and the test ignores it. Stale UNVERIFIED path/status and timing comments. |
| #5574 | protonmail-bridge | Runner only runs gpg --version; logs show 'failed to open dbus connection: dbus-launch not found' and keychain errors, a genuinely broken credential store the test ignores. |
| #5903 | rapidphotodownloader | Container up and /vnc.html 200 on 8080, but app logs ERROR that default Photo and Video destinations (/config/Pictures, /config/Videos) are invalid and the test ignores it. |
| #5922 | tasmoadmin | HTTP /login 200 and tcp 8080 passed, but PHP logs repeated session_start failures (missing /tmp/tasmoadmin/sessions) that the test ignores. |
| #5770 | lancache-dns | dig NS on 127.0.0.1 and file checks passed, but bind logs repeated 'open: /etc/bind/rndc.key: permission denied' and the test ignores it. |
| #5762 | hoobs | tcp 80 and file waits passed, but the app logs 'Unhandled Rejection: absolute srcpath does not exist' after listening, which the test ignores. Banned UNVERIFIED comment. |
| #5312 | domoticz | HTTP 200 and TCP 8080 passed, but the log repeatedly shows 'PluginSystem: Failed dynamic library load, install libpython3.x' that the test ignores. |
| #5343 | plex-utills | Log shows '[ERROR] PermissionError(1, Operation not permitted)' that the TCP-only test ignores; stale UNVERIFIED comment. |
| #5933 | wallos | Log prints the database-restore setup token value in plain text (credential leak) and PHP 'Permission denied' writing setup_token.db, which the test ignores. |
| #5924 | tdarr | HTTP / 200 and TCP passed, but logs show ERROR 'ffmpegPath not working', 'tdarr-ffmpeg: No such file' and ECONNREFUSED that the test ignores. |
| #5596 | strapi | Log shows 'EACCES: permission denied, open /config/com.strapi/config.json' during command load, which the test ignores; stale UNVERIFIED comments. |
| #5543 | maloja | Log prints the generated password value in plain text (credential leak); entrypoint.sh shows '[[: =568: syntax error' and '/docker-entrypoint.d' permission denied. |

## success - Verified

Open PRs whose Test jobs pass and whose checks exercise the app over HTTP or a health command, with no app error in the logs.

| PR | App | Notes |
| --- | --- | --- |

## success - Weak

Open PRs whose Test jobs pass, but whose checks only show a port, a file, an import, a version or a guard exit code.

| PR | App | Notes |
| --- | --- | --- |

## retry

Refreshed 2026-12-08 from the ci5 fix run. PRs listed here were processed: a fix or a rebase was pushed to the head (the sha is in the row) and the row records what was verified locally and the CI result of that head. Rows without a fix sha still need a CI rerun before they can be judged.

| PR | App | Result | Notes |
| --- | --- | --- | --- |
| #5512 | etesync | retry | Fix pushed 2026-12-08 (b4f68d3cf...): Fixed the etesync container test that failed on the /app/static assertion. /app/static is a directory created by collectstatic at build time, but container-test.yaml checked it with test -f, which always fails on a directory and caused the test wait to time out. Changed the assertion to an actual static file (/app/static/admin/css/base.css). Committed and pushed to feat/etesync-from-drafts; CI (amd64 test, arm64 t. Verified: HTTP GET /api/v1/authentication/is_etebase/ on port 8000 returns 200; test -f /app/etesync/manage.py OK; test -f /app/static/admin/css/base.css OK (fixed); test -f /app/venv/bin/uvicorn OK; test -f /usr/share/licenses/etesync/LICENSE OK; container starts on --read-only --tmpfs /tmp:rw,exec with e. Arch tested: amd64. Post-push lint: python3 scripts/lint_container_tests.py: 0 schema errors, 0 new findings; docker buildx bake --print: OK; no UNVERIFI. CI: Build Success pass / Build etesync / Build (linux/amd64) pass / Build etesync / Build (linux/arm64) pass / Build etesync / Merge pass / Build etesync / Plan pass / Build etesync / Test (linux/amd64) pass / Build etesync / Test (linux/arm. Not tested: Tests run with no env vars, exercising the SQLite default. PostgreSQL and Valkey paths (optional dependencies) are not tested locally because they need external services; TEST_MODE is OFF (no auth disabled); assertion coverage is the HTTP probe plus file-path checks via test -f inside the contain. |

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

CI is green, but the Test job logs have not been checked against the app yet.

| PR | App | Notes |
| --- | --- | --- |
| #5308 | arksurvivalevolved | CI green on head feefe136b; logs not yet reviewed against app. |
| #5354 | satisfactory | CI green on head 514005315; logs not yet reviewed against app. |
| #5357 | slack-invite | CI green on head bb35398b3; logs not yet reviewed against app. |
| #5360 | storj-node | CI green on head 2cb92714b; logs not yet reviewed against app. |
| #5377 | wdosg | CI green on head 314ef64e2; logs not yet reviewed against app. |
| #5381 | xmrig | CI green on head f0d88a680; logs not yet reviewed against app. |
| #5384 | pixapop | CI green on head 95653a28e; logs not yet reviewed against app. |
| #5386 | alienswarm | CI green on head e212c08b1; logs not yet reviewed against app. |
| #5387 | alienswarm-reactivedrop | CI green on head 9746e8fbf; logs not yet reviewed against app. |
| #5389 | amule | CI green on head 8bb48b470; logs not yet reviewed against app. |
| #5391 | aria2 | CI green on head 4f098bae5; logs not yet reviewed against app. |
| #5393 | arma3 | CI green on head d8d7d5266; logs not yet reviewed against app. |
| #5400 | avorion | CI green on head 5b10c3908; logs not yet reviewed against app. |
| #5409 | colonysurvival | CI green on head 2e3a79f31; logs not yet reviewed against app. |
| #5411 | craftopia | CI green on head ad5681eb4; logs not yet reviewed against app. |
| #5416 | cstrikeconditionzero | CI green on head 8f328aeaf; logs not yet reviewed against app. |
| #5418 | dayofdefeatsource | CI green on head adbe5694c; logs not yet reviewed against app. |
| #5425 | fistfuloffrags | CI green on head commit; logs not yet reviewed against app. |
| #5427 | fossil | CI green on head 0c060aefa; logs not yet reviewed against app. |
| #5428 | garrysmod | CI green on head 1fab80d7b; logs not yet reviewed against app. |
| #5433 | googlephotossync | CI green on head 43aee0958; logs not yet reviewed against app. |
| #5435 | homebox | CI green on head 1c3885c5f; logs not yet reviewed against app. |
| #5463 | pocket-id | CI green on head 9491bc721; logs not yet reviewed against app. |
| #5466 | pvk-ii | CI green on head 596f43a5d; logs not yet reviewed against app. |
| #5470 | sdtd | CI green on head 4c6b4f135; logs not yet reviewed against app. |
| #5481 | survivethenights | CI green on head 4442f50f9; logs not yet reviewed against app. |
| #5488 | zurg | CI green on head c9da64b9e; logs not yet reviewed against app. |
| #5491 | adguard-home | CI green on head 0b2a05af8; logs not yet reviewed against app. |
| #5511 | emby-sync | CI green on head b0a8f1d52; logs not yet reviewed against app. |
| #5518 | flame | CI green on head 17e2d68d9; logs not yet reviewed against app. |
| #5520 | fotosho | CI green on head 8a4ebf32b; logs not yet reviewed against app. |
| #5523 | go-playground | CI green on head d6bbe97ca; logs not yet reviewed against app. |
| #5537 | lama-cleaner | CI green on head 9e5d16cc6; logs not yet reviewed against app. |
| #5540 | livestreamdvr | CI green on head 0a8703bb5; logs not yet reviewed against app. |
| #5542 | mailpile | CI green on head 92f2f9f53; logs not yet reviewed against app. |
| #5548 | mininote | CI green on head 4477b4fe5; logs not yet reviewed against app. |
| #5549 | modsecurity-crs | CI green on head 6d47d3e23; logs not yet reviewed against app. |
| #5552 | mymediaforalexa | CI green on head a1dc643d3; logs not yet reviewed against app. |
| #5553 | myspeed | CI green on head 1fccd37ef; logs not yet reviewed against app. |
| #5555 | nitter | CI green on head cc238ebb0; logs not yet reviewed against app. |
| #5557 | ollama | CI green on head 770477031; logs not yet reviewed against app. |
| #5558 | openhab | CI green on head a1381082b; logs not yet reviewed against app. |
| #5559 | openra | CI green on head 643e27055; logs not yet reviewed against app. |
| #5565 | pgadmin | CI green on head 47e9991ef; logs not yet reviewed against app. |
| #5569 | plant-it | CI green on head 3643a9277; logs not yet reviewed against app. |
| #5572 | pretend-youre-xyzzy | CI green on head 80f938b6a; logs not yet reviewed against app. |
| #5573 | promcord | CI green on head 2e6d6c494; logs not yet reviewed against app. |
| #5576 | pwm | CI green on head c0bb1283a; logs not yet reviewed against app. |
| #5579 | red-discordbot | CI green on head 62db2ef76; logs not yet reviewed against app. |
| #5582 | rss-to-telegram | CI green on head b6f3e3437; logs not yet reviewed against app. |
| #5586 | seedsync | CI green on head eab63e070; logs not yet reviewed against app. |
| #5599 | tileserver-gl | CI green on head 9b19b9f77; logs not yet reviewed against app. |
| #5601 | troddit | CI green on head 463af80d2; logs not yet reviewed against app. |
| #5604 | universal-media-server | CI green on head 30fc6b2fe; logs not yet reviewed against app. |
| #5607 | vertex | CI green on head efb2b60cc; logs not yet reviewed against app. |
| #5611 | wordpress | CI green on head 3ecebb379; logs not yet reviewed against app. |
| #5616 | clarkson | CI green on head e4a08bd77; logs not yet reviewed against app. |
| #5617 | dillinger | CI green on head 071e79ee6; logs not yet reviewed against app. |
| #5624 | photoshow | CI green on head 883a5a5a3; logs not yet reviewed against app. |
| #5627 | agregarr | CI green on head 45af0f4fe; logs not yet reviewed against app. |
| #5641 | corekeeper | CI green on head f59b8499e; logs not yet reviewed against app. |
| #5643 | dashy | CI green on head b82288420; logs not yet reviewed against app. |
| #5645 | double-take | CI green on head b05d7ab96; logs not yet reviewed against app. |
| #5658 | jts3servermod | CI green on head 58650ce01; logs not yet reviewed against app. |
| #5659 | kanboard | CI green on head 9c263e37d; logs not yet reviewed against app. |
| #5666 | littlelink | CI green on head 9b1ba9f01; logs not yet reviewed against app. |
| #5670 | metube | CI green on head e14a7cf81; logs not yet reviewed against app. |
| #5674 | muse | CI green on head fa29c26ea; logs not yet reviewed against app. |
| #5679 | pocketmine-mp | CI green on head 3718851ae; logs not yet reviewed against app. |
| #5681 | redm | CI green on head e6d9c0612; logs not yet reviewed against app. |
| #5684 | rss-bridge | CI green on head cd25eb221; logs not yet reviewed against app. |
| #5687 | sia-daemon | CI green on head 601585ae8; logs not yet reviewed against app. |
| #5688 | smtp-relay | CI green on head fb06ec0b5; logs not yet reviewed against app. |
| #5691 | starmade | CI green on head 3115a4ffc; logs not yet reviewed against app. |
| #5695 | terraria-tshock | CI green on head 82ee3eafa; logs not yet reviewed against app. |
| #5697 | tracks | CI green on head 51edb03d1; logs not yet reviewed against app. |
| #5699 | twtxt | CI green on head 6ef8c5b61; logs not yet reviewed against app. |
| #5700 | urban-terror | CI green on head 0e82a230f; logs not yet reviewed against app. |
| #5701 | vaultwarden | CI green on head e69facf7c; logs not yet reviewed against app. |
| #5702 | watcharr | CI green on head 2fb69c4d1; logs not yet reviewed against app. |
| #5703 | wizarr | CI green on head 76fba6bc8; logs not yet reviewed against app. |
| #5704 | xonotic | CI green on head 458a2d58e; logs not yet reviewed against app. |
| #5707 | crafty-4 | CI green on head 60c6fb075; logs not yet reviewed against app. |
| #5711 | snapshot-controller | CI green on head a0b8fa5bf; logs not yet reviewed against app. |
| #5712 | csi-addons-controller | CI green on head ad5a67fa0; logs not yet reviewed against app. |
| #5715 | acestream | CI green on head a0c8b9904; logs not yet reviewed against app. |
| #5717 | anonaddy | CI green on head 6e014cf24; logs not yet reviewed against app. |
| #5718 | aurora-files | CI green on head 979cee5d9; logs not yet reviewed against app. |
| #5720 | automatic-ripping-machine | CI green on head 4afc4740b; logs not yet reviewed against app. |
| #5721 | baikal | CI green on head 9eb1d62ad; logs not yet reviewed against app. |
| #5726 | bwapp | CI green on head c97c9eeb1; logs not yet reviewed against app. |
| #5727 | cannery | CI green on head 95f8b7bea; logs not yet reviewed against app. |
| #5731 | collabora | CI green on head 9bcd1ecd5; logs not yet reviewed against app. |
| #5734 | deepstack | CI green on head 14fcadad6; logs not yet reviewed against app. |
| #5737 | dockovpn | CI green on head fa88070f6; logs not yet reviewed against app. |
| #5738 | docuseal | CI green on head 55489e66b; logs not yet reviewed against app. |
| #5740 | dropbox-by-otherguy | CI green on head 29faa59f7; logs not yet reviewed against app. |
| #5741 | ecodms | CI green on head abba41e68; logs not yet reviewed against app. |
| #5742 | fabulinus | CI green on head f18628caa; logs not yet reviewed against app. |
| #5744 | farmos | CI green on head 8f96777ec; logs not yet reviewed against app. |
| #5761 | h5ai | CI green on head b874f653f; logs not yet reviewed against app. |
| #5768 | kerio-connect | CI green on head 82748b323; logs not yet reviewed against app. |
| #5769 | unknown | CI green on head commit; logs not yet reviewed against app. |
| #5782 | nginx-proxy-manager | CI green on head 96f9afe0b; logs not yet reviewed against app. |
| #5789 | omada-controller | CI green on head 0b3351814; logs not yet reviewed against app. |
| #5794 | openwebrxplus | CI green on head 4dff096e3; logs not yet reviewed against app. |
| #5798 | passwordpusher | CI green on head a77aa7d3d; logs not yet reviewed against app. |
| #5800 | photoview | CI green on head 360f51c0e; logs not yet reviewed against app. |
| #5801 | phpldapadmin | CI green on head 5bb1d55eb; logs not yet reviewed against app. |
| #5804 | post-recording | CI green on head 2deaa1067; logs not yet reviewed against app. |
| #5805 | proxmox-backup-server | CI green on head 976551dbe; logs not yet reviewed against app. |
| #5808 | reaparr | CI green on head 37bf7e35d; logs not yet reviewed against app. |
| #5815 | slink | CI green on head 310f889c1; logs not yet reviewed against app. |
| #5817 | spaceengineers | CI green on head d95be0bd0; logs not yet reviewed against app. |
| #5818 | splunk | CI green on head 75446f04a; logs not yet reviewed against app. |
| #5821 | standardnotes-web | CI green on head c8a915e3b; logs not yet reviewed against app. |
| #5833 | website-shot | CI green on head 6e7f76afc; logs not yet reviewed against app. |
| #5835 | xen-orchestra | CI green on head 80b5d6c2c; logs not yet reviewed against app. |
| #5836 | xware | CI green on head 1f57693f4; logs not yet reviewed against app. |
| #5838 | zilean | CI green on head 53b908d56; logs not yet reviewed against app. |
| #5842 | calibre | CI green on head 45891c63e; logs not yet reviewed against app. |
| #5845 | digikam | CI green on head 1cd98ba48; logs not yet reviewed against app. |
| #5847 | filezilla | CI green on head 10623c4ee; logs not yet reviewed against app. |
| #5849 | mysql-workbench | CI green on head 8402cb0a2; logs not yet reviewed against app. |
| #5850 | orcaslicer | CI green on head 53b38df9b; logs not yet reviewed against app. |
| #5852 | sqlitebrowser | CI green on head 1e4b8b122; logs not yet reviewed against app. |
| #5857 | avidemux | CI green on head 797eca2ff; logs not yet reviewed against app. |
| #5858 | backuppc | CI green on head aafa9b339; logs not yet reviewed against app. |
| #5868 | firefox-syncserver | CI green on head 97697e899; logs not yet reviewed against app. |
| #5871 | fluttercoin-wallet | CI green on head 96fe71f85; logs not yet reviewed against app. |
| #5872 | generic-device-plugin | CI green on head 5917a34a2; logs not yet reviewed against app. |
| #5873 | gpodder | CI green on head 1fabc0dc5; logs not yet reviewed against app. |
| #5878 | homebridge | CI green on head c8d986326; logs not yet reviewed against app. |
| #5880 | jdownloader2 | CI green on head b41e95497; logs not yet reviewed against app. |
| #5881 | kerbalspaceprogram-lmp | CI green on head bd3a39a1b; logs not yet reviewed against app. |
| #5882 | krusader | CI green on head 52580fbdc; logs not yet reviewed against app. |
| #5886 | mediainfo | CI green on head 1da115dca; logs not yet reviewed against app. |
| #5888 | mkvcleaver | CI green on head f58078e7f; logs not yet reviewed against app. |
| #5890 | multus-cni | CI green on head 779bd5dd1; logs not yet reviewed against app. |
| #5893 | neverwinternights-ee | CI green on head commit; logs not yet reviewed against app. |
| #5898 | pihole | CI green on head 96e621226; logs not yet reviewed against app. |
| #5899 | pixark | CI green on head e4d0e51ab; logs not yet reviewed against app. |
| #5908 | rtorrent-rutorrent | CI green on head 5fed01dcd; logs not yet reviewed against app. |
| #5913 | shaarli | CI green on head c4f444eca; logs not yet reviewed against app. |
| #5916 | sinusbot | CI green on head 311dd0d09; logs not yet reviewed against app. |
| #5925 | tdarr-node | CI green on head 3be8e4022; logs not yet reviewed against app. |
| #5926 | theforest | CI green on head 637721cf8; logs not yet reviewed against app. |
| #5930 | v-rising | CI green on head 1cede6109; logs not yet reviewed against app. |
| #5931 | valheim | CI green on head 9db496f95; logs not yet reviewed against app. |
| #5938 | ztcuui-aio | CI green on head ab5a8680a; logs not yet reviewed against app. |
| #5940 | blender | CI green on head e4a28e03b; logs not yet reviewed against app. |
| #5944 | xwiki | CI green on head 9be28a05a; logs not yet reviewed against app. |
| #5952 | cloud9 | CI green on head c6499cd25; logs not yet reviewed against app. |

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
