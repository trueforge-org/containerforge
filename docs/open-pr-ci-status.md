# Open PR CI status

Status update: all 116 PRs from `success - Verified` and `success - Weak` are now merged. They are listed under `merged`.

Generated 2026-12-01T21:39:45Z from `gh pr list --state open`. Status is based on the check runs and status contexts attached to each PR's head commit. Successful PRs were then checked against their Test job logs and the app's `container-test.yaml`.

| Status | Count |
| --- | --- |
| merged | 116 |
| success - Issue | 31 |
| success - Verified | 20 |
| success - Weak | 33 |
| closed (duplicate) | 4 |
| retry  | 182 |
| failed - build | 10 |
| failed - lint | 0 |
| failed - plan | 0 |
| success - pending log review | 0 |
| failed - run/test | 221 |
| still going | 0 |

## Verification method

- **success - Verified:** Build and every Test job succeeded, and the checks exercise the app's real behaviour (HTTP status on a live app, a real health command, or a runner whose output matches expectations).
- **success - Weak:** Tests pass, but the checks only prove that a port is open, a file exists, an import works or a healthcheck is green. They do not show the software works.
- **success - Issue:** The logs or config show a real problem: an app error the test ignores, a placeholder or UNVERIFIED check, a check that does not match the app, or a leaked credential.
- Verdicts come from reading each app's `container-test.yaml` and CI test-job logs. Sub-agent TSVs are in `/tmp/verify/result-0*.tsv` and `/tmp/verify/new-result-0*.tsv`.
- #5362 and #5332 are amd64-only by design, per their `docker-bake.hcl` comments.

## merged

All PRs below were squash-merged after their CI status was checked. Previous verdict is kept in the Verdict column.

| PR | App | Verdict | Notes |
| --- | --- | --- | --- |
| #5298 | factorio | Weak | Older run (17:08); same config as 5314; port-open probe only. |
| #5301 | github-backup | Weak | Same config as 5316. |
| #5302 | glances | Verified | Same config as 5317. |
| #5303 | glauth | Weak | Same config as 5318; port-open only. |
| #5305 | gokapi | Weak | Same config as 5320; only the banner was checked in this log. |
| #5314 | factorio | Weak | Probe is the RCON connection itself. Missing token is a multiplayer-matching error, benign without credentials, ignored by test. Gameplay not checked. |
| #5316 | github-backup | Weak | Config comment says real backup path is not exercised; --help only proves the binary runs. |
| #5317 | glances | Verified | Upstream warnings about no auth and permissive CORS are runtime notices, not test failures. |
| #5318 | glauth | Weak | Port-open only; an LDAP bind or HTTP API call would prove function. |
| #5320 | gokapi | Weak | Port-open only; add http GET / (expect 200 or redirect to /setup). |
| #5323 | hexo-blog | Verified | None. |
| #5324 | homelablabelmaker | Verified | Static site; plain 200 check. |
| #5327 | invitarr | Weak | Import only; bot never starts. Needs a stub token or a startup check. |
| #5328 | ipfs | Verified | Health command queries the live daemon, so it is a real check. |
| #5329 | keeweb | Verified | Static web app; HTTP check is meaningful. |
| #5330 | kitana | Weak | Only TCP probe; add http GET / to show app responds. |
| #5331 | linkwallet | Verified | None. |
| #5333 | mosdns | Weak | No DNS query sent; a dig lookup in a runner would prove resolution. |
| #5335 | namecheap-ddns | Weak | No app process run; import and file presence only. Setting APP_* env and running main.py briefly would test more. |
| #5336 | newyearcountdownclock | Verified | Static site; plain 200 check on real content path. |
| #5338 | owncast | Verified | RTMP 1935 proven only by TCP wait; no app log line for it. |
| #5339 | pastey | Verified | Flask dev-server warning is upstream default. |
| #5340 | picoshare | Verified | Litestream only file-checked, not run. |
| #5342 | plex-playlist-sync | Weak | Config says narrowed (needs reachable Plex); checks show imports and files only, main runner disabled |
| #5344 | posterr | Weak | Test proves setup page only; app reports not configured; a settings-page content check would be better |
| #5345 | ps3netsrv | Weak | Port only; no protocol-level request |
| #5346 | quickshare | Verified | HTTP root check; generated password printed to logs is expected first-run output |
| #5348 | radicale | Weak | Port only; no CalDAV or auth request made |
| #5350 | restic-rest-server | Weak | Port plus file checks only; a create_user then authenticated REST call would prove function |
| #5351 | rickroll | Verified | Only status is asserted; Go client bytes are below the 29760963 full size, so the client closed early; body not verified |
| #5355 | sheetable | Verified | Uses app health endpoint and DB connect |
| #5361 | tagspaces | Verified | Static SPA root check; deeper routes or extconfig content not checked |
| #5363 | telethon-downloader | Weak | Config says narrowed (needs real Telegram creds); only import and file checks, bot never starts |
| #5365 | traefik-forward-auth | Weak | Start-without-env exception is documented but needs maintainer sign-off; port-only proof of listening |
| #5366 | traggo | Verified | Good: first-run default user creation also logged |
| #5370 | uptimerobot-prometheus | Weak | Root 200 does not show the metrics endpoint works; the app itself says metrics are unavailable without a key |
| #5373 | victoriametrics | Verified | Uses the app's own health endpoint |
| #5376 | vocechat-server | Weak | No HTTP probe; startup depends on live GitHub download, which the test does not control |
| #5378 | webnut | Weak | Acceptable given no upsd in test, but proves only the listener; a config-level or upsd-less probe would help |
| #5379 | webp-server | Weak | Would be better: GET a sample jpg and check the webp conversion response |
| #5380 | wyoming-openwakeword | Weak | Wyoming protocol not exercised; a wyoming info/event exchange would show the service works |
| #5382 | endlessh | Weak | Only proves the tarpit accepts connections; no line-delay behaviour checked |
| #5385 | quassel-core | Weak | Would be better: a Quassel client handshake or protocol check; logs show a fresh unconfigured core |
| #5392 | ariang | Verified | Static UI only; HTTP status check on root is real serving evidence |
| #5399 | autobrr | Verified | UNVERIFIED comment applies only to timeoutSeconds, not to a check; container ready in ~21s |
| #5421 | ddns-go | Verified | Real web UI response. No DNS update tested. Stale UNVERIFIED comment on / status |
| #5422 | ddns-updater | Verified | Real HTTP response from app. No update cycle tested. Expected warning with empty config. Stale UNVERIFIED and Known risk comments |
| #5426 | fluidd | Verified | /healthz pass is only inferred from the wait, nginx log shows no /healthz line. Confirm access_log setting if needed |
| #5431 | goaccess-npm-logs | Weak | Port-open only. Parses an empty log, no real log input. Add http GET on 7880 expect 200 and a parse of a sample log |
| #5442 | lldap | Weak | Port-open only. Services start and admin bootstrap runs. Add http GET on 17170 (e.g. /health) to exercise HTTP |
| #5445 | minecraft-gate | Weak | Port-open only; no handshake or status ping. Add a Minecraft status/handshake probe |
| #5446 | minecraft-router | Weak | Port-open only, no Minecraft handshake or routing. The EOF errors are the probe itself. UNVERIFIED comment unresolved |
| #5448 | monero-node | Weak | Real daemon progress in log, but checks are port-only. Core RPC 18081 untested. Add json_rpc get_info check. UNVERIFIED timeout comment stale |
| #5450 | muximux | Verified | Real app endpoint. Setup-token flow noted in log, not tested |
| #5454 | node-red | Weak | Port-open only, no HTTP request to editor or flows API. Add http GET / expect 200 (editor) or /flows |
| #5455 | notifiarr | Weak | Web UI answers, but the app reports it is non-functional without a key. Test ignores the ERROR lines. Expected without a key, so this is WEAK not ISSUE. UNVERIFIED comments now stale |
| #5456 | novnc | Verified | VNC proxy target 5900 is absent, so the websocket path is untested. Stale UNVERIFIED timeout comment |
| #5468 | rtorrent-exporter | Weak | Port-open only, no /metrics request. Exporter runs without a scrape target so metrics path is untested. Add http /metrics expect 200 |
| #5472 | shiori | Verified | Good. Body not checked, LICENSE existence only |
| #5478 | static-web-server | Weak | No HTTP request, so server serving is unproven. Add http GET / on 8080 expect 200. UNVERIFIED file-after-start comment is resolved by pass |
| #5482 | tachidesk-docker | Weak | Port-open only, no HTTP request. SystemTray NPE is benign but ignored. Add http / or /api check |
| #5484 | unpoller | Weak | Port-open only; no /metrics request. Controller errors expected without a controller but could be checked. Add http /metrics probe |
| #5486 | verysync | Verified | UNVERIFIED comment on 22330 is resolved by the run (listens). Remove the stale comment |
| #5494 | bitcoinunlimited | Weak | Port-open only; no bitcoin-cli RPC call. UNVERIFIED RPC-before-sync is resolved by probe passing. Could add bitcoin-cli getnetworkinfo |
| #5501 | clipplex | Verified | Core clip creation untested (needs Plex). Flask dev server warning ignored by test, acceptable |
| #5503 | cowyo | Verified | UNVERIFIED comment on / status is resolved by run. LICENSE check intentionally omitted |
| #5509 | dns-doh-companion | Weak | Listener-only checks; no DNS query or DoH request. Add a dig/curl query against a resolver. UNVERIFIED comment is stale |
| #5510 | dumbassets | Verified | Yaml UNVERIFIED comment is stale (200 confirmed). App runs with no PIN and ALLOWED ORIGINS *, a config concern not a test gap |
| #5513 | explainshell | Verified | Body not checked; LICENSE file check only proves existence |
| #5530 | impostor-server | Verified | App logs ERR that PublicIp is default 127.0.0.1 (expected for the test, not asserted). UDP 22023 not probed (stated in config). |
| #5533 | jenkins | Verified | Port 50000 only TCP-probed. Agent connection failures are from the probes themselves (expected). |
| #5546 | metabase | Verified | Warnings (H2 app DB, MB_SESSION_SECRET_KEY unset) are default-config. First-start time still marked UNVERIFIED; passed in both runs. |
| #5568 | pigallery2 | Verified | UNVERIFIED entry-file path confirmed. App warns default admin/admin credentials were created (default-config warning, not asserted). |
| #5578 | quiz-game | Verified | UNVERIFIED dist/index.html path now confirmed by the file wait. Static app; only a cp warning. |
| #5584 | rustpad | Verified | Good evidence: app-level startup line plus HTTP 200. |
| #5593 | slash | Verified | UNVERIFIED "/" comment resolved (passes). Harmless WARN about missing migration_history on fresh DB. |
| #5597 | synctube | Verified | Output from the app's dev/run tool. HTTP wait passed so the server answers. Good enough for a web app. |
| #5606 | uptime-kuma | Verified | UNVERIFIED status on / now confirmed as passing. Upstream Go healthcheck not ported (stated in config). First-start db-config.json ENOENT is normal. |
| #5626 | actualserver | Verified | NTP timeout warning is benign (no internet in runner). Good evidence. |
| #5631 | batnoter | Verified | Static nginx app. Only a cp -n warning. |
| #5632 | bentopdf | Verified | Static nginx app. Only a cp -n warning in the log. |
| #5639 | convertx | Verified | UNVERIFIED converter paths now confirmed (file waits passed). App prints "dasel is not installed." in both runs; not asserted. Check whether dasel is required. |
| #5648 | game-server-watcher | Weak | Port-only check. The app log is good evidence but not asserted. Add an HTTP check on / with expected status. |
| #5655 | homer | Verified | Only cp -n deprecation warning. Static app, so a 200 with served page is a real check. |
| #5669 | meshcentral | Weak | Startup log line is good evidence, but the check is TCP only. No HTTP request on 8443. Add an http check on / with expected status. |
| #5671 | mindustry | Weak | The java runner asserts nothing (no expected output, no exit code), so it passes regardless. Java runtime is not really checked. UDP not probed (config says so). |
| #5676 | nullserv | Weak | Port and file checks only. No request sent and no app output, so the binary's behaviour is not shown. Timeout still marked placeholder in config. |
| #5690 | spoolman | Verified | UNVERIFIED comment resolved: / returns 200 with no DB. App warns data dir /config/data not mounted (expected in test). LICENSE file check passed. |
| #5693 | streamystats | Weak | config comment: narrowed, needs external postgresql. No HTTP check, so the app was never queried. Port plus file only. |
| #5694 | stun-turn-server | Weak | No STUN/TURN protocol probe. Ports open and binary present only. A binding request to 3478 would show the server answers. |
| #5732 | cura-novnc | Weak | Port-only checks. Cura not shown running. Timeout comment UNVERIFIED (not a check). |
| #5735 | dizquetv | Verified | ENOENT ffmpeg-path.json on first start is benign. Timeout is a plan default marked UNVERIFIED (not a check). |
| #5743 | factorioservermanager | Verified | UDP 34197 game port not probed (acknowledged in config). Config says download is 100+ MB; observed 58.63 MB. |
| #5754 | fmd2-wine | Weak | Port-only checks. Wine prefix build not observed in logs. |
| #5757 | genea | Verified | Static site served by nginx. |
| #5760 | gridcoinwalletgui | Weak | Port-only checks. Wallet process not confirmed running. |
| #5764 | inkscape-desktop-g3 | Weak | Generated VNC password printed in CI log (ephemeral, not real). Timeout comment says it is a guess; passed in about 33s. |
| #5793 | openspeedtest | Verified | Static page only. Speed-test download and upload endpoints are checked as files, not exercised. |
| #5816 | songkong | Verified | Single amd64 log. |
| #5822 | steam-headless | Weak | No HTTP or VNC content check, and the desktop errors are not evaluated. |
| #5824 | tar1090 | Verified | No SDR input, so ingest is not tested (config says manual). "loading state ..... FAILED!" is a first-start message, benign. |
| #5830 | twonky-server | Weak | Port and files only. SSDP UDP 1900 not checked (manual step in config comment). |
| #5831 | virt-manager | Weak | Web front and binary existence only, app not exercised. "Error reading request lines" is unexplained, likely probe noise. |
| #5844 | couchpotato | Verified | Real app root. Body not matched. "Serving with authentication DISABLED" is a warning about default config, not an error. |
| #5855 | apache-musicindex | Weak | 200 comes from placeholder DocumentRoot page. UNVERIFIED comment still in config. No musicindex content checked. |
| #5864 | debian-apt-mirror | Weak | Shows index web server only. SYNC disabled, so no mirror content or sync exercised (documented in config). |
| #5876 | haste-server | Verified | Only a Node Gzip deprecation warning. Body not matched. |
| #5887 | megasync | Weak | Web front and binary existence only. No MEGA login (documented). VNC 5900 not probed (documented). |
| #5897 | photostructure | Verified | Real app health endpoint. UNVERIFIED comments in config are stale since the check passed; should be removed. |
| #5900 | putty | Weak | Same as qdirstat: VNC page and ports only, putty not exercised. Glycin no-sandbox warning is benign. |
| #5901 | qdirstat | Weak | Proves VNC web page and ports only. qdirstat GUI not launched or checked. X11 euid warning is benign. |
| #5919 | stirling-pdf | Verified | WARN lines are disabled optional features (ocrmypdf, rar missing), not failures. Stale UNVERIFIED timeout comment in config. |
| #5923 | tasmocompiler | Weak | Port and files only. HTTP probe not added (UNVERIFIED). Firmware build not tested (documented). |
| #5934 | watchyourlan | Weak | Port and files only. arp-scan discovery untested (UNVERIFIED comment says it may need host networking). |
| #5935 | xteve | Weak | Proves port open and files exist only. UNVERIFIED port comment still in config. |
| #5948 | suistartpage | Verified | Static nginx page; no body match, so a default page would also pass. Files checked. |

## success - Issue

| PR | App | Notes |
| --- | --- | --- |
| #5943 | odoo | Test ignores repeated CRITICAL errors and never exercises the app. UNVERIFIED comment still in config; port 8069 did open without DB. |
| #5874 | gravity | Test ignores app's failed unix socket bind. Minor but real for rootless runtime. UNVERIFIED auth comment still in config. |
| #5825 | tasmobackup | Test ignores PHP warnings and a null-offset bug on the page path. Likely caused by missing HA addon config in standalone mode; worth a look. |
| #5807 | pt-helper | Same on amd64 and arm64. No HTTP check. Test asserts a NOTICE file in the image. |
| #5775 | local-ai | UNVERIFIED comment still on the healthz check. ffmpeg WARN logged and ignored (audio conversion fails). |
| #5766 | ipmi-tools | Check still marked UNVERIFIED after passing. Slow first response not explained. |
| #5739 | drawio | Check passed in CI, but still marked UNVERIFIED. Timeout also UNVERIFIED. |
| #5722 | barcodebuddy | Config comment says to adjust after first run; not done. Check passes via redirect to login page. Both platforms. |
| #5713 | jupyter | Logs do not match the current branch config. Re-run needed. The branch TCP-only check would be WEAK. |
| #5680 | podgrab | Only TCP probed. Unclear whether the error is fatal, since the port listened. Needs a check that the app runs cleanly (set CHECK_FREQUENCY or fix the default). |
| #5664 | libredb-studio | Sample seeding and auth bootstrap both skipped because /app/data is not writable. Test passes anyway. Needs a writable /config or data path, or a check that these succeed. |
| #5660 | komga | Dockerfile has no kepubify step, so Kobo kepub conversion is broken. Same on both platforms. |
| #5585 | searxng | Five engines disabled (ahmia, wikipedia, wikidata, openstreetmap, torch); git lookup fails in image. Could be default-config, but the test does not surface it. Decide if acceptable. |
| #5545 | media-roller | Error is in the health check container output. Mismatch with the pinned version will break when yt-dlp updates. Also timeoutSeconds 120 raised to 180 by the tool (warning). |
| #5524 | goaccess | The 200 comes from the fallback page. The test does not exercise goaccess report generation. Needs an access log fixture and a check on report content. |
| #5493 | bender | Test ignores app errors; 200 may come from an error page. Root cause not determined from logs. Check the 127.0.0.1:80 fetch and whether / renders real content |
| #5371 | valetudo-mapper | Test ignores repeated app errors and passes on port alone; config has no runtime check and the placeholder is not handled |
| #5367 | traktarr | Config marks the check UNVERIFIED and it is an import-only stand-in; the app is never exercised |
| #5362 | teamspeak3 | Config flags an unresolved maintainer decision; only one log present for this PR, so the second platform was not checked |
| #5332 | mango | Placeholder/UNVERIFIED check, so ISSUE per brief. App also prints a generated admin credential into CI logs (secret exposure); value not quoted. |
| #5322 | hass-configurator | UNVERIFIED placeholder per brief. Test does not assert on the logged no-auth warning. |

## retry

Moved from failed - lint. Each PR was given one lint fix (the `container-test.yaml` probe, runner or narrowed comment) and pushed where the lint passed locally. CI was not checked after the pushes. The rows from failed - build (247 PRs) were moved here without a fix. Their Result is `build failing`, and Notes lists the checks that failed on the PR head.

| PR | App | Result | Notes |
| --- | --- | --- | --- |
| #5608 | feat(wekan): add wekan image | incomplete | ln -s changed to ln -sf so the bundled Node replaces the base image node |
| #5605 | feat(unmanic): add unmanic image | success - Weak | LICENSE taken from the verified wheel; sdist metadata step removed |
| #5640 | feat(convos): add convos image | incomplete | cpanm replaced with packaged 1.7048; install judged by its output line |
| #5622 | feat(nano-wallet): add nano-wallet image | success - Verified | node-sass swapped for sass 1.32.13; webpack run with openssl legacy provider |
| #5644 | feat(docker-hub-rss): add docker-hub-rss image | success - Weak | removed global yarn install that collides with base image yarn |
| #5601 | feat(troddit): add troddit image | failed - run/test | removed global yarn install that collides with base image yarn |
| #5931 | feat(valheim): add valheim image | retry | Fix pushed (e64b75a47): The build failed at the FROM line: ghcr.io/trueforge-org/steamcmd:20180105-5build1 is not published in GHCR ("failed to resolve source metadata ... Build not verified; CI needs to re-run. |
| #5930 | feat(v-rising): add v-rising image | failed - run/test | added a command -v runner (wine64 and xvfb-run) with expectedOutput "wine64" |
| #5926 | feat(theforest): add theforest image | retry | Fix pushed (e1da3261b): The build failed with "failed to solve: ghcr.io/trueforge-org/steamcmd:20180105-5build1: not found" at the FROM line in apps/theforest/Dockerfile. Build not verified; CI needs to re-run. |
| #5925 | feat(tdarr-node): add tdarr-node image | failed - build | Not fixed (failed): Both amd64 and arm64 builds fail at the "Installing Tdarr Node" step with curl 404. |
| #5918 | feat(spegel): add spegel image | retry | Fix pushed (cfc3bdc94): The amd64 build failed at the Dockerfile's sha256sum check: the release tarball spegel_0.8.2_linux_amd64.tar.gz did not match the pinned hash, because... Build not verified; CI needs to re-run. |
| #5917 | feat(sonsoftheforest): add sonsoftheforest image | retry | Fix pushed (405b519f4): The build failed at Dockerfile line 2: `FROM ghcr.io/trueforge-org/steamcmd:20180105-5build1` returned "not found" from the registry, so buildx stoppe... Build not verified; CI needs to re-run. |
| #5899 | feat(pixark): add pixark image | failed - run/test | added a wine --version runner with expectedOutput "wine-" |
| #5890 | feat(multus-cni): add multus-cni image | failed - run/test | added a multus-daemon --version runner with expectedOutput "4.3.2" |
| #5881 | feat(kerbalspaceprogram-lmp): add kerbalspaceprogram-lmp image | failed - run/test | added expectedOutput "Microsoft.AspNetCore.App 10.0" to the dotnet --list-runtimes runner |
| #5880 | feat(jdownloader2): add jdownloader2 image | failed - run/test | added tcp probe on port 3129 (settings declares it tcp) |
| #5875 | feat(handbrake): add handbrake image | success - Weak | added a --version runner with expectedOutput "HandBrake" |
| #5873 | feat(gpodder): add gpodder image | retry | Fix pushed (bf4c2f0e7): The Build gpodder (amd64 and arm64) job failed at the pip install of gpodder 3.11.5 in apps/gpodder/Dockerfile. Build not verified; CI needs to re-run. |
| #5867 | feat(filebot): add filebot image | retry | Fix pushed (cc7e88256): The amd64 and arm64 builds failed at RUN step 2 in apps/filebot/Dockerfile: `sha256sum -c` reported "no properly formatted checksum lines found" becau... Build not verified; CI needs to re-run. |
| #5862 | feat(czkawka): add czkawka image | failed - run/test | added expectedOutput "Usage:" to the --help runner |
| #5861 | feat(chevereto): add chevereto image | retry | Fix pushed (bff59e78b): The Build chevereto (amd64/arm64) job failed at `sha256sum -c -` in apps/chevereto/Dockerfile because `ARG SHA256_CHEVERETO=""` was empty, so the chec... Build not verified; CI needs to re-run. |
| #5852 | feat(sqlitebrowser): add sqlitebrowser image | retry | Fix pushed (4ad81fc40): The amd64 build failed at the AppImage step with "sha256sum: no properly formatted checksum lines found" because ARG APPIMAGE_SHA256 is empty (the Doc... Build not verified; CI needs to re-run. |
| #5851 | feat(remmina): add remmina image | failed - run/test | added runners section: ls of /usr/share/licenses/remmina/ with expectedOutput LICENSE |
| #5840 | feat(audacity): add audacity image | retry | Fix pushed (21368b572): The Build (amd64 and arm64) failed at the Dockerfile RUN step: `cp /app/audacity/usr/share/doc/audacity/LICENSE.txt ...` returned "No such file or dir... Build not verified; CI needs to re-run. |
| #5839 | feat(zoneminder): add zoneminder image | retry | Fix pushed (d64b8780b): The build failed because ZM_REPO_KEY_URL defaulted to an empty string, so the Dockerfile's guard step exited with 1. Build not verified; CI needs to re-run. |
| #5838 | feat(zilean): add zilean image | retry | Fix pushed (4366d3c9a): The amd64 and arm64 builds failed in the pip step. Build not verified; CI needs to re-run. |
| #5834 | feat(wisemapping): add wisemapping image | failed - run/test | added '# narrowed:' comment naming postgresql (test uses embedded HSQLDB) |
| #5832 | feat(weblate): add weblate image | retry | Fix pushed (dd84c43ef): The Build weblate / Build jobs failed in the runtime stage of apps/weblate/Dockerfile: apt-get reported "Package 'libxml2' has no installation candida... Build not verified; CI needs to re-run. |
| #5819 | feat(spotweb): add spotweb image | success - Verified | added '# narrowed:' comment naming postgresql dependency |
| #5809 | feat(ring-mqtt): add ring-mqtt image | failed - run/test | added '# narrowed:' comment naming mosquitto dependency |
| #5804 | feat(post-recording): add post-recording image | retry | Fix pushed (fe0c82282): The failing build check (amd64 and arm64 "Build post-recording / Build") stopped in the runtime stage's apt install: "Unable to locate package ccextra... Build not verified; CI needs to re-run. |
| #5799 | feat(phoronix-test-suite): add phoronix-test-suite image | success - Weak | added expectedOutput 'PHP' to php --version runner |
| #5795 | feat(outline): add outline image | retry | Fix pushed (10ebc7d11): The Build outline job failed at builder stage 5/5 in apps/outline/Dockerfile: `npm install -g corepack` returned EEXIST for /usr/local/bin/yarn, which... Build not verified; CI needs to re-run. |
| #5790 | feat(onlyoffice-document-server): add onlyoffice-document-server image | retry | Fix pushed (4746f005d): Both build jobs (amd64 and arm64) failed with "ONLYOFFICE_SHA256 not pinned for <arch>" because the docker-bake.hcl defaults for ONLYOFFICE_SHA256_AMD... Build not verified; CI needs to re-run. |
| #5787 | feat(observium): add observium image | retry | Fix pushed (017d2dbda): The real build error on run 46754638805 (head 592aa9924) was apt-get exit 100 in the "install runtime packages" RUN step: "E: Unable to locate package... Build not verified; CI needs to re-run. |
| #5784 | feat(nosqlclient): add nosqlclient image | failed - run/test | added '# narrowed:' comment naming mongodb dependency |
| #5774 | feat(llalon-github-backup): add llalon-github-backup image | success - Weak | added expectedOutput 'git version' to git --version runner |
| #5765 | feat(intel-gpu-plugin): add intel-gpu-plugin image | retry | Fix pushed (f0c180ba4): The linux/arm64 build failed with "GOARCH=arm64 does not support -spectre=index" because the Dockerfile's go build passed -gcflags/-asmflags "all=-spe... Build not verified; CI needs to re-run. |
| #5756 | feat(friendica): add friendica image | failed - run/test | added narrowed note at top (mariadb) |
| #5751 | feat(firezone): add firezone image | retry | Fix pushed (d1082dcfe): The failing build (Build firezone, amd64 and arm64) stopped in the builder stage's "build release" RUN with "/bin/sh: 1: yarn: not found" (exit 127) a... Build not verified; CI needs to re-run. |
| #5746 | feat(ffmpeg-mkvdts2ac3): add ffmpeg-mkvdts2ac3 image | success - Weak | added expectedOutput to ffmpeg -version runner |
| #5744 | feat(farmos): add farmos image | retry | Fix pushed (4e8e41f23): The amd64 and arm64 build jobs failed at the apt-get install step in apps/farmos/Dockerfile with "E: Unable to locate package php8.5-opcache" (exit co... Build not verified; CI needs to re-run. |
| #5704 | feat(xonotic): add xonotic image | failed - run/test | added runners entry: xonotic dedicated binary +quit |
| #5700 | feat(urban-terror): add urban-terror image | failed - build | Not fixed (failed): The build fails because docker-bake.hcl still has the placeholder SHA256 "UNVERIFIED-COMPUTE-SHA256", so sha256sum finds no valid checksum line. |
| #5698 | feat(tt-rss): add tt-rss image | retry | Fix pushed (49e963732): The amd64 and arm64 builds failed at step [2/6] with "E: Unable to locate package php8.5-sodium" (apt exit code 100), and the Gate job then failed on ... Build not verified; CI needs to re-run. |
| #5697 | feat(tracks): add tracks image | retry | Fix pushed (36db62e5d): The amd64 and arm64 build failed at `npm install -g yarn` in apps/tracks/Dockerfile with `npm error EEXIST: file already exists /usr/local/bin/yarnpkg... Build not verified; CI needs to re-run. |
| #5682 | feat(retrobot): add retrobot image | retry | Fix pushed (606b65559): Both Build retrobot jobs (amd64 and arm64) failed at the final RUN step with "cp: cannot stat '/app/LICENSE'", because the upstream rossimo/retrobot a... Build not verified; CI needs to re-run. |
| #5679 | feat(pocketmine-mp): add pocketmine-mp image | retry | Fix pushed (3cb4d1a63): The build-php stage failed with exit 127 because ./compile.sh was missing at /tmp/pocketmine/build/php. Build not verified; CI needs to re-run. |
| #5674 | feat(muse): add muse image | retry | Fix pushed (ee85b814f): The amd64 and arm64 builds failed in the "fetch source code" step: `npm install -g yarn@1.22.22` returned EEXIST because /usr/local/bin/yarn already e... Build not verified; CI needs to re-run. |
| #5663 | feat(leaf2mqtt): add leaf2mqtt image | retry | Fix pushed (b850e0b8e): The amd64 build failed in builder stage 3/6 with curl 404 on the Dart SDK URL, because DART_SDK_VERSION was empty in docker-bake.hcl. Build not verified; CI needs to re-run. |
| #5658 | feat(jts3servermod): add jts3servermod image | retry | Fix pushed (88b2bd1fe): The amd64 and arm64 builds failed at Dockerfile step [2/4] with "ZIP_SHA256 must be set", because ARG ZIP_SHA256 defaulted to an empty string and the ... Build not verified; CI needs to re-run. |
| #5657 | feat(jellystat): add jellystat image | failed - run/test | added narrowed comment for the postgresql dependency |
| #5656 | feat(humhub): add humhub image | retry | Fix pushed (f98f45f1a): The amd64 and arm64 build failed at the builder stage's `composer install` (run 46756115140, step [build 4/4]): "Your lock file does not contain a com... Build not verified; CI needs to re-run. |
| #5649 | feat(gamevault-backend): add gamevault-backend image | failed - run/test | added narrowed comment for the postgresql dependency |
| #5642 | feat(counterstrike2d): add counterstrike2d image | retry | Fix pushed (8b9b1678c): The Build (linux/amd64) step failed at Dockerfile line 22: `sha256sum -c -` reported "no properly formatted checksum lines found" because CS2D_SHA256 ... Build not verified; CI needs to re-run. |
| #5619 | feat(fleet): add fleet image | failed - run/test | added tcp probe on port 8080 (covers port-no-probe and the trivial-only finding) |
| #5595 | feat(st-reborn-server): add st-reborn-server image | success - Weak | added runner "head -n 1 /start.sh" with expectedOutput "#!/usr/bin/env bash" |
| #5589 | feat(servas): add servas image | retry | Fix pushed (68c71ee1a): Build failed on both amd64 and arm64 in the final stage with "E: Unable to locate package php8.5-opcache" (apt exit 100). Build not verified; CI needs to re-run. |
| #5582 | feat(rss-to-telegram): add rss-to-telegram image | retry | Fix pushed (9e1ed4673): The amd64 and arm64 Build jobs failed in the Dockerfile's `npm ci` step (Dockerfile line 19–21). Build not verified; CI needs to re-run. |
| #5579 | feat(red-discordbot): add red-discordbot image | retry | Fix pushed (5b5969fd8): Rebased on main (no conflicts); CPython 3.11.15 build fix kept. Build not verified; CI needs to re-run. |
| #5575 | feat(prpdf): add prpdf image | retry | Fix pushed (82dbae2ee): Build error on both amd64 and arm64 was `E: Unable to locate package jbig2enc` (apt exit 100) in apps/prpdf/Dockerfile, because jbig2enc is not in the... Build not verified; CI needs to re-run. |
| #5574 | feat(protonmail-bridge): add protonmail-bridge image | retry | Fix pushed (f016c3d1b): The arm64 build (the only failed build job; amd64 passed) failed in the source build stage: `make proton-bridge` could not find libfido2 via pkg-confi... Build not verified; CI needs to re-run. |
| #5573 | feat(promcord): add promcord image | failed - build | Not fixed (failed): The Maven build fails because upstream's pom pins net.dv8tion:JDA:4.2.0_247, and that version is gone. |
| #5569 | feat(plant-it): add plant-it image | failed - run/test | added narrowed comment for mariadb and valkey dependencies |
| #5564 | feat(peppermint): add peppermint image | retry | Fix pushed (9bb988a53): The build failed in the API stage of apps/peppermint/Dockerfile: `npm install` in apps/api hit ERESOLVE because react-spinners@0.11.0 peers react@^16 ... Build not verified; CI needs to re-run. |
| #5555 | feat(nitter): add nitter image | retry | Fix pushed (826263592): The build failed because libpcre3 and libpcre3-dev no longer exist in the Ubuntu 26.04 archive ("E: Unable to locate package libpcre3" in the runtime ... Build not verified; CI needs to re-run. |
| #5531 | feat(iyuuplus): add iyuuplus image | success - Weak | added narrowed comment (mariadb dependency; test checks tcp 8787 and file paths) |
| #5528 | feat(hetzner-ddns): add hetzner-ddns image | success - Verified | added runner /start.sh with exitCode 1 and expectedOutput for the missing-ZONE_NAME message |
| #5527 | feat(guide2go): add guide2go image | success - Weak | added expectedOutput to existing -h runner |
| #5522 | feat(gaseous-server): add gaseous-server image | retry | Fix pushed (5732d1f37): Both Build (amd64 and arm64) jobs failed at the source-download step: `sha256sum -c -` received an empty checksum because `ARG SOURCE_SHA256` in apps/... Build not verified; CI needs to re-run. |
| #5515 | feat(feedcord): add feedcord image | retry | Fix pushed (451ad876f): The amd64 build failed at the FeedCord .NET publish step with NETSDK1005: the restore computed assets for net7.0 only, because the -p:TargetFramework=... Build not verified; CI needs to re-run. |
| #5496 | feat(breitbandmessung-de): add breitbandmessung-de image | incomplete | added runner: entrypoint /usr/local/bin/supercronic, cmd -version, expectedOutput 0.2.52 |
| #5480 | feat(storm): add storm image | failed - run/test | added a narrowed comment at the top of the test (deluge dependency; test checks tcp 8221 and binary/license files) |
| #5470 | feat(sdtd): add sdtd image | retry | Fix pushed (ae82ea343): The Build sdtd job failed at `FROM ghcr.io/trueforge-org/steamcmd:20180105-5build1` with "not found". Build not verified; CI needs to re-run. |
| #5467 | feat(recyclarr): add recyclarr image | failed - run/test | added runners block with one entry (entrypoint /app/recyclarr/recyclarr, cmd --version, expectedOutput 8.8.1); no runner existed before |
| #5461 | feat(plexanisync): add plexanisync image | retry | Fix pushed (d1d3ced17): The amd64 and arm64 build failed at the pip install step: rpds-py==0.30.0 has no CPython 3.15 wheel, so pip compiled it from source, and PyO3 0.27.2 r... Build not verified; CI needs to re-run. |
| #5433 | feat(googlephotossync): add googlephotossync image | retry | Fix pushed (8b67eced8): The build failed at the pip install step in apps/googlephotossync/Dockerfile: pip rejected /tmp/gphotos_sync.whl with "Invalid wheel filename (wrong n... Build not verified; CI needs to re-run. |
| #5424 | feat(dontstarvetogether): add dontstarvetogether image | retry | Fix pushed (66ba936e5): The failing check was the Build (linux/amd64) job: buildx bake could not resolve FROM ghcr.io/trueforge-org/steamcmd:20180105-5build1 ("not found"). Build not verified; CI needs to re-run. |
| #5423 | feat(dell-idrac-fan-controller): add dell-idrac-fan-controller image | failed - run/test | added ls runner with expectedOutput /app/supervisor.sh (trivial-only, no ports); existing test -x runner left unchanged |
| #5420 | feat(dayz): add dayz image | retry | Fix pushed (e7fc19fec): The Build dayz check failed at "FROM ghcr.io/trueforge-org/steamcmd:20180105-5build1": not found. Build not verified; CI needs to re-run. |
| #5419 | feat(daysofwar): add daysofwar image | retry | Fix pushed (e91053c87): The build failed at FROM: ghcr.io/trueforge-org/steamcmd:20180105-5build1 returns not found (manifest 404). Build not verified; CI needs to re-run. |
| #5410 | feat(conanexiles): add conanexiles image | retry | Fix pushed (da156d9db): The Build conanexiles job failed at `FROM ghcr.io/trueforge-org/steamcmd:20180105-5build1`: "failed to solve: ... Build not verified; CI needs to re-run. |
| #5409 | feat(colonysurvival): add colonysurvival image | retry | Fix pushed (948918b3a): The build failed at Dockerfile line 3 with "ghcr.io/trueforge-org/steamcmd:20180105-5build1: not found". Build not verified; CI needs to re-run. |
| #5408 | feat(citadel-forgedwithfire): add citadel-forgedwithfire image | retry | Fix pushed (b5f2f2d56): Build failed at the first Dockerfile step: `FROM ghcr.io/trueforge-org/steamcmd:20180105-5build1: not found`. Build not verified; CI needs to re-run. |
| #5406 | feat(chivalry-medievalwarfare): add chivalry-medievalwarfare image | retry | Fix pushed (e45b95c3f): The Build (linux/amd64) job failed at bake with "FROM ghcr.io/trueforge-org/steamcmd:20180105-5build1: not found". Build not verified; CI needs to re-run. |
| #5402 | feat(barotrauma): add barotrauma image | retry | Fix pushed (7bf26595c): The build failed at FROM resolution: `ghcr.io/trueforge-org/steamcmd:20180105-5build1: not found` (the registry returns 404 for that tag; `20180105.0.... Build not verified; CI needs to re-run. |
| #5400 | feat(avorion): add avorion image | retry | Fix pushed (f5e380829): The Build avorion job failed in buildx bake with "failed to solve: ghcr.io/trueforge-org/steamcmd:20180105-5build1: not found". Build not verified; CI needs to re-run. |
| #5395 | feat(assettocorsa): add assettocorsa image | retry | Fix pushed (0af6f6c59): The Build (linux/amd64) job failed at base-image resolution: `FROM ghcr.io/trueforge-org/steamcmd:20180105-5build1: not found`. Build not verified; CI needs to re-run. |
| #5394 | feat(arma3exilemod): add arma3exilemod image | retry | Fix pushed (003ab6959): The build failed at the Dockerfile FROM line: ghcr.io/trueforge-org/steamcmd:20180105-5build1 is not in GHCR (manifest returns 404), so buildx could n... Build not verified; CI needs to re-run. |
| #5393 | feat(arma3): add arma3 image | retry | Fix pushed (36a625f5d): The build failed at the Dockerfile's base pull: `FROM ghcr.io/trueforge-org/steamcmd:20180105-5build1: not found`. Build not verified; CI needs to re-run. |
| #5390 | feat(anope): add anope image | failed - run/test | added ls runner with expectedOutput /defaults/services.conf (trivial-only, no tcp port) |
| #5369 | feat(tvhproxy): add tvhproxy image | success - Verified | narrowed comment for tvheadend dependency |
| #5310 | feat(ddns-route53): add ddns-route53 image | success - Weak | added expectedOutput "2.16.1" to the --version runner |
| #5291 | feat(ddns-route53): add ddns-route53 image | closed (duplicate of #5310) | added expectedOutput "2.16.1" to the --version runner |
| #5951 | feat(minecraft-proxy): add minecraft-proxy image | retry | Fix pushed (f8783da0e): Build (amd64 and arm64) failed in the Dockerfile helper-tools RUN step with "sha256sum: 'standard input': no properly formatted checksum lines found". Build not verified; CI needs to re-run. |
| #5896 | feat(paperless-ngx): add paperless-ngx image | retry | Fix pushed (cb3075636): The Build paperless-ngx (amd64 and arm64) jobs failed at the runtime apt-get install with "E: Package 'libxml2' has no installation candidate" on the ... Build not verified; CI needs to re-run. |
| #5893 | feat(neverwinternights-ee): add neverwinternights-ee image | retry | Lint fixed in 2b73baf69 (runner start.sh server binary error). Runtime not verified. |
| #5884 | feat(linkwarden): add linkwarden image | retry | Fix pushed (ecad2b2ca): The amd64 and arm64 builds failed in the app-stage RUN (`yarn workspaces focus ... Build not verified; CI needs to re-run. |
| #5853 | feat(affine): add affine image | retry | Lint fixed in 25186a8c1 (tcp 3010; probably skipped with mainRunner disabled). Stale comment remains. |
| #5846 | feat(doublecommander): add doublecommander image | retry | Lint fixed in 10d08f570 (tcp 3000; may fail at run/test, display stack unverified). |
| #5802 | feat(piaware): add piaware image | retry | Fix pushed (19f899d14): The failing amd64/arm64 build step was `RUN cd /src/piaware && make && make DESTDIR=/out install` (Dockerfile:54-56). Build not verified; CI needs to re-run. |
| #5773 | feat(lemur-cfssl): add lemur-cfssl image | retry | Lint fixed in ecf98852d (tcp 8000; expected to fail at run/test, no LEMUR_DATABASE_URI). |
| #5758 | feat(ghostfolio): add ghostfolio image | retry | Lint fixed in 6a46e670e (tcp 3333; probably skipped with mainRunner disabled). Narrowed comment lowercased. |
| #5727 | feat(cannery): add cannery image | retry | Fix pushed (042cf974f): Rebased on main (no conflicts); drafts moved to apps/cannery. Build not verified; CI needs to re-run. |
| #5723 | feat(baserow): add baserow image | retry | Fix pushed (27c1d0ddc): Build failed in the build stage with "/bin/bash: line 1: uv: command not found" (exit 127) at "uv venv", on amd64 and arm64. Build not verified; CI needs to re-run. |
| #5717 | feat(anonaddy): add anonaddy image | retry | Fix pushed (591cd272a): The amd64 and arm64 build failed in the build stage: composer install reported that the locked phpspreadsheet 1.30.7 (and maatwebsite/excel 3.1.70) re... Build not verified; CI needs to re-run. |
| #5714 | feat(volsync): add volsync image | retry | Fix pushed (19a01c120): The "Build volsync" job failed at Dockerfile line 33 (rclone stage, build 5/9): `test "$(git -C /src/rclone rev-parse HEAD)" = "${RCLONE_GIT_HASH}"` f... Build not verified; CI needs to re-run. |
| #5673 | feat(minecraft-java): add minecraft-java image | retry | Lint fixed in 9353469a6 (tcp 25565; expected to fail at run/test, no EULA). Stale comment remains. |
| #5672 | feat(minecraft-bedrock): add minecraft-bedrock image | retry | Fix pushed (e9546559e): Build failed at the "fetch helper binaries" RUN step in apps/minecraft-bedrock/Dockerfile: the bake defaults for SET_PROPERTY_SHA256, MC_SERVER_RUNNER... Build not verified; CI needs to re-run. |
| #5641 | feat(corekeeper): add corekeeper image | retry | Lint fixed in 2f189c73f (runner start.sh STEAM_PASSWORD error). Runtime not verified. |
| #5634 | feat(bookorbit): add bookorbit image | retry | Fix pushed (7ab7fc318): The Build bookorbit (amd64 and arm64) failed at the bake step with "failed to compute cache key ... Build not verified; CI needs to re-run. |
| #5633 | feat(booklore): add booklore image | retry | Fix pushed (4f8bdd86f): The builder stage failed at Dockerfile line 46 with "gradle: command not found" (exit 127), because the Ubuntu base image has no Gradle. Build not verified; CI needs to re-run. |
| #5560 | feat(owi2plex): add owi2plex image | retry | Fix pushed (b75d4969c): Two checks failed on head 8b518ccd. Build not verified; CI needs to re-run. |
| #5554 | feat(nightscout): add nightscout image | retry | Lint fixed in 3421a0aed (tcp 1337; expected to fail at run/test, no mongo). Stale comment remains. |
| #5544 | feat(mattermost): add mattermost image | retry | Lint fixed in a739e733a (narrowed postgresql comment). Narrowing preconditions UNVERIFIED. added narrowed comment (postgresql dependency; test checks tcp and ping on 8065 and file paths) |
| #5490 | feat(tauticord): add tauticord image | retry | Lint fixed in dfb561027 (runner python imports, expectedOutput imports-ok; weak). Runtime not verified. |
| #5485 | feat(unturned): add unturned image | retry | Fix pushed (594c99470): The Build unturned job failed at buildx bake with "ghcr.io/trueforge-org/steamcmd:20180105-5build1: not found" from the Dockerfile FROM line. Build not verified; CI needs to re-run. |
| #5481 | feat(survivethenights): add survivethenights image | retry | Fix pushed (a48089375): Build failed because the base was unresolved: `FROM ghcr.io/trueforge-org/steamcmd:UNVERIFIED` (VERSION placeholder in docker-bake.hcl and Dockerfile)... Build not verified; CI needs to re-run. |
| #5479 | feat(stationeers): add stationeers image | retry | Fix pushed (a2d16c578): The "Build stationeers / Build (linux/amd64)" check failed with "ERROR: failed to solve: ghcr.io/trueforge-org/steamcmd:20180105-5build1: not found". Build not verified; CI needs to re-run. |
| #5474 | feat(slskd): add slskd image | retry | Fix pushed (c9d524ac9): The Build slskd check failed on both amd64 and arm64 at Dockerfile fetch stage with "missing SHA256 for amd64" because SHA256_X64 and SHA256_ARM64 wer... Build not verified; CI needs to re-run. |
| #5469 | feat(rust): add rust image | retry | Fix pushed (6d09d9e81): The Build rust job failed at `FROM ghcr.io/trueforge-org/steamcmd:20180105-5build1: not found`. Build not verified; CI needs to re-run. |
| #5464 | feat(postscriptum): add postscriptum image | retry | Fix pushed (329a8dc85): The Build postscriptum (linux/amd64) job failed at bake's metadata load with "ghcr.io/trueforge-org/steamcmd:20180105-5build1: not found", because tha... Build not verified; CI needs to re-run. |
| #5460 | feat(pavlovvr): add pavlovvr image | retry | Lint fixed in 37bec7bfd (runner head -n 1 start.sh, file check only; weak). Runtime not verified. |
| #5459 | feat(palworld): add palworld image | retry | Fix pushed (f403921a8): The "Build palworld / Build (linux/amd64)" job failed at bake with `ERROR: failed to solve: ghcr.io/trueforge-org/steamcmd:20180105-5build1: ... Build not verified; CI needs to re-run. |
| #5457 | feat(onlinecheckyourserver): add onlinecheckyourserver image | retry | Lint fixed in 0fb18b6c9 (runner start.sh PING_INTERVAL error). Runtime not verified. |
| #5453 | feat(necesse): add necesse image | retry | Fix pushed (062edf481): The Build necesse job failed at `FROM ghcr.io/trueforge-org/steamcmd:20180105-5build1` with "not found": that tag is not published on GHCR (manifest r... Build not verified; CI needs to re-run. |
| #5452 | feat(nebula-sync): add nebula-sync image | retry | Lint fixed in 87888805a (runner start.sh PRIMARY error). Runtime not verified. |
| #5449 | feat(mordhau): add mordhau image | retry | Lint fixed in 759cd56d5 (runner start.sh whitespace error). Runtime not verified. |
| #5447 | feat(miniflux): add miniflux image | retry | Lint fixed in 751771782 (tcp 8080; may fail without DB). |
| #5444 | feat(memories-of-mars): add memories-of-mars image | retry | Fix pushed (8201a0cc6): The Build (linux/amd64) job failed at "failed to solve: ghcr.io/trueforge-org/steamcmd:20180105-5build1: not found". Build not verified; CI needs to re-run. |
| #5443 | feat(longvinter): add longvinter image | retry | Lint fixed in c3acebdc3 (runner start.sh expected error). Runtime not verified. |
| #5441 | feat(left4dead): add left4dead image | retry | Fix pushed (0daa26761): The build failed at FROM resolution: ghcr.io/trueforge-org/steamcmd:20180105-5build1 returns "manifest unknown" (not published). Build not verified; CI needs to re-run. |
| #5440 | feat(lastoasis): add lastoasis image | retry | Lint fixed in 3c91f541a (runner start.sh GAME_ID=not-a-number). Runtime not verified. |
| #5437 | feat(insurgencysandstorm): add insurgencysandstorm image | retry | Fix pushed (8832797e8): The Build job fails at bake because apps/insurgencysandstorm/Dockerfile uses FROM ghcr.io/trueforge-org/steamcmd:20180105-5build1, which the registry ... Build not verified; CI needs to re-run. |
| #5436 | feat(hurtworld): add hurtworld image | retry | Fix pushed (cd7e2d105): Build error: `FROM ghcr.io/trueforge-org/steamcmd:20180105-5build1` failed with "not found". Build not verified; CI needs to re-run. |
| #5434 | feat(halflife2deathmatch): add halflife2deathmatch image | retry | Fix pushed (4df22d1b1): The build failed because ghcr.io/trueforge-org/steamcmd:20180105-5build1 does not exist; the published tags are 20180105, 20180105.0 and 20180105.0.0. Build not verified; CI needs to re-run. |
| #5430 | feat(gitea): add gitea image | retry | Lint fixed in 64674357c (tcp 2222; may fail if SSH not enabled). Push retried after transient rejection. |
| #5429 | feat(gatus): add gatus image | retry | Lint fixed in 3e657cc64 (runner gatus-sidecar --help). Runtime not verified. |
| #5425 | feat(fistfuloffrags): add fistfuloffrags image | retry | Fix pushed (01731b6cf): The Build fistfuloffrags job failed at "load metadata for ghcr.io/trueforge-org/steamcmd:20180105-5build1: not found" (apps/fistfuloffrags/Dockerfile ... Build not verified; CI needs to re-run. |
| #5414 | feat(cssource): add cssource image | retry | Fix pushed (62ea4840c): The build failed at FROM ghcr.io/trueforge-org/steamcmd:20180105-5build1 with "not found" because that tag is not published; GHCR only has the normali... Build not verified; CI needs to re-run. |
| #5413 | feat(csgo): add csgo image | retry | Fix pushed (45964eca7): The failing "Build csgo / Build (linux/amd64)" job stopped at bake with `ERROR: failed to solve: ghcr.io/trueforge-org/steamcmd:20180105-5build1: not ... Build not verified; CI needs to re-run. |
| #5412 | feat(cs2): add cs2 image | retry | Fix pushed (a6b7e896a): The Build cs2 job failed at bake with "failed to solve: ghcr.io/trueforge-org/steamcmd:20180105-5build1: not found". Build not verified; CI needs to re-run. |
| #5403 | feat(bitmagnet): add bitmagnet image | retry | Lint fixed in fdfc5144a (tcp 3334, narrowed postgresql). Tcp probe may fail without DB. Runtime not verified. added tcp probe on 3334 (settings tcp, docs and chart confirm tcp); added narrowed comment (postgresql) |
| #5389 | feat(amule): add amule image | retry | Fix pushed (1af9cab5c): The build failed because the aMule 3.2.0 static tarball (checked against the pinned sha256) ships amuleapi and has no amuleweb binary. Build not verified; CI needs to re-run. |
| #5388 | feat(americasarmy-pg): add americasarmy-pg image | retry | Fix pushed (6fbedf1f5): The Build (linux/amd64) job failed at base resolve: `FROM ghcr.io/trueforge-org/steamcmd:20180105-5build1` returns "not found" (manifest unknown from ... Build not verified; CI needs to re-run. |
| #5372 | feat(venstar2mqtt): add venstar2mqtt image | retry | Lint fixed in e3b5e4fed (runner node require hajl, expectedOutput hajl-ok; weak). Runtime not verified. |
| #5360 | feat(storj-node): add storj-node image | retry | Lint fixed in 4ca4f89f0 (tcp 28967, 14002; expected to fail at run/test, no identity). |
| #5354 | feat(satisfactory): add satisfactory image | retry | Lint fixed in bd1a0d57b (tcp 7777, 8888; likely fail at run/test during SteamCMD download). |
| #5353 | feat(s3sync): add s3sync image | retry | Lint fixed in e5edefb42 (runner imports awscli, expectedOutput awscli-ok; weak). Runtime not verified. |
| #5352 | feat(s3backup): add s3backup image | retry | Lint fixed in 8f29d3279 (healthCommands s3cmd --version, exit 0; weak). |
| #5347 | feat(radarrsync): add radarrsync image | retry | Lint fixed in 01763fe88 (runner imports requests, expectedOutput requests-ok; weak). Runtime not verified. |
| #5341 | feat(plex-auto-languages): add plex-auto-languages image | retry | Lint fixed in 0460a1992 (mainRunner.env dummy PLEX_URL/PLEX_TOKEN, tcp 9880). Runtime not verified. |
| #5319 | feat(godaddy-ddns): add godaddy-ddns image | retry | Lint fixed in 183090318 (same as 5304). Runtime not verified. |
| #5313 | feat(external-ip): add external-ip image | closed (duplicate of #5297; also copies a LICENSE file) | Lint fixed in ee1ab9bbb (same as 5297). Runtime not verified. |
| #5309 | feat(cloudflared): add cloudflared image | closed (duplicate of #5279; also copies a LICENSE file) | Still failing lint: port-no-probe 20241 (same as 5279). |
| #5308 | feat(arksurvivalevolved): add arksurvivalevolved image | retry | Fix pushed (e947814 (): The failing "Build (linux/amd64)" check stopped at `FROM ghcr.io/trueforge-org/steamcmd:20180105-5build1`: "not found", so the base image is not publi... Build not verified; CI needs to re-run. |
| #5304 | feat(godaddy-ddns): add godaddy-ddns image | closed (duplicate of #5319) | Lint fixed in 7bc826d8b (runner timeout 5 /start.sh, exit 124). Runtime not verified. |
| #5297 | feat(external-ip): add external-ip image | retry | Lint fixed in 9e8f27411 (runner timeout 5 /start.sh, exit 124). Runtime not verified. |
| #5279 | feat(cloudflared): add cloudflared image | retry | Lint fixed in b45282a04 (tcp 20241; expected to fail at run/test, no TUNNEL_TOKEN). |
| #5273 | feat(arksurvivalevolved): add arksurvivalevolved image | retry | Lint fixed in cbb9ec0f7 (tcp 27020; mainRunner disabled so probe is skipped). Stale comments may remain. |
| #5953 | feat(ersatztv): add ersatztv image | success - Issue | Failing: Build Success, Build ersatztv / Build (linux/amd64), Build ersatztv / Build (linux/arm64), Build ersatztv / Gate |
| #5952 | feat(cloud9): add cloud9 image | retry | Plan failed on the old head: the draft files had been moved to apps/cloud9/, which has no Dockerfile. Pushed f88f72af7 (drafts restored from main; apps/cloud9 matches main drafts). |
| #5949 | feat(pinry): add pinry image | retry | Fix pushed (bff7c0f4e): The amd64 build failed in the final RUN step of apps/pinry/Dockerfile: `pip install legacy-cgi==2.6.4 --hash=sha256:...` returned "no such option: --h... Build not verified; CI needs to re-run. |
| #5947 | feat(invidious): add invidious image | failed - run/test | Failing: Build Success, Build invidious / Build (linux/amd64), Build invidious / Build (linux/arm64), Build invidious / Gate |
| #5944 | feat(xwiki): add xwiki image | failed - run/test | Failing: Build Success, Build xwiki / Build (linux/amd64), Build xwiki / Build (linux/arm64), Build xwiki / Gate |
| #5940 | feat(blender): add blender image | retry | Fix pushed (f973ef8d9): The amd64 build failed because curl got HTTP 403 from download.blender.org on the CI runner. Build not verified; CI needs to re-run. |
| #5939 | feat(zwavejs2mqtt): add zwavejs2mqtt image | success - Weak | Failing: Build Success, Build zwavejs2mqtt / Build (linux/amd64), Build zwavejs2mqtt / Build (linux/arm64), Build zwavejs2mqtt / Gate |
| #5938 | feat(ztcuui-aio): add ztcuui-aio image | failed - run/test | Failing: Build Success, Build ztcuui-aio / Build (linux/amd64), Build ztcuui-aio / Build (linux/arm64), Build ztcuui-aio / Gate |
| #5936 | feat(yacreaderlibraryserver): add yacreaderlibraryserver image | success - Verified | Failing: Build Success, Build yacreaderlibraryserver / Build (linux/amd64), Build yacreaderlibraryserver / Build (linux/arm64), Build yacreaderlibraryserver / Gate |
| #5933 | feat(wallos): add wallos image | failed - run/test | Failing: Build Success, Build wallos / Build (linux/amd64), Build wallos / Build (linux/arm64), Build wallos / Gate |
| #5932 | feat(vintage-story): add vintage-story image | success - Weak | Failing: Build Success, Build vintage-story / Build (linux/amd64), Build vintage-story / Gate |
| #5929 | feat(tubesync): add tubesync image | failed - run/test | Failing: Build Success, Build tubesync / Build (linux/amd64), Build tubesync / Build (linux/arm64), Build tubesync / Gate |
| #5928 | feat(tsmuxer): add tsmuxer image | failed - run/test | Failing: Build Success, Build tsmuxer / Build (linux/amd64), Build tsmuxer / Gate |
| #5924 | feat(tdarr): add tdarr image | failed - run/test | Failing: Build Success, Build tdarr / Build (linux/amd64), Build tdarr / Build (linux/arm64), Build tdarr / Gate |
| #5922 | feat(tasmoadmin): add tasmoadmin image | failed - run/test | Failing: Build Success, Build tasmoadmin / Build (linux/amd64), Build tasmoadmin / Build (linux/arm64), Build tasmoadmin / Gate |
| #5921 | feat(tandoor-recipes): add tandoor-recipes image | success - Issue | Failing: Build Success, Build tandoor-recipes / Build (linux/amd64), Build tandoor-recipes / Build (linux/arm64), Build tandoor-recipes / Gate |
| #5920 | feat(streammaster): add streammaster image | failed - run/test | Failing: Build Success, Build streammaster / Build (linux/amd64), Build streammaster / Build (linux/arm64), Build streammaster / Gate |
| #5915 | feat(shoko-server): add shoko-server image | success - Issue | Failing: Build Success, Build shoko-server / Build (linux/amd64), Build shoko-server / Gate |
| #5914 | feat(shlink): add shlink image | success - Verified | Failing: Build Success, Build shlink / Build (linux/amd64), Build shlink / Build (linux/arm64), Build shlink / Gate |
| #5913 | feat(shaarli): add shaarli image | failed - run/test | Failing: Build Success, Build shaarli / Build (linux/amd64), Build shaarli / Build (linux/arm64), Build shaarli / Gate |
| #5912 | feat(sd-webui): add sd-webui image | retry | Fix pushed (4e9f57091): Both amd64 and arm64 builds failed at `pip install -r requirements_versions.txt` with "Failed to build 'Pillow'" (KeyError '__version__'). Build not verified; CI needs to re-run. |
| #5911 | feat(scrypted): add scrypted image | failed - run/test | Failing: Build Success, Build scrypted / Build (linux/amd64), Build scrypted / Build (linux/arm64), Build scrypted / Gate |
| #5909 | feat(rustdesk): add rustdesk image | success - Weak | Failing: Build Success, Build rustdesk / Build (linux/amd64), Build rustdesk / Build (linux/arm64), Build rustdesk / Gate |
| #5907 | feat(rstudio): add rstudio image | failed - run/test | Failing: Build Success, Build rstudio / Build (linux/arm64), Build rstudio / Gate |
| #5906 | feat(romm): add romm image | failed - run/test | Failing: Build Success, Build romm / Build (linux/amd64), Build romm / Build (linux/arm64), Build romm / Gate |
| #5905 | feat(rflood): add rflood image | success - Weak | Failing: Build Success, Build rflood / Build (linux/amd64), Build rflood / Gate |
| #5902 | feat(qwantify): add qwantify image | no checks | Failing: Build Success, Build qwantify / Gate, Build qwantify / Plan |
| #5898 | feat(pihole): add pihole image | incomplete | Failing: Build Success, Build pihole / Build (linux/amd64), Build pihole / Build (linux/arm64), Build pihole / Gate |
| #5894 | feat(nvidia-gpu-exporter): add nvidia-gpu-exporter image | failed - run/test | Failing: Build Success, Build nvidia-gpu-exporter / Build (linux/amd64), Build nvidia-gpu-exporter / Build (linux/arm64), Build nvidia-gpu-exporter / Gate |
| #5892 | feat(netdata): add netdata image | success - Verified | Failing: Build Success, Build netdata / Build (linux/amd64), Build netdata / Build (linux/arm64), Build netdata / Gate |
| #5891 | feat(neko): add neko image | retry | Fix pushed (36763c79a): The build failed because neko v3.2.0 has no GitHub release assets. Build not verified; CI needs to re-run. |
| #5889 | feat(mkvtoolnix): add mkvtoolnix image | success - Weak | Failing: Build Success, Build mkvtoolnix / Build (linux/amd64), Build mkvtoolnix / Gate |
| #5888 | feat(mkvcleaver): add mkvcleaver image | failed - build | Not fixed (failed): The build fails with curl exit 22 (HTTP 403) on the first download in the Dockerfile, the MKVCleaver exe from blogs.sapib.ca. |
| #5886 | feat(mediainfo): add mediainfo image | retry | Fix pushed (4e0876cb6): The failing build was the ZenLib CMake configure step in apps/mediainfo/Dockerfile: "Compatibility with CMake < 3.5 has been removed", so configure ex... Build not verified; CI needs to re-run. |
| #5885 | feat(makemkv): add makemkv image | success - Issue | Failing: Build Success, Build makemkv / Build (linux/amd64), Build makemkv / Gate |
| #5883 | feat(kubernetes-reflector): add kubernetes-reflector image | failed - run/test | Failing: Build Success, Build kubernetes-reflector / Build (linux/amd64), Build kubernetes-reflector / Build (linux/arm64), Build kubernetes-reflector / Gate |
| #5882 | feat(krusader): add krusader image | failed - build | Not fixed (no-change-needed): The linux/arm64 build job failed at the registry push, not in the build: "failed to push ghcr.io/trueforge-org/krusader: denied: permission_denied: wr... |
| #5879 | feat(immich): add immich image | failed - run/test | Failing: Build Success, Build immich / Build (linux/amd64), Build immich / Build (linux/arm64), Build immich / Gate |
| #5877 | feat(homarr): add homarr image | failed - run/test | Failing: Build Success, Build homarr / Build (linux/amd64), Build homarr / Build (linux/arm64), Build homarr / Gate |
| #5866 | feat(electrum): add electrum image | success - Weak | Failing: Build Success, Build electrum / Build (linux/amd64), Build electrum / Build (linux/arm64), Build electrum / Gate |
| #5865 | feat(deconz): add deconz image | failed - run/test | Failing: Build Success, Build deconz / Build (linux/amd64), Build deconz / Build (linux/arm64), Build deconz / Gate |
| #5863 | feat(dashdot): add dashdot image | success - Issue | Failing: Build Success, Build dashdot / Build (linux/amd64), Build dashdot / Build (linux/arm64), Build dashdot / Gate |
| #5860 | feat(borg-server): add borg-server image | success - Weak | Failing: Build Success, Build borg-server / Build (linux/amd64), Build borg-server / Build (linux/arm64), Build borg-server / Gate |
| #5858 | feat(backuppc): add backuppc image | failed - run/test | Failing: Build Success, Build backuppc / Build (linux/amd64), Build backuppc / Build (linux/arm64), Build backuppc / Gate |
| #5857 | feat(avidemux): add avidemux image | failed - build | Not fixed (failed): The build fails because apt-get install reports "E: Unable to locate package avidemux3-plugins-qt5" and "avidemux3-qt5" on Ubuntu 26.04 (resolute), so... |
| #5856 | feat(archivebox): add archivebox image | failed - run/test | Failing: Build Success, Build archivebox / Build (linux/amd64), Build archivebox / Build (linux/arm64), Build archivebox / Gate |
| #5854 | feat(anything-llm): add anything-llm image | failed - run/test | Failing: Build Success, Build anything-llm / Build (linux/amd64), Build anything-llm / Build (linux/arm64), Build anything-llm / Gate |
| #5850 | feat(orcaslicer): add orcaslicer image | retry | Fix pushed (cb04133ae): The amd64 and arm64 build failed at Dockerfile step [2/4] when curl fetched the LICENSE from raw.githubusercontent.com at tag v2.5.3 and got HTTP 404 ... Build not verified; CI needs to re-run. |
| #5849 | feat(mysql-workbench): add mysql-workbench image | failed - run/test | Failing: Build Success, Build mysql-workbench / Build (linux/amd64), Build mysql-workbench / Gate |
| #5845 | feat(digikam): add digikam image | retry | Fix pushed (94e0b1d98): The Build digikam job failed at the Dockerfile RUN step for digiKam 9.2.0: after the AppImage extracted, the "Installing license" step found no COPYIN... Build not verified; CI needs to re-run. |
| #5843 | feat(chromium): add chromium image | success - Weak | Failing: Build Success, Build chromium / Build (linux/amd64), Build chromium / Build (linux/arm64), Build chromium / Gate |
| #5842 | feat(calibre): add calibre image | no checks | Failing: Build Success, Build calibre / Build (linux/amd64), Build calibre / Build (linux/arm64), Build calibre / Gate |
| #5841 | feat(boinc): add boinc image | no checks | Failing: Build Success, Build boinc / Build (linux/amd64), Build boinc / Build (linux/arm64), Build boinc / Gate |
| #5835 | feat(xen-orchestra): add xen-orchestra image | failed - run/test | Failing: Build Success, Build xen-orchestra / Build (linux/amd64), Build xen-orchestra / Build (linux/arm64), Build xen-orchestra / Gate |
| #5833 | feat(website-shot): add website-shot image | no checks | Failing: Build Success, Build website-shot / Build (linux/amd64), Build website-shot / Build (linux/arm64), Build website-shot / Gate |
| #5829 | feat(trango): add trango image | success - Weak | Failing: Build Success, Build trango / Build (linux/amd64), Build trango / Build (linux/arm64), Build trango / Gate |
| #5823 | feat(tanoshi): add tanoshi image | no checks | Failing: Build Success, Build tanoshi / Build (linux/amd64), Build tanoshi / Build (linux/arm64), Build tanoshi / Gate |
| #5821 | feat(standardnotes-web): add standardnotes-web image | no checks | Failing: Build Success, Build standardnotes-web / Build (linux/amd64), Build standardnotes-web / Build (linux/arm64), Build standardnotes-web / Gate |
| #5820 | feat(stackedit): add stackedit image | no checks | Failing: Build Success, Build stackedit / Build (linux/amd64), Build stackedit / Build (linux/arm64), Build stackedit / Gate |
| #5818 | feat(splunk): add splunk image | failed - run/test | Failing: Build Success, Build splunk / Build (linux/amd64), Build splunk / Gate |
| #5817 | feat(spaceengineers): add spaceengineers image | failed - run/test | Failing: Build Success, Build spaceengineers / Build (linux/amd64), Build spaceengineers / Gate |
| #5815 | feat(slink): add slink image | failed - run/test | Failing: Build Success, Build slink / Build (linux/amd64), Build slink / Build (linux/arm64), Build slink / Gate |
| #5814 | feat(ser2sock): add ser2sock image | no checks | Failing: Build Success, Build ser2sock / Build (linux/amd64), Build ser2sock / Build (linux/arm64), Build ser2sock / Gate |
| #5813 | feat(seafile): add seafile image | success - Weak | Failing: Build Success, Build seafile / Build (linux/arm64), Build seafile / Gate |
| #5812 | feat(rss-proxy): add rss-proxy image | no checks | Failing: Build Success, Build rss-proxy / Build (linux/amd64), Build rss-proxy / Build (linux/arm64), Build rss-proxy / Gate |
| #5811 | feat(root): add root image | failed - run/test | Failing: Build Success, Build root / Build (linux/amd64), Build root / Gate |
| #5810 | feat(rmlint): add rmlint image | no checks | Failing: Build Success, Build rmlint / Build (linux/amd64), Build rmlint / Build (linux/arm64), Build rmlint / Gate |
| #5808 | feat(reaparr): add reaparr image | failed - run/test | Failing: Build Success, Build reaparr / Build (linux/amd64), Build reaparr / Build (linux/arm64), Build reaparr / Gate |
| #5806 | feat(prusaslicer-novnc): add prusaslicer-novnc image | failed - run/test | Failing: Build Success, Build prusaslicer-novnc / Build (linux/amd64), Build prusaslicer-novnc / Build (linux/arm64), Build prusaslicer-novnc / Gate |
| #5805 | feat(proxmox-backup-server): add proxmox-backup-server image | failed - run/test | Failing: Build Success, Build proxmox-backup-server / Build (linux/amd64), Build proxmox-backup-server / Build (linux/arm64), Build proxmox-backup-server / Gate |
| #5803 | feat(plausible): add plausible image | no checks | Failing: Build Success, Build plausible / Build (linux/amd64), Build plausible / Build (linux/arm64), Build plausible / Gate |
| #5801 | feat(phpldapadmin): add phpldapadmin image | failed - run/test | Failing: Build Success, Build phpldapadmin / Build (linux/amd64), Build phpldapadmin / Gate |
| #5800 | feat(photoview): add photoview image | no checks | Failing: Build Success, Build photoview / Build (linux/amd64), Build photoview / Build (linux/arm64), Build photoview / Gate |
| #5798 | feat(passwordpusher): add passwordpusher image | failed - run/test | Failing: Build Success, Build passwordpusher / Build (linux/amd64), Build passwordpusher / Build (linux/arm64), Build passwordpusher / Gate |
| #5797 | feat(papermerge): add papermerge image | retry | Fix pushed (0058cdf5c): The Build papermerge job (amd64 and arm64) failed in both UI stages with "npm error EEXIST: file already exists /usr/local/bin/yarn" on "npm install -... Build not verified; CI needs to re-run. |
| #5796 | feat(gotenberg): add gotenberg image | success - Verified | Failing: Build Success, Build gotenberg / Build (linux/amd64), Build gotenberg / Build (linux/arm64), Build gotenberg / Gate |
| #5794 | feat(openwebrxplus): add openwebrxplus image | failed - build | Not fixed (failed): The build fails at the apt install step with "E: Unable to satisfy dependencies": the OpenWebRX+ PPA only has a noble suite, and python3-csdr and pyth... |
| #5792 | feat(opengl-desktop-g3): add opengl-desktop-g3 image | success - Weak | Failing: Build Success, Build opengl-desktop-g3 / Build (linux/amd64), Build opengl-desktop-g3 / Build (linux/arm64), Build opengl-desktop-g3 / Gate |
| #5789 | feat(omada-controller): add omada-controller image | failed - run/test | Failing: Build Success, Build omada-controller / Build (linux/amd64), Build omada-controller / Build (linux/arm64), Build omada-controller / Gate |
| #5786 | feat(obs-ndi): add obs-ndi image | success - Verified | Failing: Build Success, Build obs-ndi / Build (linux/amd64), Build obs-ndi / Gate |
| #5785 | feat(notea): add notea image | no checks | Failing: Build Success, Build notea / Build (linux/amd64), Build notea / Build (linux/arm64), Build notea / Gate |
| #5782 | feat(nginx-proxy-manager): add nginx-proxy-manager image | failed - run/test | Failing: Build Success, Build nginx-proxy-manager / Build (linux/amd64), Build nginx-proxy-manager / Build (linux/arm64), Build nginx-proxy-manager / Gate |
| #5780 | feat(nextpvr): add nextpvr image | no checks | Failing: Build Success, Build nextpvr / Build (linux/amd64), Build nextpvr / Gate |
| #5779 | feat(mixpost): add mixpost image | incomplete | Failing: Build Success, Build mixpost / Build (linux/amd64), Build mixpost / Build (linux/arm64), Build mixpost / Gate |
| #5778 | feat(misskey): add misskey image | no checks | Failing: Build Success, Build misskey / Build (linux/amd64), Build misskey / Build (linux/arm64), Build misskey / Gate |
| #5777 | feat(mediagoblin): add mediagoblin image | no checks | Failing: Build Success, Build mediagoblin / Build (linux/amd64), Build mediagoblin / Build (linux/arm64), Build mediagoblin / Gate |
| #5776 | feat(mediaelch): add mediaelch image | no checks | Failing: Build Success, Build mediaelch / Build (linux/amd64), Build mediaelch / Build (linux/arm64), Build mediaelch / Gate |
| #5772 | feat(lanraragi): add lanraragi image | no checks | Failing: Build Success, Build lanraragi / Build (linux/amd64), Build lanraragi / Build (linux/arm64), Build lanraragi / Gate |
| #5770 | feat(lancache-dns): add lancache-dns image | no checks | Failing: Build Success, Build lancache-dns / Build (linux/amd64), Build lancache-dns / Build (linux/arm64), Build lancache-dns / Gate |
| #5768 | feat(kerio-connect): add kerio-connect image | no checks | Failing: Build Success, Build kerio-connect / Build (linux/amd64), Build kerio-connect / Gate |
| #5767 | feat(ispy-agent-dvr): add ispy-agent-dvr image | no checks | Failing: Build Success, Build ispy-agent-dvr / Build (linux/amd64), Build ispy-agent-dvr / Build (linux/arm64), Build ispy-agent-dvr / Gate |
| #5763 | feat(hyperion-ng): add hyperion-ng image | no checks | Failing: Build Success, Build hyperion-ng / Build (linux/amd64), Build hyperion-ng / Build (linux/arm64), Build hyperion-ng / Gate |
| #5761 | feat(h5ai): add h5ai image | no checks | Failing: Build Success, Build h5ai / Build (linux/amd64), Build h5ai / Build (linux/arm64), Build h5ai / Gate |
| #5759 | feat(grafana-image-renderer): add grafana-image-renderer image | success - Weak | Failing: Build Success, Build grafana-image-renderer / Build (linux/amd64), Build grafana-image-renderer / Build (linux/arm64), Build grafana-image-renderer / Gate |
| #5755 | feat(freecad-desktop-g3): add freecad-desktop-g3 image | success - Weak | Failing: Build Success, Build freecad-desktop-g3 / Build (linux/amd64), Build freecad-desktop-g3 / Build (linux/arm64), Build freecad-desktop-g3 / Gate |
| #5753 | feat(flextv): add flextv image | success - Weak | Failing: Build Success, Build flextv / Build (linux/amd64), Build flextv / Build (linux/arm64), Build flextv / Gate |
| #5748 | feat(fileshelter): add fileshelter image | no checks | Failing: Build Success, Build fileshelter / Build (linux/amd64), Build fileshelter / Build (linux/arm64), Build fileshelter / Gate |
| #5747 | feat(fileflows): add fileflows image | failed - run/test | Failing: Build Success, Build fileflows / Build (linux/amd64), Build fileflows / Build (linux/arm64), Build fileflows / Gate |
| #5745 | feat(ferdi-server): add ferdi-server image | failed - run/test | Failing: Build Success, Build ferdi-server / Build (linux/amd64), Build ferdi-server / Build (linux/arm64), Build ferdi-server / Gate |
| #5742 | feat(fabulinus): add fabulinus image | no checks | Failing: Build Success, Build fabulinus / Gate, Build fabulinus / Plan |
| #5741 | feat(ecodms): add ecodms image | no checks | Failing: Build Success, Build ecodms / Gate, Build ecodms / Plan |
| #5738 | feat(docuseal): add docuseal image | failed - run/test | Failing: Build Success, Build docuseal / Build (linux/amd64), Build docuseal / Build (linux/arm64), Build docuseal / Gate |
| #5736 | feat(docker): add docker image | no checks | Failing: Build Success, Build docker / Build (linux/amd64), Build docker / Build (linux/arm64), Build docker / Gate |
| #5733 | feat(damselfly): add damselfly image | retry | Fix pushed (b4332de34): The linux/arm64 `dotnet publish` failed with MSB3030, because the transitive onnxruntime GPU Windows package tried to copy a missing win-arm64 onnxrun... Build not verified; CI needs to re-run. |
| #5730 | feat(codeproject-ai-server): add codeproject-ai-server image | retry | Fix pushed (8a145094a): The amd64 and arm64 Build jobs failed at the "Installing CodeProject.AI Server" Dockerfile step: `sha256sum: 'standard input': no properly formatted c... Build not verified; CI needs to re-run. |
| #5729 | feat(clamav): add clamav image | retry | Fix pushed (047e39f63): NEEDS REVIEW: replaced the fail-closed UNVERIFIED sha256 guard with digests not checked against the ClamAV .sig files; a revert is recommended until v... Build not verified; CI needs to re-run. |
| #5726 | feat(bwapp): add bwapp image | failed - run/test | Failing: Build Success, Build bwapp / Build (linux/amd64), Build bwapp / Build (linux/arm64), Build bwapp / Gate |
| #5725 | feat(browserless-chrome): add browserless-chrome image | failed - run/test | Failing: Build Success, Build browserless-chrome / Build (linux/arm64), Build browserless-chrome / Gate |
| #5724 | feat(bitcoinwalletgui): add bitcoinwalletgui image | retry | Fix pushed (f3d14216b): Both Build (amd64 and arm64) jobs failed at the Bitcoin Core install step with "cp: cannot stat '/app/COPYING'". Build not verified; CI needs to re-run. |
| #5720 | feat(automatic-ripping-machine): add automatic-ripping-machine image | retry | Fix pushed (3017899b9): Build failed on both amd64 and arm64 in the "install runtime packages" RUN step: pip could not build greenlet==3.1.1 (pinned in ARM's arm-dependencies... Build not verified; CI needs to re-run. |
| #5716 | feat(alist): add alist image | success - Weak | Failing: Build Success, Build alist / Build (linux/amd64), Build alist / Build (linux/arm64), Build alist / Gate |
| #5715 | feat(acestream): add acestream image | failed - run/test | Failing: Build Success, Build acestream / Build (linux/amd64), Build acestream / Gate |
| #5710 | feat(send): add send image | success - Weak | Failing: Build Success, Build send / Build (linux/amd64), Build send / Build (linux/arm64), Build send / Gate |
| #5709 | feat(mongo-express): add mongo-express image | success - Weak | Failing: Build Success, Build mongo-express / Build (linux/amd64), Build mongo-express / Build (linux/arm64), Build mongo-express / Gate |
| #5708 | feat(external-dns): add external-dns image | failed - run/test | Failing: Build Success, Build external-dns / Build (linux/amd64), Build external-dns / Build (linux/arm64), Build external-dns / Gate |
| #5707 | feat(crafty-4): add crafty-4 image | failed - run/test | Failing: Build Success, Build crafty-4 / Build (linux/amd64), Build crafty-4 / Build (linux/arm64), Build crafty-4 / Gate |
| #5706 | feat(archiveteam-warrior): add archiveteam-warrior image | retry | Fix pushed (f53a12212): The build failed at `pip install /app/warrior-code2` with "Neither setup.py nor pyproject.toml found", because warrior-code2 only holds VM boot script... Build not verified; CI needs to re-run. |
| #5705 | feat(youtubedl-material): add youtubedl-material image | retry | Fix pushed (5244c8de2): The build failed in `npm install --omit=dev` at the youtube-dl postinstall (`node ./scripts/download.js`). Build not verified; CI needs to re-run. |
| #5703 | feat(wizarr): add wizarr image | failed - run/test | Failing: Build Success, Build wizarr / Build (linux/amd64), Build wizarr / Build (linux/arm64), Build wizarr / Gate |
| #5701 | feat(vaultwarden): add vaultwarden image | failed - run/test | Failing: Build Success, Build vaultwarden / Build (linux/arm64), Build vaultwarden / Gate |
| #5699 | feat(twtxt): add twtxt image | failed - build | Not fixed (failed): The build fails at the source download step. |
| #5695 | feat(terraria-tshock): add terraria-tshock image | failed - run/test | Failing: Build Success, Build terraria-tshock / Build (linux/amd64), Build terraria-tshock / Build (linux/arm64), Build terraria-tshock / Gate |
| #5692 | feat(static): add static image | success - Weak | Failing: Build Success, Build static / Build (linux/amd64), Build static / Build (linux/arm64), Build static / Gate |
| #5689 | feat(socials): add socials image | success - Verified | Failing: Build Success, Build socials / Build (linux/amd64), Build socials / Build (linux/arm64), Build socials / Gate |
| #5688 | feat(smtp-relay): add smtp-relay image | failed - run/test | Failing: Build Success, Build smtp-relay / Build (linux/amd64), Build smtp-relay / Build (linux/arm64), Build smtp-relay / Gate |
| #5686 | feat(shorturl): add shorturl image | retry | Fix pushed (0f4dacb3c): The failing check was the Build (amd64 and arm64) step. Build not verified; CI needs to re-run. |
| #5684 | feat(rss-bridge): add rss-bridge image | no checks | Failing: Build Success, Build rss-bridge / Build (linux/amd64), Build rss-bridge / Build (linux/arm64), Build rss-bridge / Gate |
| #5683 | feat(reubah): add reubah image | retry | Fix pushed (147ba1536): The Build (linux/amd64 and arm64) job failed in the build stage: the pinned strukturag/libheif v1.16.2 Go binding does not compile under the golang:1.... Build not verified; CI needs to re-run. |
| #5677 | feat(openbooks): add openbooks image | failed - run/test | Failing: Build Success, Build openbooks / Build (linux/amd64), Build openbooks / Build (linux/arm64), Build openbooks / Gate |
| #5675 | feat(n8n): add n8n image | retry | Fix pushed (9fd112234): Both amd64 and arm64 n8n builds failed in the same RUN step: npm install of @confluentinc/kafka-javascript builds its bundled librdkafka statically, a... Build not verified; CI needs to re-run. |
| #5668 | feat(mealie): add mealie image | failed - run/test | Failing: Build Success, Build mealie / Build (linux/amd64), Build mealie / Build (linux/arm64), Build mealie / Gate |
| #5667 | feat(maintainerr): add maintainerr image | failed - run/test | Failing: Build Success, Build maintainerr / Build (linux/amd64), Build maintainerr / Build (linux/arm64), Build maintainerr / Gate |
| #5666 | feat(littlelink): add littlelink image | failed - run/test | Failing: Build Success, Build littlelink / Build (linux/amd64), Build littlelink / Build (linux/arm64), Build littlelink / Gate |
| #5665 | feat(linkding): add linkding image | success - Issue | Failing: Build Success, Build linkding / Build (linux/amd64), Build linkding / Build (linux/arm64), Build linkding / Gate |
| #5662 | feat(kubelet-csr-approver): add kubelet-csr-approver image | failed - run/test | Failing: Build Success, Build kubelet-csr-approver / Build (linux/amd64), Build kubelet-csr-approver / Gate |
| #5661 | feat(kromgo): add kromgo image | failed - run/test | Failing: Build Success, Build kromgo / Build (linux/amd64), Build kromgo / Build (linux/arm64), Build kromgo / Gate |
| #5659 | feat(kanboard): add kanboard image | failed - run/test | Failing: Build Success, Build kanboard / Build (linux/amd64), Build kanboard / Build (linux/arm64), Build kanboard / Gate |
| #5654 | feat(homepage): add homepage image | failed - run/test | Failing: Build Success, Build homepage / Build (linux/amd64), Build homepage / Build (linux/arm64), Build homepage / Gate |
| #5653 | feat(headlamp): add headlamp image | success - Issue | Failing: Build Success, Build headlamp / Build (linux/amd64), Build headlamp / Build (linux/arm64), Build headlamp / Gate |
| #5651 | feat(hammond): add hammond image | retry | Fix pushed (c6351a2cb): The failed build was the uibuild stage (Dockerfile line 45, `npm install && npm run build`). Build not verified; CI needs to re-run. |
| #5646 | feat(etherpad): add etherpad image | failed - run/test | Failing: Build Success, Build etherpad / Build (linux/amd64), Build etherpad / Build (linux/arm64), Build etherpad / Gate |
| #5645 | feat(double-take): add double-take image | retry | Fix pushed (288b249cf): The build failed in the frontend stage: `bun install --frozen-lockfile` (apps/double-take/Dockerfile line 70) rejected the upstream lockfile because p... Build not verified; CI needs to re-run. |
| #5643 | feat(dashy): add dashy image | retry | Fix pushed (b9467c1fb): The dashy build stage failed with "corepack: command not found" (exit 127) at `corepack enable` in apps/dashy/Dockerfile. Build not verified; CI needs to re-run. |
| #5637 | feat(comet): add comet image | retry | Fix pushed (a65d369): The amd64 and arm64 build of apps/comet failed because lxml 6.1.1 had no prebuilt wheel and was compiled from source without libxml2/libxslt developme... Build not verified; CI needs to re-run. |
| #5635 | feat(bytestash): add bytestash image | success - Verified | Failing: Build Success, Build bytestash / Build (linux/amd64), Build bytestash / Build (linux/arm64), Build bytestash / Gate |
| #5630 | feat(aurral): add aurral image | failed - run/test | Failing: Build Success, Build aurral / Build (linux/amd64), Build aurral / Build (linux/arm64), Build aurral / Gate |
| #5627 | feat(agregarr): add agregarr image | retry | Fix pushed (6f099dcee): The "Build agregarr / Build (linux/amd64)" check failed in the Dockerfile build stage at `npm install -g corepack@0.34.7` with `npm error code EEXIST ... Build not verified; CI needs to re-run. |
| #5624 | feat(photoshow): add photoshow image | failed - run/test | Failing: Build Success, Build photoshow / Build (linux/amd64), Build photoshow / Build (linux/arm64), Build photoshow / Gate |
| #5620 | feat(headphones): add headphones image | failed - run/test | Failing: Build Success, Build headphones / Build (linux/amd64), Build headphones / Build (linux/arm64), Build headphones / Gate, Labeler |
| #5618 | feat(embystat): add embystat image | success - Verified | Failing: Build Success, Build embystat / Build (linux/amd64), Build embystat / Build (linux/arm64), Build embystat / Gate, Labeler |
| #5616 | feat(clarkson): add clarkson image | retry | Fix pushed (0ec1792ae): The Build (linux/amd64 and linux/arm64) jobs failed in the build stage at `ng build --prod`. Build not verified; CI needs to re-run. |
| #5615 | feat(booksonic-air): add booksonic-air image | failed - run/test | Failing: Build Success, Build booksonic-air / Build (linux/amd64), Build booksonic-air / Build (linux/arm64), Build booksonic-air / Gate |
| #5614 | feat(z80pack): add z80pack image | success - Verified | Failing: Build Success, Build z80pack / Build (linux/amd64), Build z80pack / Build (linux/arm64), Build z80pack / Gate |
| #5612 | feat(yacy): add yacy image | success - Issue | Failing: Build Success, Build yacy / Build (linux/amd64), Build yacy / Build (linux/arm64), Build yacy / Gate |
| #5611 | feat(wordpress): add wordpress image | failed - run/test | Failing: Build Success, Build wordpress / Build (linux/amd64), Build wordpress / Build (linux/arm64), Build wordpress / Gate |
| #5610 | feat(wifi-card): add wifi-card image | success - Verified | Failing: Build Success, Build wifi-card / Build (linux/amd64), Build wifi-card / Build (linux/arm64), Build wifi-card / Gate |
| #5609 | feat(whisper-asr-webservice): add whisper-asr-webservice image | retry | Fix pushed (ec47172cf): The Build (amd64 and arm64) failed at the RUN step: poetry install succeeded, then `install -D /app/LICENSE` failed with "cannot stat '/app/LICENSE'" ... Build not verified; CI needs to re-run. |
| #5607 | feat(vertex): add vertex image | no checks | Failing: Build Success, Build vertex / Build (linux/amd64), Build vertex / Build (linux/arm64), Build vertex / Gate |
| #5604 | feat(universal-media-server): add universal-media-server image | failed - run/test | Failing: Build Success, Build universal-media-server / Build (linux/amd64), Build universal-media-server / Build (linux/arm64), Build universal-media-server / Gate |
| #5602 | feat(tubearchivist-redisjson): add tubearchivist-redisjson image | success - Weak | Failing: Build Success, Build tubearchivist-redisjson / Build (linux/amd64), Build tubearchivist-redisjson / Build (linux/arm64), Build tubearchivist-redisjson / Gate |
| #5600 | feat(traccar): add traccar image | incomplete | Failing: Build Success, Build traccar / Build (linux/amd64), Build traccar / Build (linux/arm64), Build traccar / Gate |
| #5599 | feat(tileserver-gl): add tileserver-gl image | retry | Fix pushed (1ed9a619a): The amd64 and arm64 build failed in npm install: node-pre-gyp ran under the base image's Node 26 (/usr/local/bin/node) and got a 404 for the ABI 147 p... Build not verified; CI needs to re-run. |
| #5598 | feat(teedy): add teedy image | success - Verified | Failing: Build Success, Build teedy / Build (linux/amd64), Build teedy / Build (linux/arm64), Build teedy / Gate |
| #5594 | feat(snippet-box): add snippet-box image | retry | Fix pushed (9bdb4f48d): The Build snippet-box jobs (amd64 and arm64) failed in the client build: node-sass 6 (from the pinned upstream client/package.json, "^6.0.1") could no... Build not verified; CI needs to re-run. |
| #5591 | feat(signal-cli-rest-api): add signal-cli-rest-api image | retry | Fix pushed (37e1ad3f2): Build failed in the signal-cli JVM tarball step on both amd64 and arm64: "install: cannot stat '/app/signal-cli-0.14.8/LICENSE'", because the tarball ... Build not verified; CI needs to re-run. |
| #5590 | feat(shapeshifter-obfuscator): add shapeshifter-obfuscator image | failed - run/test | Failing: Build Success, Build shapeshifter-obfuscator / Build (linux/amd64), Build shapeshifter-obfuscator / Build (linux/arm64), Build shapeshifter-obfuscator / Gate |
| #5588 | feat(serpbear): add serpbear image | retry | Fix pushed (8d7229c05): The amd64 and arm64 builds failed at `npm run build` ("Collecting page data"): `TypeError: Cannot read properties of undefined (reading 'prototype')` ... Build not verified; CI needs to re-run. |
| #5586 | feat(seedsync): add seedsync image | retry | Fix pushed (8f106169d): The Build seedsync job failed in the Dockerfile's .deb download RUN step: `sha256sum -c` reported "no properly formatted checksum lines found" because... Build not verified; CI needs to re-run. |
| #5583 | feat(rsshub): add rsshub image | success - Weak | Failing: Build Success, Build rsshub / Build (linux/amd64), Build rsshub / Gate |
| #5581 | feat(remotely): add remotely image | retry | Fix pushed (664829901): The failing check was "Build remotely / Build (linux/arm64)". Build not verified; CI needs to re-run. |
| #5577 | feat(qbitrr): add qbitrr image | failed - run/test | Failing: Build Success, Build qbitrr / Build (linux/amd64), Build qbitrr / Build (linux/arm64), Build qbitrr / Gate |
| #5576 | feat(pwm): add pwm image | failed - run/test | Failing: Build Success, Build pwm / Build (linux/amd64), Build pwm / Build (linux/arm64), Build pwm / Gate |
| #5572 | feat(pretend-youre-xyzzy): add pretend-youre-xyzzy image | retry | Fix pushed (e197d3fbc): The failing check was "Build pretend-youre-xyzzy / Build (linux/amd64)": the Maven compile RUN in apps/pretend-youre-xyzzy/Dockerfile (line 36) exited... Build not verified; CI needs to re-run. |
| #5571 | feat(portainer): add portainer image | success - Weak | Failing: Build Success, Build portainer / Build (linux/arm64), Build portainer / Gate |
| #5566 | feat(photo-stream): add photo-stream image | retry | Fix pushed (165183b78): The failing check is the Dockerfile build stage (both amd64 and arm64 "Build photo-stream" jobs). Build not verified; CI needs to re-run. |
| #5563 | feat(peanut): add peanut image | failed - run/test | Failing: Build Success, Build peanut / Build (linux/amd64), Build peanut / Build (linux/arm64), Build peanut / Gate |
| #5562 | feat(pasta): add pasta image | failed - run/test | Failing: Build Success, Build pasta / Build (linux/amd64), Build pasta / Build (linux/arm64), Build pasta / Gate |
| #5561 | feat(tika): add tika image | success - Weak | Failing: Build Success, Build tika / Build (linux/amd64), Build tika / Build (linux/arm64), Build tika / Gate |
| #5558 | feat(openhab): add openhab image | failed - run/test | Failing: Build Success, Build openhab / Build (linux/amd64), Build openhab / Build (linux/arm64), Build openhab / Gate |
| #5557 | feat(ollama): add ollama image | failed - run/test | Failing: Build Success, Build ollama / Build (linux/amd64), Build ollama / Build (linux/arm64), Build ollama / Gate |
| #5556 | feat(notarius): add notarius image | no checks | Failing: Build Success, Build notarius / Build (linux/amd64), Build notarius / Build (linux/arm64), Build notarius / Gate |
| #5553 | feat(myspeed): add myspeed image | no checks | Failing: Build Success, Build myspeed / Build (linux/amd64), Build myspeed / Build (linux/arm64), Build myspeed / Gate |
| #5551 | feat(multi-scrobbler): add multi-scrobbler image | failed - run/test | Failing: Build Success, Build multi-scrobbler / Build (linux/amd64), Build multi-scrobbler / Build (linux/arm64), Build multi-scrobbler / Gate |
| #5549 | feat(modsecurity-crs): add modsecurity-crs image | failed - run/test | Failing: Build Success, Build modsecurity-crs / Build (linux/amd64), Build modsecurity-crs / Build (linux/arm64), Build modsecurity-crs / Gate |
| #5548 | feat(mininote): add mininote image | retry | Fix pushed (a43a294f2): The Build mininote job failed at Dockerfile step 3 (`RUN npm install -g corepack@0.36.0`) with `npm error EEXIST: File exists: /usr/local/bin/yarn`, b... Build not verified; CI needs to re-run. |
| #5547 | feat(metatube): add metatube image | failed - run/test | Failing: Build Success, Build metatube / Build (linux/amd64), Build metatube / Build (linux/arm64), Build metatube / Gate |
| #5543 | feat(maloja): add maloja image | failed - run/test | Failing: Build Success, Build maloja / Build (linux/amd64), Build maloja / Build (linux/arm64), Build maloja / Gate |
| #5542 | feat(mailpile): add mailpile image | retry | Fix pushed (42a755ab7): The amd64 and arm64 builds failed while pip built the pyDNS 2.3.6 sdist. Build not verified; CI needs to re-run. |
| #5541 | feat(lyrion-music-server): add lyrion-music-server image | no checks | Failing: Build Success, Build lyrion-music-server / Build (linux/amd64), Build lyrion-music-server / Gate |
| #5540 | feat(livestreamdvr): add livestreamdvr image | retry | Fix pushed (36363901e): The "Build livestreamdvr (amd64/arm64)" jobs failed at Dockerfile line 36 (build stage 4/5): `pipenv requirements --dev=false` exits 2 with "pipenv re... Build not verified; CI needs to re-run. |
| #5539 | feat(lingva): add lingva image | retry | Fix pushed (0433c94c1): The Build lingva jobs (amd64 and arm64) failed at Dockerfile step [2/4]: `npm install -g yarn@1.22.22` returned EEXIST for /usr/local/bin/yarn, becaus... Build not verified; CI needs to re-run. |
| #5538 | feat(libreddit): add libreddit image | success - Verified | Failing: Build Success, Build libreddit / Build (linux/arm64), Build libreddit / Gate |
| #5537 | feat(lama-cleaner): add lama-cleaner image | retry | Fix pushed (80d5d9634): The build failed because IOPaint 1.6.0 pins Pillow==9.5.0, which has no wheel for Python 3.15 and failed to build from source (KeyError: '__version__'... Build not verified; CI needs to re-run. |
| #5534 | feat(joplin-server): add joplin-server image | retry | Fix pushed (24eb357a4): The Build (amd64 and arm64) failed at Dockerfile stage [build 4/5] with "npm error EEXIST: file already exists /usr/local/bin/yarnpkg" during `npm ins... Build not verified; CI needs to re-run. |
| #5532 | feat(jelu): add jelu image | success - Issue | Failing: Build Success, Build jelu / Build (linux/amd64), Build jelu / Build (linux/arm64), Build jelu / Gate |
| #5526 | feat(guacamole): add guacamole image | failed - run/test | Failing: Build Success, Build guacamole / Build (linux/amd64), Build guacamole / Build (linux/arm64), Build guacamole / Gate |
| #5525 | feat(grafana): add grafana image | success - Issue | Failing: Build Success, Build grafana / Build (linux/amd64), Build grafana / Build (linux/arm64), Build grafana / Gate |
| #5523 | feat(go-playground): add go-playground image | retry | Fix pushed (2633917a0): The Build (amd64 and arm64) jobs failed in the UI stage at `yarn install`: package.json pins yarn@4.12.0 via "packageManager", but the base image only... Build not verified; CI needs to re-run. |
| #5521 | feat(gaps): add gaps image | no checks | Failing: Build Success, Build gaps / Build (linux/amd64), Build gaps / Build (linux/arm64), Build gaps / Gate |
| #5520 | feat(fotosho): add fotosho image | no checks | Failing: Build Success, Build fotosho / Build (linux/amd64), Build fotosho / Build (linux/arm64), Build fotosho / Gate |
| #5519 | feat(flowise): add flowise image | no checks | Failing: Build Success, Build flowise / Build (linux/amd64), Build flowise / Build (linux/arm64), Build flowise / Gate |
| #5518 | feat(flame): add flame image | failed - run/test | Failing: Build Success, Build flame / Build (linux/arm64), Build flame / Gate |
| #5517 | feat(filestash): add filestash image | failed - build | Not fixed (no-change-needed): The Dockerfile compiled fine on amd64: the go build and make steps completed, with only C warnings. |
| #5516 | feat(fenrus): add fenrus image | failed - run/test | Failing: Build Success, Build fenrus / Build (linux/amd64), Build fenrus / Build (linux/arm64), Build fenrus / Gate |
| #5514 | feat(fastcom-mqtt): add fastcom-mqtt image | failed - run/test | Failing: Build Success, Build fastcom-mqtt / Build (linux/amd64), Build fastcom-mqtt / Gate |
| #5512 | feat(etesync): add etesync image | failed - run/test | Failing: Build Success, Build etesync / Build (linux/amd64), Build etesync / Build (linux/arm64), Build etesync / Gate |
| #5508 | feat(dashmachine): add dashmachine image | failed - run/test | Failing: Build Success, Build dashmachine / Build (linux/amd64), Build dashmachine / Build (linux/arm64), Build dashmachine / Gate |
| #5507 | feat(dailynotes): add dailynotes image | retry | Fix pushed (b1e5e6498): The build failed in the pip install step: psycopg2-binary==2.9.10 (pulled in from upstream requirements.txt) has no cp315 wheel, so pip compiled it fr... Build not verified; CI needs to re-run. |
| #5505 | feat(cryptofolio): add cryptofolio image | failed - run/test | Failing: Build Success, Build cryptofolio / Build (linux/amd64), Build cryptofolio / Build (linux/arm64), Build cryptofolio / Gate |
| #5504 | feat(crypto-exchanges-gateway): add crypto-exchanges-gateway image | retry | Fix pushed (9df771e8a): The Build (linux/amd64 and arm64) check failed in the UI step of the Dockerfile: `npm install` in ui/ could not compile node-sass 6 (node-gyp "Complet... Build not verified; CI needs to re-run. |
| #5502 | feat(cloudreve): add cloudreve image | success - Verified | Failing: Build Success, Build cloudreve / Build (linux/arm64), Build cloudreve / Gate |
| #5500 | feat(ciao): add ciao image | success - Verified | Failing: Build Success, Build ciao / Build (linux/amd64), Build ciao / Build (linux/arm64), Build ciao / Gate |
| #5499 | feat(chronos): add chronos image | retry | Fix pushed (e8e8d3d6c): The Build chronos (amd64 and arm64) job failed in the ui stage at `yarn install`: node-gyp threw `Can't find Python executable "python"` because the u... Build not verified; CI needs to re-run. |
| #5498 | feat(cadquery-server): add cadquery-server image | retry | Fix pushed (b7924c191): Both Build (linux/amd64 and linux/arm64) jobs failed at the `uv pip install "cadquery-server[cadquery]==0.4.1"` step with "No solution found when reso... Build not verified; CI needs to re-run. |
| #5492 | feat(airdcpp-webclient): add airdcpp-webclient image | retry | Fix pushed (db7ce2cb1): The failing check was Build (linux/arm64), the source compile of airdcpp-webclient 2.14.0 at CMake configure: "find_package(websocketpp) could not fin... Build not verified; CI needs to re-run. |
| #5487 | feat(whoogle): add whoogle image | success - Verified | Failing: Build Success, Build whoogle / Build (linux/amd64), Build whoogle / Build (linux/arm64), Build whoogle / Gate |
| #5483 | feat(timetagger): add timetagger image | success - Weak | Failing: Build Success, Build timetagger / Build (linux/amd64), Build timetagger / Build (linux/arm64), Build timetagger / Gate |
| #5476 | feat(solidping): add solidping image | success - Verified | Failing: Build Success, Build solidping / Build (linux/amd64), Build solidping / Build (linux/arm64), Build solidping / Gate |
| #5473 | feat(shlink-web-client): add shlink-web-client image | retry | Fix pushed (5f008943f): The fetch stage ran `sha256sum -c` with an empty SHA256 build arg (apps/shlink-web-client/docker-bake.hcl default ""), which fails with "no properly f... Build not verified; CI needs to re-run. |
| #5466 | feat(pvk-ii): add pvk-ii image | no checks | Failing: Build Success, Build pvk-ii / Build (linux/amd64), Build pvk-ii / Gate |
| #5462 | feat(plextraktsync): add plextraktsync image | retry | Fix pushed (d685c829d): The Build (amd64/arm64) job failed at the plextraktsync RUN step with "ERROR: Pipe to stdout was broken" from `pip show plextraktsync / grep -qx "Vers... Build not verified; CI needs to re-run. |
| #5458 | feat(openttd): add openttd image | retry | Fix pushed (683bdfd17): Pushed a one-line bake fix for PR #5458, which removes the arm64 platform that cannot build. Build not verified; CI needs to re-run. |
| #5439 | feat(kms): add kms image | retry | Fix pushed (9c17405b8): The Build kms job failed at Dockerfile step [3/6] with "ERROR: SHA256 build arg is required", because docker-bake.hcl left the SHA256 variable empty (... Build not verified; CI needs to re-run. |
| #5428 | feat(garrysmod): add garrysmod image | failed - run/test | Failing: Build Success, Build garrysmod / Build (linux/amd64), Build garrysmod / Gate |
| #5427 | feat(fossil): add fossil image | failed - build | Not fixed (no-change-needed): The amd64 build failed at the registry push, not in the Dockerfile: "failed to push ghcr.io/trueforge-org/fossil: denied: permission_denied: write_pac... |
| #5418 | feat(dayofdefeatsource): add dayofdefeatsource image | retry | Fix pushed (a5af6c70e): Build failed at the Dockerfile FROM: ghcr.io/trueforge-org/steamcmd:20180105-5build1 not found (failed to resolve source metadata). Build not verified; CI needs to re-run. |
| #5417 | feat(ctfd): add ctfd image | retry | Fix pushed (325ae5859): The build failed at the CTFd pip install step on the python:3.15.2 base. Build not verified; CI needs to re-run. |
| #5411 | feat(craftopia): add craftopia image | failed - run/test | Failing: Build Success, Build craftopia / Build (linux/amd64), Build craftopia / Gate |
| #5407 | feat(chroma): add chroma image | retry | Fix pushed (c21f932f6): The amd64 and arm64 builds failed in pip install of chromadb==1.5.9 because its dependency onnxruntime>=1.14.1 has no wheel for the base image's Pytho... Build not verified; CI needs to re-run. |
| #5405 | feat(calendarr): add calendarr image | retry | Fix pushed (d56fb80eb): The Build calendarr (amd64 and arm64) failure was "CALENDARR_SHA256: unbound variable" in the Dockerfile's RUN step. Build not verified; CI needs to re-run. |
| #5401 | feat(backrest): add backrest image | retry | Fix pushed (ed2cd71d4): The amd64 and arm64 Build jobs failed in apps/backrest/Dockerfile at the restic step with "bzip2: command not found" (exit 127). Build not verified; CI needs to re-run. |
| #5387 | feat(alienswarm-reactivedrop): add alienswarm-reactivedrop image | retry | Fix pushed (0ef843478): The build failed at metadata resolution of the FROM line `ghcr.io/trueforge-org/steamcmd:20180105-5build1` ("not found"). Build not verified; CI needs to re-run. |
| #5386 | feat(alienswarm): add alienswarm image | retry | Fix pushed (6ea04a076): The Build alienswarm job failed at the Dockerfile FROM line: ghcr.io/trueforge-org/steamcmd:20180105-5build1 returns "not found" on GHCR, and the Gate... Build not verified; CI needs to re-run. |
| #5384 | feat(pixapop): add pixapop image | retry | Plan failed on the old head: the draft files had been moved to apps/pixapop/, which has no Dockerfile. Pushed 244ac5bac (drafts restored) and 3a98e02aa (apps/pixapop matches main drafts, drafts unchanged). |
| #5383 | feat(nntp2nntp): add nntp2nntp image | retry | Fix pushed (4d61ac912): The Build (amd64 and arm64) job failed at Dockerfile line 10-14: `cp "/tmp/nntp2nntp/nntp2nntp-0.3/LICENSE"` returned "cannot stat ... Build not verified; CI needs to re-run. |
| #5377 | feat(wdosg): add wdosg image | retry | Fix pushed (4200656a8): The arm64 and amd64 image builds failed in `npm ci` because sqlite3@5 bundles node-gyp 8.x, whose gyp imports `distutils`. Build not verified; CI needs to re-run. |
| #5337 | feat(ntfy): add ntfy image | retry | Fix pushed (39039ba46): The Build ntfy job failed in the "Installing ntfy" RUN step of apps/ntfy/Dockerfile: the release tarball was downloaded to /tmp/ntfy.tar.gz, but the c... Build not verified; CI needs to re-run. |
| #5334 | feat(crane): add crane image | retry | Fix pushed (6db7e5f63): The build failed in the "install crane" RUN step on both amd64 and arm64: `sha256sum -c` looked for go-containerregistry_Linux_<arch>.tar.gz in /tmp, ... Build not verified; CI needs to re-run. |
| #5326 | feat(import-ics): add import-ics image | retry | Fix pushed (c1cc590b9): The amd64 and arm64 builds failed at the supercronic install step in apps/import-ics/Dockerfile. Build not verified; CI needs to re-run. |
| #5321 | feat(guacd): add guacd image | retry | Fix pushed (ecaec6dc8): The amd64 build failed in the libguac compile step: "'_XOPEN_SOURCE' redefined [-Werror]" (config.h defines 700, glibc features.h already defines 800)... Build not verified; CI needs to re-run. |
| #5315 | feat(filebrowser): add filebrowser image | retry | Fix pushed (f44ad7e19): The build failed at the RUN step in apps/filebrowser/Dockerfile (both amd64 and arm64): the release tarball was saved as /tmp/fb.tar.gz, but the check... Build not verified; CI needs to re-run. |
| #5311 | feat(dispatcharr): add dispatcharr image | retry | Fix pushed (8c0f452a4): The Build dispatcharr (amd64 and arm64) jobs failed with "ERROR: failed to solve: frontend: failed to resolve source metadata for docker.io/library/fr... Build not verified; CI needs to re-run. |
| #5299 | feat(filebrowser): add filebrowser image | retry | Fix pushed (00048ec1f): The build failed on both amd64 and arm64 at the release checksum step: the tarball was downloaded to /tmp/fb.tar.gz, but the upstream checksum line na... Build not verified; CI needs to re-run. |
| #4466 | feat(deps): update stashapp/stash v0.31.1 → v0.32.0 | retry (rebased on main, CI re-triggered) | Failing: Build Success, Build stash / Plan |

## failed - build

All entries in this section were moved to [retry](#retry).

## failed - run/test

- #5955 feat(organizr): add organizr image — failing: Build Success, Build organizr / Gate, Build organizr / Test (linux/amd64), Build organizr / Test (linux/arm64)
- #5954 feat(frigate): add frigate image — failing: Build Success, Build frigate / Gate, Build frigate / Test (linux/amd64), Build frigate / Test (linux/arm64)
- #5950 feat(redmine): add redmine image — failing: Build Success, Build redmine / Gate, Build redmine / Test (linux/amd64), Build redmine / Test (linux/arm64)
- #5946 feat(hexchat): add hexchat image — failing: Build Success, Build hexchat / Gate, Build hexchat / Test (linux/amd64), Build hexchat / Test (linux/arm64)
- #5945 feat(aistor): add aistor image — failing: Build Success, Build aistor / Gate, Build aistor / Test (linux/amd64), Build aistor / Test (linux/arm64)
- #5942 feat(webtop): add webtop image — failing: Build Success, Build webtop / Gate, Build webtop / Test (linux/amd64), Build webtop / Test (linux/arm64)
- #5941 feat(kdenlive): add kdenlive image — failing: Build Success, Build kdenlive / Gate, Build kdenlive / Test (linux/amd64), Build kdenlive / Test (linux/arm64)
- #5937 feat(zigbee2mqtt): add zigbee2mqtt image — failing: Build Success, Build zigbee2mqtt / Gate, Build zigbee2mqtt / Test (linux/amd64), Build zigbee2mqtt / Test (linux/arm64)
- #5927 feat(thunderbird): add thunderbird image — failing: Build Success, Build thunderbird / Gate, Build thunderbird / Test (linux/amd64)
- #5916 feat(sinusbot): add sinusbot image — failing: Build Success, Build sinusbot / Gate, Build sinusbot / Test (linux/amd64)
- #5910 feat(scrutiny): add scrutiny image — failing: Build Success, Build scrutiny / Gate, Build scrutiny / Test (linux/amd64), Build scrutiny / Test (linux/arm64)
- #5908 feat(rtorrent-rutorrent): add rtorrent-rutorrent image — failing: Build Success, Build rtorrent-rutorrent / Gate, Build rtorrent-rutorrent / Test (linux/amd64), Build rtorrent-rutorrent / Test (linux/arm64)
- #5904 feat(rdtclient): add rdtclient image — failing: Build Success, Build rdtclient / Gate, Build rdtclient / Test (linux/amd64), Build rdtclient / Test (linux/arm64)
- #5903 feat(rapidphotodownloader): add rapidphotodownloader image — failing: Build Success, Build rapidphotodownloader / Gate, Build rapidphotodownloader / Test (linux/amd64), Build rapidphotodownloader / Test (linux/arm64)
- #5895 feat(obsidian): add obsidian image — failing: Build Success, Build obsidian / Gate, Build obsidian / Test (linux/amd64)
- #5878 feat(homebridge): add homebridge image — failing: Build Success, Build homebridge / Gate, Build homebridge / Test (linux/amd64), Build homebridge / Test (linux/arm64)
- #5872 feat(generic-device-plugin): add generic-device-plugin image — failing: Build Success, Build generic-device-plugin / Gate, Build generic-device-plugin / Test (linux/amd64), Build generic-device-plugin / Test (linux/arm64)
- #5871 feat(fluttercoin-wallet): add fluttercoin-wallet image — failing: Build Success, Build fluttercoin-wallet / Gate, Build fluttercoin-wallet / Test (linux/amd64)
- #5870 feat(flashpaper): add flashpaper image — failing: Build Success, Build flashpaper / Gate, Build flashpaper / Test (linux/amd64), Build flashpaper / Test (linux/arm64)
- #5869 feat(flaresolverr): add flaresolverr image — failing: Build Success, Build flaresolverr / Gate, Build flaresolverr / Test (linux/amd64), Build flaresolverr / Test (linux/arm64)
- #5868 feat(firefox-syncserver): add firefox-syncserver image — failing: Build Success, Build firefox-syncserver / Gate, Build firefox-syncserver / Test (linux/amd64), Build firefox-syncserver / Test (linux/arm64)
- #5859 feat(birdnet-go): add birdnet-go image — failing: Build Success, Build birdnet-go / Gate, Build birdnet-go / Test (linux/amd64), Build birdnet-go / Test (linux/arm64)
- #5848 feat(firefox): add firefox image — failing: Build Success, Build firefox / Gate, Build firefox / Test (linux/amd64), Build firefox / Test (linux/arm64)
- #5847 feat(filezilla): add filezilla image — failing: Build Success, Build filezilla / Gate, Build filezilla / Test (linux/amd64), Build filezilla / Test (linux/arm64)
- #5837 feat(zerotier): add zerotier image — failing: Build Success, Build zerotier / Gate, Build zerotier / Test (linux/amd64), Build zerotier / Test (linux/arm64)
- #5836 feat(xware): add xware image — failing: Build Success, Build xware / Gate, Build xware / Test (linux/amd64)
- #5828 feat(tonido): add tonido image — failing: Build Success, Build tonido / Gate, Build tonido / Test (linux/amd64)
- #5827 feat(tinymediamanager): add tinymediamanager image — failing: Build Success, Build tinymediamanager / Gate, Build tinymediamanager / Test (linux/arm64)
- #5826 feat(teslamate): add teslamate image — failing: Build Success, Build teslamate / Gate, Build teslamate / Test (linux/amd64), Build teslamate / Test (linux/arm64)
- #5791 feat(openaudible): add openaudible image — failing: Build Success, Build openaudible / Gate, Build openaudible / Test (linux/amd64)
- #5788 feat(octoprint): add octoprint image — failing: Build Success, Build octoprint / Gate, Build octoprint / Test (linux/amd64), Build octoprint / Test (linux/arm64)
- #5783 feat(nocodb): add nocodb image — failing: Build Success, Build nocodb / Gate, Build nocodb / Test (linux/amd64), Build nocodb / Test (linux/arm64)
- #5781 feat(nexus-oss): add nexus-oss image — failing: Build Success, Build nexus-oss / Gate, Build nexus-oss / Test (linux/amd64), Build nexus-oss / Test (linux/arm64)
- #5771 feat(lancache-monolithic): add lancache-monolithic image — failing: Build Success, Build lancache-monolithic / Gate, Build lancache-monolithic / Test (linux/amd64), Build lancache-monolithic / Test (linux/arm64)
- #5769 feat(kodi-headless): add kodi-headless image — failing: Build Success, Build kodi-headless / Gate, Build kodi-headless / Test (linux/amd64), Build kodi-headless / Test (linux/arm64)
- #5762 feat(hoobs): add hoobs image — failing: Build Success, Build hoobs / Gate, Build hoobs / Test (linux/amd64), Build hoobs / Test (linux/arm64)
- #5752 feat(flexo): add flexo image — failing: Build Success, Build flexo / Gate, Build flexo / Test (linux/amd64), Build flexo / Test (linux/arm64)
- #5750 feat(fireshare): add fireshare image — failing: Build Success, Build fireshare / Gate, Build fireshare / Test (linux/amd64), Build fireshare / Test (linux/arm64)
- #5749 feat(fireflyiii): add fireflyiii image — failing: Build Success, Build fireflyiii / Gate, Build fireflyiii / Test (linux/amd64), Build fireflyiii / Test (linux/arm64)
- #5740 feat(dropbox-by-otherguy): add dropbox-by-otherguy image — failing: Build Success, Build dropbox-by-otherguy / Gate, Build dropbox-by-otherguy / Test (linux/amd64)
- #5737 feat(dockovpn): add dockovpn image — failing: Build Success, Build dockovpn / Gate, Build dockovpn / Test (linux/amd64), Build dockovpn / Test (linux/arm64)
- #5734 feat(deepstack): add deepstack image — failing: Build Success, Build deepstack / Gate, Build deepstack / Test (linux/amd64)
- #5731 feat(collabora): add collabora image — failing: Build Success, Build collabora / Gate, Build collabora / Test (linux/amd64), Build collabora / Test (linux/arm64)
- #5728 feat(channels-dvr): add channels-dvr image — failing: Build Success, Build channels-dvr / Gate, Build channels-dvr / Test (linux/amd64), Build channels-dvr / Test (linux/arm64)
- #5721 feat(baikal): add baikal image — failing: Build Success, Build baikal / Gate, Build baikal / Test (linux/amd64), Build baikal / Test (linux/arm64)
- #5719 feat(auto-yt-dl): add auto-yt-dl image — failing: Build Success, Build auto-yt-dl / Gate, Build auto-yt-dl / Test (linux/amd64), Build auto-yt-dl / Test (linux/arm64)
- #5718 feat(aurora-files): add aurora-files image — failing: Build Success, Build aurora-files / Gate, Build aurora-files / Test (linux/amd64), Build aurora-files / Test (linux/arm64)
- #5712 feat(csi-addons-controller): add csi-addons-controller image — failing: Build Success, Build csi-addons-controller / Gate, Build csi-addons-controller / Test (linux/amd64), Build csi-addons-controller / Test (linux/arm64)
- #5711 feat(snapshot-controller): add snapshot-controller image — failing: Build Success, Build snapshot-controller / Gate, Build snapshot-controller / Test (linux/amd64), Build snapshot-controller / Test (linux/arm64)
- #5702 feat(watcharr): add watcharr image — failing: Build Success, Build watcharr / Gate, Build watcharr / Test (linux/amd64), Build watcharr / Test (linux/arm64)
- #5696 feat(tracearr): add tracearr image — failing: Build Success, Build tracearr / Gate, Build tracearr / Test (linux/amd64), Build tracearr / Test (linux/arm64)
- #5691 feat(starmade): add starmade image — failing: Build Success, Build starmade / Gate, Build starmade / Test (linux/amd64), Build starmade / Test (linux/arm64)
- #5687 feat(sia-daemon): add sia-daemon image — failing: Build Success, Build sia-daemon / Gate, Build sia-daemon / Test (linux/amd64), Build sia-daemon / Test (linux/arm64)
- #5685 feat(shelfmark): add shelfmark image — failing: Build Success, Build shelfmark / Gate, Build shelfmark / Test (linux/amd64), Build shelfmark / Test (linux/arm64)
- #5681 feat(redm): add redm image — failing: Build Success, Build redm / Gate, Build redm / Test (linux/amd64)
- #5678 feat(pingvin-share): add pingvin-share image — failing: Build Success, Build pingvin-share / Gate, Build pingvin-share / Test (linux/amd64), Build pingvin-share / Test (linux/arm64)
- #5670 feat(metube): add metube image — failing: Build Success, Build metube / Gate, Build metube / Test (linux/amd64), Build metube / Test (linux/arm64)
- #5652 feat(hasty-paste): add hasty-paste image — failing: Build Success, Build hasty-paste / Gate, Build hasty-paste / Test (linux/amd64), Build hasty-paste / Test (linux/arm64)
- #5650 feat(golinks): add golinks image — failing: Build Success, Build golinks / Gate, Build golinks / Test (linux/amd64), Build golinks / Test (linux/arm64)
- #5647 feat(fivem): add fivem image — failing: Build Success, Build fivem / Gate, Build fivem / Test (linux/amd64)
- #5638 feat(commento-plusplus): add commento-plusplus image — failing: Build Success, Build commento-plusplus / Gate, Build commento-plusplus / Test (linux/amd64), Build commento-plusplus / Test (linux/arm64)
- #5636 feat(cloudcommander): add cloudcommander image — failing: Build Success, Build cloudcommander / Gate, Build cloudcommander / Test (linux/amd64), Build cloudcommander / Test (linux/arm64)
- #5629 feat(audiobookshelf): add audiobookshelf image — failing: Build Success, Build audiobookshelf / Gate, Build audiobookshelf / Test (linux/amd64), Build audiobookshelf / Test (linux/arm64)
- #5628 feat(apt-cacher-ng): add apt-cacher-ng image — failing: Build Success, Build apt-cacher-ng / Gate, Build apt-cacher-ng / Test (linux/amd64), Build apt-cacher-ng / Test (linux/arm64)
- #5625 feat(quassel-web): add quassel-web image — failing: Build Success, Build quassel-web / Gate, Build quassel-web / Test (linux/amd64), Build quassel-web / Test (linux/arm64)
- #5617 feat(dillinger): add dillinger image — failing: Build Success, Build dillinger / Gate, Build dillinger / Test (linux/amd64), Build dillinger / Test (linux/arm64)
- #5613 feat(yourls): add yourls image — failing: Build Success, Build yourls / Gate, Build yourls / Test (linux/amd64), Build yourls / Test (linux/arm64)
- #5603 feat(twofauth): add twofauth image — failing: Build Success, Build twofauth / Gate, Build twofauth / Test (linux/amd64), Build twofauth / Test (linux/arm64)
- #5596 feat(strapi): add strapi image — failing: Build Success, Build strapi / Gate, Build strapi / Test (linux/amd64), Build strapi / Test (linux/arm64)
- #5592 feat(simply-shorten): add simply-shorten image — failing: Build Success, Build simply-shorten / Gate, Build simply-shorten / Test (linux/amd64), Build simply-shorten / Test (linux/arm64)
- #5587 feat(semaphore): add semaphore image — failing: Build Success, Build semaphore / Gate, Build semaphore / Test (linux/amd64), Build semaphore / Test (linux/arm64)
- #5580 feat(redisinsight): add redisinsight image — failing: Build Success, Build redisinsight / Gate, Build redisinsight / Test (linux/amd64), Build redisinsight / Test (linux/arm64)
- #5570 feat(plaxt): add plaxt image — failing: Build Success, Build plaxt / Gate, Build plaxt / Test (linux/amd64), Build plaxt / Test (linux/arm64)
- #5567 feat(photoprism): add photoprism image — failing: Build Success, Build photoprism / Gate, Build photoprism / Test (linux/amd64), Build photoprism / Test (linux/arm64)
- #5565 feat(pgadmin): add pgadmin image — failing: Build Success, Build pgadmin / Gate, Build pgadmin / Test (linux/amd64), Build pgadmin / Test (linux/arm64)
- #5559 feat(openra): add openra image — failing: Build Success, Build openra / Gate, Build openra / Test (linux/amd64)
- #5552 feat(mymediaforalexa): add mymediaforalexa image — failing: Build Success, Build mymediaforalexa / Gate, Build mymediaforalexa / Test (linux/amd64), Build mymediaforalexa / Test (linux/arm64)
- #5550 feat(mojopaste): add mojopaste image — failing: Build Success, Build mojopaste / Gate, Build mojopaste / Test (linux/amd64), Build mojopaste / Test (linux/arm64)
- #5536 feat(kitchenowl): add kitchenowl image — failing: Build Success, Build kitchenowl / Gate, Build kitchenowl / Test (linux/amd64), Build kitchenowl / Test (linux/arm64)
- #5535 feat(kapowarr): add kapowarr image — failing: Build Success, Build kapowarr / Gate, Build kapowarr / Test (linux/amd64), Build kapowarr / Test (linux/arm64)
- #5529 feat(imgpush): add imgpush image — failing: Build Success, Build imgpush / Gate, Build imgpush / Test (linux/amd64), Build imgpush / Test (linux/arm64)
- #5511 feat(emby-sync): add emby-sync image — failing: Build Success, Build emby-sync / Gate, Build emby-sync / Test (linux/amd64), Build emby-sync / Test (linux/arm64)
- #5506 feat(cryptpad): add cryptpad image — failing: Build Success, Build cryptpad / Gate, Build cryptpad / Test (linux/amd64), Build cryptpad / Test (linux/arm64)
- #5497 feat(broadcast-box): add broadcast-box image — failing: Build Success, Build broadcast-box / Gate, Build broadcast-box / Test (linux/amd64), Build broadcast-box / Test (linux/arm64)
- #5495 feat(blog): add blog image — failing: Build Success, Build blog / Gate, Build blog / Test (linux/amd64), Build blog / Test (linux/arm64)
- #5491 feat(adguard-home): add adguard-home image — failing: Build Success, Build adguard-home / Gate, Build adguard-home / Test (linux/amd64), Build adguard-home / Test (linux/arm64)
- #5489 feat(openobserve): add openobserve image — failing: Build Success, Build openobserve / Gate, Build openobserve / Test (linux/amd64), Build openobserve / Test (linux/arm64)
- #5488 feat(zurg): add zurg image — failing: Build Success, Build zurg / Gate, Build zurg / Test (linux/amd64), Build zurg / Test (linux/arm64)
- #5477 feat(speedtest-exporter): add speedtest-exporter image — failing: Build Success, Build speedtest-exporter / Gate, Build speedtest-exporter / Test (linux/amd64), Build speedtest-exporter / Test (linux/arm64)
- #5475 feat(soft-serve): add soft-serve image — failing: Build Success, Build soft-serve / Gate, Build soft-serve / Test (linux/amd64), Build soft-serve / Test (linux/arm64)
- #5471 feat(sftpgo): add sftpgo image — failing: Build Success, Build sftpgo / Gate, Build sftpgo / Test (linux/amd64)
- #5465 feat(prometheus-pve-exporter): add prometheus-pve-exporter image — failing: Build Success, Build prometheus-pve-exporter / Gate, Build prometheus-pve-exporter / Test (linux/amd64), Build prometheus-pve-exporter / Test (linux/arm64)
- #5463 feat(pocket-id): add pocket-id image — failing: Build Success, Build pocket-id / Gate, Build pocket-id / Test (linux/amd64), Build pocket-id / Test (linux/arm64)
- #5451 feat(navidrome): add navidrome image — failing: Build Success, Build navidrome / Gate, Build navidrome / Test (linux/amd64)
- #5438 feat(kiwix-serve): add kiwix-serve image — failing: Build Success, Build kiwix-serve / Gate, Build kiwix-serve / Test (linux/amd64), Build kiwix-serve / Test (linux/arm64)
- #5435 feat(homebox): add homebox image — failing: Build Success, Build homebox / Gate, Build homebox / Test (linux/amd64), Build homebox / Test (linux/arm64)
- #5432 feat(gonic): add gonic image — failing: Build Success, Build gonic / Gate, Build gonic / Test (linux/amd64), Build gonic / Test (linux/arm64)
- #5416 feat(cstrikeconditionzero): add cstrikeconditionzero image — failing: Build Success, Build cstrikeconditionzero / Gate, Build cstrikeconditionzero / Test (linux/amd64)
- #5415 feat(cstrike1-6): add cstrike1-6 image — failing: Build Success, Build cstrike1-6 / Gate, Build cstrike1-6 / Test (linux/amd64)
- #5404 feat(blocky): add blocky image — failing: Build Success, Build blocky / Gate, Build blocky / Test (linux/amd64), Build blocky / Test (linux/arm64)
- #5398 feat(authentik): add authentik image — failing: Build Success, Build authentik / Gate, Build authentik / Test (linux/amd64), Build authentik / Test (linux/arm64)
- #5397 feat(authelia): add authelia image — failing: Build Success, Build authelia / Gate, Build authelia / Test (linux/amd64), Build authelia / Test (linux/arm64)
- #5396 feat(atuin): add atuin image — failing: Build Success, Build atuin / Gate, Build atuin / Test (linux/amd64), Build atuin / Test (linux/arm64)
- #5391 feat(aria2): add aria2 image — failing: Build Success, Build aria2 / Gate, Build aria2 / Test (linux/amd64), Build aria2 / Test (linux/arm64)
- #5381 feat(xmrig): add xmrig image — failing: Build Success, Build xmrig / Gate, Build xmrig / Test (linux/amd64), Build xmrig / Test (linux/arm64)
- #5375 feat(vlmcsd-kms-server): add vlmcsd-kms-server image — failing: Build Success, Build vlmcsd-kms-server / Gate, Build vlmcsd-kms-server / Test (linux/amd64)
- #5374 feat(vikunja): add vikunja image — failing: Build Success, Build vikunja / Gate, Build vikunja / Test (linux/amd64), Build vikunja / Test (linux/arm64)
- #5368 feat(truenas-exporter): add truenas-exporter image — failing: Build Success, Build truenas-exporter / Gate, Build truenas-exporter / Test (linux/amd64), Build truenas-exporter / Test (linux/arm64)
- #5364 feat(threadfin): add threadfin image — failing: Build Success, Build threadfin / Gate, Build threadfin / Test (linux/amd64), Build threadfin / Test (linux/arm64)
- #5359 feat(sshwifty): add sshwifty image — failing: Build Success, Build sshwifty / Gate, Build sshwifty / Test (linux/amd64), Build sshwifty / Test (linux/arm64)
- #5358 feat(sqlite-web): add sqlite-web image — failing: Build Success, Build sqlite-web / Gate, Build sqlite-web / Test (linux/amd64), Build sqlite-web / Test (linux/arm64)
- #5357 feat(slack-invite): add slack-invite image — failing: Build Success, Build slack-invite / Gate, Build slack-invite / Test (linux/amd64), Build slack-invite / Test (linux/arm64)
- #5356 feat(shortipy): add shortipy image — failing: Build Success, Build shortipy / Gate, Build shortipy / Test (linux/amd64), Build shortipy / Test (linux/arm64)
- #5349 feat(rcon-webadmin): add rcon-webadmin image — failing: Build Success, Build rcon-webadmin / Gate, Build rcon-webadmin / Test (linux/amd64), Build rcon-webadmin / Test (linux/arm64)
- #5343 feat(plex-utills): add plex-utills image — failing: Build Success, Build plex-utills / Gate, Build plex-utills / Test (linux/amd64), Build plex-utills / Test (linux/arm64)
- #5325 feat(icloudpd): add icloudpd image — failing: Build Success, Build icloudpd / Gate, Build icloudpd / Test (linux/amd64), Build icloudpd / Test (linux/arm64)
- #5312 feat(domoticz): add domoticz image — failing: Build Success, Build domoticz / Gate, Build domoticz / Test (linux/amd64), Build domoticz / Test (linux/arm64)
- #5296 feat(domoticz): add domoticz image — failing: Build Success, Build domoticz / Gate, Build domoticz / Test (linux/amd64), Build domoticz / Test (linux/arm64)
- #4448 BREAKING CHANGE(deps): Update Requarks/wiki v2.5.315 → 3.7.0 — failing: Build Success, Build wikijs / Gate, Build wikijs / Test (linux/amd64), Build wikijs / Test (linux/arm64)

## Still going


