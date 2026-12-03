# Open PR CI status

Generated 2026-12-01T21:39:45Z from `gh pr list --state open`. Status is based on the check runs and status contexts attached to each PR's head commit. Successful PRs were then checked against their Test job logs and the app's `container-test.yaml`.

| Status | Count |
| --- | --- |
| merged | 187 |
| success - Issue | 35 |
| success - Verified | 6 |
| success - Weak | 22 |
| closed (duplicate) | 4 |
| closed (not merged) | 1 |
| retry | 91 |
| failed - build | 0 |
| failed - lint | 0 |
| failed - plan | 0 |
| failed - transient | 0 |
| success - pending log review | 0 |
| failed - run | 219 |
| failed - test | 86 |
| failed - unclear | 0 |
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
| #5315 | filebrowser | Verified | Live GET /health returns 200 on both arches; randomly generated admin password printed in the ephemeral CI log (not a real secret, flagged). |
| #5369 | tvhproxy | Verified | Live GET /discover.json returns 200 on amd64 and arm64; tvheadend tuner path not tested (config says narrowed). |
| #5401 | backrest | Verified | Live GET / returns 200 and TCP 9898 is open on both arches; app warns bundled restic 0.20.0 is newer than tested 0.19.1 (not asserted). |
| #5476 | solidping | Verified | Live GET /api/mgmt/health returns 200; flag: generated first-login admin password is printed to the public CI log (throwaway instance). |
| #5483 | timetagger | Verified | GET / on 8080 returns 200 on both arches; the UNVERIFIED comment on the response is stale. |
| #5487 | whoogle | Verified | GET /healthz on 5000 returns 200 on both arches. |
| #5500 | ciao | Verified | GET / on 3000 returns 200 with Puma listening on both arches. |
| #5502 | cloudreve | Verified | GET / on 5212 returns 200 on both arches. |
| #5538 | libreddit | Verified | HTTP 200 on /settings plus port and file checks pass on amd64 and arm64; the config notes content is not loaded. |
| #5561 | tika | Verified | GET /tika returns 200 on amd64 and arm64; the UNVERIFIED comment in the config is stale and the run confirms it. |
| #5571 | portainer | Verified | GET /api/status returns 200 on both arches; the app warns that this endpoint is deprecated, and the setup token printed to the CI log belongs to an ephemeral container (flagged, not exposed). |
| #5583 | rsshub | Verified | GET / returns 200 on both arches; the UNVERIFIED comment is stale. |
| #5598 | teedy | Verified | GET / returns 200 without PostgreSQL on both arches, with no app errors logged. |
| #5605 | unmanic | Verified | GET / returns 200 on both arches; the UNVERIFIED comment is stale. |
| #5610 | wifi-card | Verified | GET / returns 200 from nginx serving index.html on both arches; static page check. |
| #5612 | yacy | Verified | GET / returns 200 on 8090 on both arches; the seed-list fetch failures in the log are CI network errors, not an app defect. |
| #5614 | z80pack | Verified | GET / returns 200 on port 4200 on both arches, plus file checks. |
| #5618 | embystat | Verified | GET / returns 200 on port 6555 on both arches; the XML key-encryptor warning is benign. |
| #5622 | nano-wallet | Verified | GET / returns 200 on both arches; static UI check, no app errors. |
| #5635 | bytestash | Verified | GET / returns 200 on port 5000 on both arches; the generated JWT secret is stored on disk, not printed. |
| #5637 | comet | Verified | GET / returns 200 on port 8000 on both arches; the randomly generated admin password printed to the CI log is for an ephemeral container (flagged, not exposed). |
| #5644 | docker-hub-rss | Verified | HTTP /info 200 on the app; stale UNVERIFIED comment ignored |
| #5675 | n8n | Verified | GET /healthz returns 200 on both arches with binary and license file checks; no app errors in the log. |
| #5689 | socials | Verified | GET / returns 200 on both arches with file checks; the app logs show it listening. |
| #5692 | static | Verified | HTTP GET / 200 on the static server; stale UNVERIFIED comment ignored |
| #5716 | alist | Verified | HTTP GET / 200 on the real app; placeholder comment is about timeout/config, ignored |
| #5730 | codeproject-ai-server | Verified | GET / expects 200 and passes on both arches; the app logs show the server running with no errors. |
| #5796 | gotenberg | Verified | Live API /health returns 200 on both amd64 and arm64; Gotenberg started and reported its version. |
| #5889 | mkvtoolnix | Verified | HTTP GET / 200 on 5800 plus TCP 5800/5900 and binary file checks passed; X11VNC without a password is an app warning, not a test failure. |
| #5892 | netdata | Verified | HTTP GET /api/v1/info 200 on 19999 passed on both arches; a benign unclaimed-cloud error is logged and ignored. |
| #5905 | rflood | Verified | HTTP GET / 200 confirmed in the app log and the --help runner passed; the runner is help-only, so function is only partly shown. |
| #5914 | shlink | Verified | HTTP GET /rest/health 200 on the app's own health endpoint passed on both arches. |
| #5915 | shoko-server | Verified | HTTP GET /api/v3/Init/Status 200 on 8111 passed; the UNVERIFIED note covers timeoutSeconds only. |
| #5936 | yacreaderlibraryserver | Verified | HTTP GET /v2/version 200 on 8080 passed on both arches. |
| #5273 | arksurvivalevolved | Weak | File presence and arkmanager --version only; tcp 27020 is configured but skipped because the main runner is disabled. |
| #5310 | ddns-route53 | Weak | File presence (including LICENSE), health green and --version output only; no DNS update run. |
| #5326 | import-ics | Weak | Health commands only (python import of caldav/requests and pgrep supercronic); the ICS import job never runs. |
| #5334 | crane | Weak | crane --help output and LICENSE file check only; no registry operation exercised. |
| #5352 | s3backup | Weak | s3cmd --version exit 0 and file presence only; sync needs credentials and is untested. |
| #5394 | arma3exilemod | Weak | ls of /defaults/server.cfg and file checks only; ExileMod and mariadb paths untested, UDP not probed. |
| #5402 | barotrauma | Weak | File presence and ls of /start.sh only; server download and UDP ports not checked. |
| #5406 | chivalry-medievalwarfare | Weak | File presence and ls of /start.sh only; UDP game ports have no probe. |
| #5408 | citadel-forgedwithfire | Weak | File presence and ls of /start.sh only; a runner WARN raises timeoutSeconds 120 to 180. |
| #5410 | conanexiles | Weak | Only file-exists checks and ls /start.sh; no game process or UDP port is checked. |
| #5419 | daysofwar | Weak | Only file-exists checks and ls /start.sh; no game process or UDP port is checked. |
| #5420 | dayz | Weak | Only file-exists checks and ls /start.sh; no game process or UDP port is checked. |
| #5424 | dontstarvetogether | Weak | Only file-exists checks and ls /start.sh; no ports or game process are checked. |
| #5485 | unturned | Weak | Only file checks and test -x on steamcmd; no game port or server process is checked. |
| #5515 | feedcord | Weak | Only dotnet --info runtime string is matched; the app is not run and its 0-configs output is not checked. |
| #5527 | guide2go | Weak | Only guide2go -h usage text is checked; mainRunner is disabled, so no real run. |
| #5528 | hetzner-ddns | Weak | Checks binary presence, bash -n and the missing ZONE_NAME error; no DDNS update path is exercised. |
| #5531 | iyuuplus | Weak | Only TCP 8787 is probed plus file checks; no HTTP request reaches the webman app. |
| #5532 | jelu | Weak | Only a TCP port wait, two file checks and the docker healthcheck run; no HTTP request, so the app's function is not exercised. |
| #5595 | st-reborn-server | Weak | Only file-exists checks and a shebang match on head -n 1 /start.sh pass; the server is never probed over TCP, HTTP or UDP, and the UNVERIFIED path comments remain. |
| #5602 | tubearchivist-redisjson | Weak | Only TCP 6379 open and the redis binaries existing are checked; no PING or redis-cli command is run. |
| #5710 | send | Weak | TCP port 1443 and one file check only; no HTTP or app-level request on either arch. |
| #5724 | bitcoinwalletgui | Weak | ports and files plus bitcoin-cli --version only; app not exercised |
| #5746 | ffmpeg-mkvdts2ac3 | Weak | ffmpeg -version expectedOutput matched, but version-only; directory watcher not exercised |
| #5753 | flextv | Weak | TCP 8080 and file check only; the config notes the HTTP probe was not added. |
| #5755 | freecad-desktop-g3 | Weak | TCP 3000/3001 and file checks only; no application-level request. |
| #5759 | grafana-image-renderer | Weak | TCP 8081 and file checks only; config admits a real render is not tested. |
| #5765 | intel-gpu-plugin | Weak | only -h help output and a file test; help-only runner |
| #5774 | llalon-github-backup | Weak | git --version and an import check; import only |
| #5779 | mixpost | Weak | Logs say "APP_URL and DB_PASSWORD must be set, serving a setup page"; checks are port, binary and file only. |
| #5786 | obs-ndi | Weak | HTTP 200 on KasmVNC desktop is real, but logs say NDI runtime not installed (EULA gated) and NDI output is not exercised. |
| #5792 | opengl-desktop-g3 | Weak | Only TCP 3000/3001 and file checks; no HTTP or app-level request. |
| #5799 | phoronix-test-suite | Weak | php --version asserts PHP; version runner has no output match |
| #5813 | seafile | Weak | TCP 8080 open while logs show "waiting for database mariadb:3306"; no app function is tested. |
| #5819 | spotweb | Weak | Only the install wizard /install.php returns 200 (plus php --version); DB-backed pages not tested. |
| #5829 | trango | Weak | Only TCP 8080/8443 and file checks; the Flask API is never requested. |
| #5843 | chromium | Weak | Only TCP 3000/3001 and file checks; no browser or HTTP request made. |
| #5860 | borg-server | Weak | Only TCP 2222 and file checks; the borg binary is never run. |
| #5875 | handbrake | Weak | --version runner with expectedOutput; version-only, app not exercised (same as other version runners) |
| #5909 | rustdesk | Weak | TCP port-open checks only; stale UNVERIFIED comment ignored |
| #5932 | vintage-story | Weak | Only TCP 42420 listening and start.sh file checks ran; no game-protocol request was made. |
| #5939 | zwavejs2mqtt | Weak | Only TCP 8091 and file checks passed; the app logs that the Z-Wave driver is not initialised, so function is not shown. |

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
| #5461 | plexanisync | Startup traceback (IndexError in check_token_expiry, sync failed) on both arches is ignored; the passing check is only python --version. |
| #5525 | grafana | GET / returns 200, but five level=error provisioning-directory errors at startup on both arches are ignored by the test. |
| #5653 | headlamp | GET / returns 200 on both arches, but headlamp logs a kubeconfig error the test ignores and the probe is still marked UNVERIFIED. |
| #5665 | linkding | GET /health returns 200 on both arches, but the /health check is still marked UNVERIFIED and the startup "Error: Can't drop privilege" line is ignored. |
| #5709 | mongo-express | TCP-only check; logs show MongoServerSelectionError (ENOTFOUND mongodb) that the test ignores, and the HTTP probe is still marked UNVERIFIED. |
| #5763 | hyperion-ng | TCP checks on 19444 and 19400 are marked UNVERIFIED in config; logs also show a libcec.so.6 load error the test ignores. |
| #5795 | outline | The /_health 200 comes from a placeholder server (log: "needs SECRET_KEY... starting placeholder server"), so the real server is never checked. |
| #5863 | dashdot | UNVERIFIED marker on the HTTP / check (it passed with 200), and container logs show app errors (missing speedtest module, os-release ENOENT) the test ignores. |
| #5866 | electrum | UNVERIFIED marker still on the /vnc.html check (it returned 200), and that probe only reaches noVNC, not electrum itself. |
| #5885 | makemkv | Container logs show makemkvcon failing to load libdriveio.so.0, which the test ignores; only HTTP, TCP and file checks ran. |
| #5921 | tandoor-recipes | Django warns the Vite manifest is missing (frontend assets absent), which the test ignores; only /openapi 200 is checked. |
| #5953 | ersatztv | UNVERIFIED marker on the 8409 port and HTTP / check (it returned 200), and migration warnings in the logs are ignored. |
| #5588 | serpbear | GET / on 3000 returns 200, but the app logs repeated "No description found for keyword/domain table" errors that the test ignores. |
| #5767 | ispy-agent-dvr | GET / on 8090 returns 200, but the app logs TURN server "Permission denied" and renice failures that the test ignores. |


## success - Verified

Open PRs whose Test jobs pass and whose checks exercise the app over HTTP or a health command, with no app error in the logs.

| PR | App | Notes |
| --- | --- | --- |
| #5499 | chronos | GET / on 5000 returns 200 (combined HTTP and TCP wait) plus file checks. App logs show only Python SyntaxWarnings. The stale UNVERIFIED comment on / is resolved by the pass. |
| #5566 | photo-stream | GET / on 8080 returns 200 and serves the static site. Only cp warnings in the log. |
| #5777 | mediagoblin | GET / on 6543 returns 200 with SQLite and no database. ADMIN_PASSWORD path not covered (run uses a generated password). |
| #5772 | lanraragi | GET / on 3000 returns 200 and valkey-cli ping returns PONG. Redis overcommit warning is benign. |
| #5640 | convos | GET / on 3000 returns 200 plus file checks. No app errors logged. |
| #5556 | notarius | GET / on 8080 returns 200 plus file checks. The UNVERIFIED status comment is resolved by the pass. |


## success - Weak

Open PRs whose Test jobs pass, but whose checks only show a port, a file, an import, a version or a guard exit code.

| PR | App | Notes |
| --- | --- | --- |
| #5341 | plex-auto-languages | TCP 9880 plus Python import and file checks. Main runner gets dummy Plex values; the app is never queried. |
| #5347 | radarrsync | requests import and file check only. Sync needs two external Radarr servers. |
| #5372 | venstar2mqtt | node require of homeautomation-js-lib and file checks. No port; MQTT and thermostat path untested. |
| #5440 | lastoasis | start.sh GAME_ID guard exit code only. SteamCMD and the server are not run. |
| #5460 | pavlovvr | shebang read of start.sh and file checks only. No server started; timeout is a placeholder. |
| #5388 | americasarmy-pg | test -x on steamcmd and file checks only. UDP game ports not probed. |
| #5436 | hurtworld | shebang read of start.sh and file checks only. UDP ports 12871 and 12881 not probed. |
| #5437 | insurgencysandstorm | ls of steamcmd-init and file checks only. No ports or server process. |
| #5453 | necesse | shebang read of start.sh and file checks only. UDP 14159 not probed. |
| #5459 | palworld | ls of file paths only. No ports or server process checked. |
| #5464 | postscriptum | ls of file paths only. UDP ports 10027 and 10037 not probed; server not started. |
| #5469 | rust | ls of file paths only. UDP 28015 not probed; server not started. |
| #5479 | stationeers | ls of file paths only. UDP server not started; no network download in the suite. |
| #5814 | ser2sock | TCP 10000 open in demo mode only. No protocol request. |
| #5810 | rmlint | rmlint --version and file checks only. No scan run. |
| #5780 | nextpvr | TCP 8866 open plus dotnet runtime list and ffmpeg test. No HTTP request; UDP 16891 not probed. |
| #5778 | misskey | TCP 3000 open plus file, node --version and ffmpeg checks. Needs postgresql and valkey, which the suite does not run. |
| #5758 | ghostfolio | mainRunner disabled, so the configured tcp 3333 probe is skipped. Only file and node checks run. |
| #5853 | affine | mainRunner disabled, so the configured tcp 3010 probe is skipped. Only node --version and file checks run. |
| #5776 | mediaelch | TCP 3000 and 3001 open plus test -x on kasmvnc-start.sh. No HTTP or VNC request. |
| #5457 | onlinecheckyourserver | start.sh PING_INTERVAL guard exit code only. No ping is run and no port is probed. |
| #5449 | mordhau | start.sh STEAM_INSTALL_DIR guard exit code only. No server download or UDP probe. |

## retry

Fixes for the former failed - build, failed - lint and failed - plan PRs were committed and pushed on 2026-12-03 and are not re-checked here. #5466 stays because no Pull Request workflow jobs have run on its head.

| PR | App | Result | Notes |
| --- | --- | --- | --- |
| #5466 | feat(pvk-ii): add pvk-ii image | retry | Only GitGuardian ran on the head (2026-12-03). No Pull Request workflow jobs have run, so the PR stays here. Rerun needed. |
| #5925 | tdarr-node | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5912 | sd-webui | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5886 | mediainfo | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5882 | krusader | retry (build) | Push denied (ghcr.io write_package), not code. Merged main only; rerun after package permission is granted. |
| #5857 | avidemux | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5797 | papermerge | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5794 | openwebrxplus | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5700 | urban-terror | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5699 | twtxt | retry (build) | Switched source to successor git.mills.io/yarnsocial/yarn 0.16.0 (binary yarnd). Changes what the image runs; review. |
| #5686 | shorturl | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5573 | promcord | retry (build) | Pinned commit, JDA 4.2.0_249 from m2.dv8tion.net. Merged remote branch changes before pushing. |
| #5517 | filestash | retry (build) | Push denied (ghcr.io write_package) on amd64, not code. Merged main only; rerun after package permission is granted. |
| #5427 | fossil | retry (build) | Push denied (ghcr.io write_package) on amd64, not code. Merged main only; rerun after package permission is granted. |
| #5383 | nntp2nntp | retry (build) | Source ported to Python 3 (apps/nntp2nntp/scripts/nntp2nntp.py); nntppost not shipped. Untested. |
| #5888 | mkvcleaver | retry (build) | Download blocked (403): binary now copied from the jlesage/mkvcleaver image pinned by digest. Untested. |
| #5321 | guacd | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5498 | cadquery-server | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5504 | crypto-exchanges-gateway | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5523 | go-playground | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5540 | livestreamdvr | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5548 | mininote | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5555 | nitter | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5560 | owi2plex | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5564 | peppermint | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5572 | pretend-youre-xyzzy | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5581 | remotely | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5582 | rss-to-telegram | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5586 | seedsync | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5599 | tileserver-gl | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5643 | dashy | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5645 | double-take | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5674 | muse | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5679 | pocketmine-mp | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5684 | rss-bridge | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5697 | tracks | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5717 | anonaddy | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5733 | damselfly | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5744 | farmos | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5804 | post-recording | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5832 | weblate | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5838 | zilean | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5873 | gpodder | retry (build) | Push denied (ghcr.io write_package) on arm64, not code. Removed the license copy; rerun after package permission is granted. |
| #5884 | linkwarden | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5896 | paperless-ngx | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5833 | website-shot | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5821 | standardnotes-web | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5820 | stackedit | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5607 | vertex | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5537 | lama-cleaner | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5520 | fotosho | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5519 | flowise | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5496 | breitbandmessung-de | retry (build) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5951 | minecraft-proxy | retry (lint) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5727 | cannery | retry (lint) | Elixir 1.20.5 builder image pinned; baseline entry port-no-probe:cannery:4000 added (needs PostgreSQL). |
| #5723 | baserow | retry (lint) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5714 | volsync | retry (lint) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5672 | minecraft-bedrock | retry (lint) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5634 | bookorbit | retry (lint) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5633 | booklore | retry (lint) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5441 | left4dead | retry (lint) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5434 | halflife2deathmatch | retry (lint) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5414 | cssource | retry (lint) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5413 | csgo | retry (lint) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5412 | cs2 | retry (lint) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5389 | amule | retry (lint) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5308 | arksurvivalevolved | retry (lint) | Merged main; app files identical to main. Lint passes. |
| #5802 | piaware | retry (lint) | Fix pushed 2026-12-03 from the CI logs. Lint passes locally; not built or run. |
| #5952 | cloud9 | retry (plan) | Plan fixed: new apps/cloud9 built from c9/core commit. First start exits (not diagnosed). Non-commercial licence accepted. |
| #5443 | longvinter | retry (plan) | Plan fixed: added docker-bake.hcl and settings.yaml, real Steam app ID 1639880. Game download untested. |
| #5384 | pixapop | retry (plan) | Plan fixed: new apps/pixapop from the live gladiopeace fork, ported to PHP 8.5. Runtime stage untested. |
| #5742 | fabulinus | retry (plan) | Plan fixed: new apps/fabulinus repackages the upstream tytn/fabulinus image (digest pinned, amd64 only). Untested; closed-source licence accepted. |
| #5741 | ecodms | retry (plan) | Plan fixed: new apps/ecodms packages the vendor .deb with pinned checksums (amd64 only). Server behaviour untested. |
| #5752 | flexo | retry (unclear) | Both arches: logs end at "Executing /start.sh" (exec /usr/bin/flexo) with no app output; healthcheck on 7878 times out, container not exited; cannot tell if flexo serves. Needs a rerun or manual check. |
| #5734 | deepstack | retry (unclear) | Logs show 'DeepStack: Version 2022.01.01' and route list only, no listen/serve line; health wait on 5000 deadline exceeded (6m). Needs a rerun or manual check. |
| #5451 | navidrome | retry (unclear) | Test step never ran: setup-forgetool download curl exit 22; test job failed before container start (arm64 Test passed). Needs a rerun or manual check. |
| #5375 | vlmcsd-kms-server | retry (unclear) | amd64 only: "create container: No such image" at container create, then forgetool nil-pointer panic; infra, no app behaviour. Needs a rerun or manual check. |
| #5849 | mysql-workbench | retry (unclear) | Infra: 'create container: No such image: ghcr.io/trueforge-org/mysql-workbench@sha256...' then testcontainers nil panic; only amd64 log. Needs a rerun or manual check. |
| #5789 | omada-controller | retry (unclear) | Spring Boot banner printed then nothing; both arches health wait deadline exceeded; arm64 shows no app output; unknown if it reached serving. Needs a rerun or manual check. |
| #5726 | bwapp | retry (unclear) | Both arches: log ends at 'Executing /start.sh' with no app output; healthcheck deadline exceeded; cannot tell if apache/php serves. Needs a rerun or manual check. |
| #5630 | aurral | retry (unclear) | Infra: 'create container: No such image: ghcr.io/trueforge-org/aurral@sha256...' then testcontainers nil-pointer panic; only amd64 log, no app logs. Needs a rerun or manual check. |
| #5616 | clarkson | retry (unclear) | "flyway: Unable to load ...jar", "flyway migrate failed ... continuing" (different jar per arch), then silence; cannot tell if app started. Needs a rerun or manual check. |
| #5470 | sdtd | retry (unclear) | Logs end at "Executing /start.sh" with no output; docker healthcheck times out at 2m; no probe evidence of app state. Needs a rerun or manual check. |
| #5428 | garrysmod | retry (unclear) | Log ends at 'Executing /start.sh' with no output; 27015 healthcheck deadline exceeded (16m timeout); amd64 only; no app evidence. Needs a rerun or manual check. |
| #5418 | dayofdefeatsource | retry (unclear) | "No container logs were emitted for startup failure"; docker healthcheck timed out; no app evidence. Needs a rerun or manual check. |
| #5411 | craftopia | retry (unclear) | 'No container logs were emitted for startup failure'; healthcheck deadline exceeded on 8787 (2m timeout); no app evidence. Needs a rerun or manual check. |
| #5387 | alienswarm-reactivedrop | retry (unclear) | Log ends at 'Executing /start.sh' with no output; 27015 healthcheck deadline exceeded (21m timeout); amd64 only; no app evidence. Needs a rerun or manual check. |
| #5386 | alienswarm | retry (unclear) | Logs end at "Executing /start.sh", no steamcmd/game output in 16m window; healthcheck never passes; amd64 only; cannot tell if app runs. Needs a rerun or manual check. |
| #5353 | s3sync | retry (unclear) | amd64 only: "create container: No such image" at container create, then forgetool nil-pointer panic; infra, no app behaviour. Needs a rerun or manual check. |
| #5319 | godaddy-ddns | retry (unclear) | Infra: ghcr.io token fetch '503 Service Unavailable' at create container (5s); app never started; only amd64 log. Needs a rerun or manual check. |
| #5297 | external-ip | retry (unclear) | Only arm64 log, and it is "HTTP 503: 503 Egress is over the account limit" (CI infra); no app behaviour visible. Needs a rerun or manual check. |


## closed (not merged)

| PR | App | Notes |
| --- | --- | --- |
| #5902 | qwantify | Closed 2026-12-02 without merge. No build jobs ran on the head; reason not recorded. |

## failed - build

None. All entries moved to retry on 2026-12-03.

## failed - lint

None. All entries moved to retry on 2026-12-03.

## failed - plan

None. All entries moved to retry on 2026-12-03.

## failed - run

The app does not run: its own container logs show it fails to start or exits, so the test never gets past startup.

- #5955 feat(organizr): add organizr image — failing: Build Success, Build organizr / Gate, Build organizr / Test (linux/amd64), Build organizr / Test (linux/arm64) — run (high): amd64+arm64: "/start.sh: line 8: php-fpm: command not found"; nginx "[emerg] open() /etc/organizr/nginx.conf failed"
- #5954 feat(frigate): add frigate image — failing: Build Success, Build frigate / Gate, Build frigate / Test (linux/amd64), Build frigate / Test (linux/arm64) — run (high): ModuleNotFoundError: No module named 'ruamel' (Traceback); container exited with code 1
- #5950 feat(redmine): add redmine image — failing: Build Success, Build redmine / Gate, Build redmine / Test (linux/amd64), Build redmine / Test (linux/arm64) — run (high): Container exited code 1; Ruby gem loader traceback at startup
- #5946 feat(hexchat): add hexchat image — failing: Build Success, Build hexchat / Gate, Build hexchat / Test (linux/amd64), Build hexchat / Test (linux/arm64) — run (high): linux_amd64 log: "VNC_PASSWORD is not set; refusing to start an unauthenticated desktop" (arm64 same)
- #5945 feat(aistor): add aistor image — failing: Build Success, Build aistor / Gate, Build aistor / Test (linux/amd64), Build aistor / Test (linux/arm64) — run (high): MINIO_ROOT_PASSWORD is not set; refusing to start with no root password
- #5942 feat(webtop): add webtop image — failing: Build Success, Build webtop / Gate, Build webtop / Test (linux/amd64), Build webtop / Test (linux/arm64) — run (high): "webtop: desktop stack not implemented in this draft" then container exited code 1
- #5941 feat(kdenlive): add kdenlive image — failing: Build Success, Build kdenlive / Gate, Build kdenlive / Test (linux/amd64), Build kdenlive / Test (linux/arm64) — run (high): "kdenlive: desktop stack not implemented in this draft" then exit
- #5937 feat(zigbee2mqtt): add zigbee2mqtt image — failing: Build Success, Build zigbee2mqtt / Gate, Build zigbee2mqtt / Test (linux/amd64), Build zigbee2mqtt / Test (linux/arm64) — run (high): z2m: Error: USB adapter discovery error (spawn udevadm ENOENT); Exiting...; container exited with code 1
- #5916 feat(sinusbot): add sinusbot image — failing: Build Success, Build sinusbot / Gate, Build sinusbot / Test (linux/amd64) — run (high): "Could not find TeamSpeak 3 Client ... Sanity checks failed, unable to run."
- #5910 feat(scrutiny): add scrutiny image — failing: Build Success, Build scrutiny / Gate, Build scrutiny / Test (linux/amd64), Build scrutiny / Test (linux/arm64) — run (high): ConfigValidationError: Database parent directory does not exist (/opt/scrutiny/config)
- #5908 feat(rtorrent-rutorrent): add rtorrent-rutorrent image — failing: Build Success, Build rtorrent-rutorrent / Gate, Build rtorrent-rutorrent / Test (linux/amd64), Build rtorrent-rutorrent / Test (linux/arm64) — run (high): nginx "[emerg] mkdir() /var/lib/nginx/uwsgi failed (13: Permission denied)"; container exited
- #5904 feat(rdtclient): add rdtclient image — failing: Build Success, Build rdtclient / Gate, Build rdtclient / Test (linux/amd64), Build rdtclient / Test (linux/arm64) — run (medium): arm64: ".NET SDK not found" (health exit 155); amd64 only "No such image" at container create (infra)
- #5903 feat(rapidphotodownloader): add rapidphotodownloader image — failing: Build Success, Build rapidphotodownloader / Gate, Build rapidphotodownloader / Test (linux/amd64), Build rapidphotodownloader / Test (linux/arm64) — run (high): FileNotFoundError: /config/.local/share/rapid-photo-downloader; container exited with code 139
- #5895 feat(obsidian): add obsidian image — failing: Build Success, Build obsidian / Gate, Build obsidian / Test (linux/amd64) — run (high): obsidian: error while loading shared libraries: libatk-1.0.so.0; exited code 127
- #5878 feat(homebridge): add homebridge image — failing: Build Success, Build homebridge / Gate, Build homebridge / Test (linux/amd64), Build homebridge / Test (linux/arm64) — run (high): "/start.sh: line 9: exec: homebridge: not found"
- #5872 feat(generic-device-plugin): add generic-device-plugin image — failing: Build Success, Build generic-device-plugin / Gate, Build generic-device-plugin / Test (linux/amd64), Build generic-device-plugin / Test (linux/arm64) — run (high): Execution failed: at least one device must be specified
- #5871 feat(fluttercoin-wallet): add fluttercoin-wallet image — failing: Build Success, Build fluttercoin-wallet / Gate, Build fluttercoin-wallet / Test (linux/amd64) — run (medium): FlutterCoin shuts down ("FlutterCoin exited") after peer/UPnP network errors; process stopped on its own
- #5870 feat(flashpaper): add flashpaper image — failing: Build Success, Build flashpaper / Gate, Build flashpaper / Test (linux/amd64), Build flashpaper / Test (linux/arm64) — run (high): "/start.sh: line 11: php-fpm: command not found"
- #5869 feat(flaresolverr): add flaresolverr image — failing: Build Success, Build flaresolverr / Gate, Build flaresolverr / Test (linux/amd64), Build flaresolverr / Test (linux/arm64) — run (high): Command '/bin/chromium-browser' requires the chromium snap to be installed; Chrome / Chromium version not detected
- #5868 feat(firefox-syncserver): add firefox-syncserver image — failing: Build Success, Build firefox-syncserver / Gate, Build firefox-syncserver / Test (linux/amd64), Build firefox-syncserver / Test (linux/arm64) — run (high): Worker failed to boot; Master shutting down; container exited with code 3
- #5859 feat(birdnet-go): add birdnet-go image — failing: Build Success, Build birdnet-go / Gate, Build birdnet-go / Test (linux/amd64), Build birdnet-go / Test (linux/arm64) — run (high): "/start.sh: line 12: /app/birdnet-go/birdnet-go: No such file or directory"
- #5848 feat(firefox): add firefox image — failing: Build Success, Build firefox / Gate, Build firefox / Test (linux/amd64), Build firefox / Test (linux/arm64) — run (high): firefox: neither DISPLAY nor WAYLAND_DISPLAY is set; a display layer is required
- #5847 feat(filezilla): add filezilla image — failing: Build Success, Build filezilla / Gate, Build filezilla / Test (linux/amd64), Build filezilla / Test (linux/arm64) — run (high): "Error: Unable to initialize GTK+, is DISPLAY set properly?"; container exited code 255
- #5837 feat(zerotier): add zerotier image — failing: Build Success, Build zerotier / Gate, Build zerotier / Test (linux/amd64), Build zerotier / Test (linux/arm64) — run (high): "Error: invalid ZeroTier network id: /start.sh"; container exits
- #5836 feat(xware): add xware image — failing: Build Success, Build xware / Gate, Build xware / Test (linux/amd64) — run (high): /start.sh: line 16: ./portal: Permission denied (repeated); health wait context deadline exceeded
- #5826 feat(teslamate): add teslamate image — failing: Build Success, Build teslamate / Gate, Build teslamate / Test (linux/amd64), Build teslamate / Test (linux/arm64) — run (high): System.EnvError: could not fetch environment variable DATABASE_USER; Runtime terminating during boot
- #5783 feat(nocodb): add nocodb image — failing: Build Success, Build nocodb / Gate, Build nocodb / Test (linux/amd64), Build nocodb / Test (linux/arm64) — run (high): Error: EACCES: permission denied, mkdir '/tmp/home/.cache/pkg/...'; Node.js exits; container exited with code 1
- #5781 feat(nexus-oss): add nexus-oss image — failing: Build Success, Build nexus-oss / Gate, Build nexus-oss / Test (linux/amd64), Build nexus-oss / Test (linux/arm64) — run (high): Error: The unlock option must precede LogFile; Could not create the Java Virtual Machine; exited code 1
- #5769 feat(kodi-headless): add kodi-headless image — failing: Build Success, Build kodi-headless / Gate, Build kodi-headless / Test (linux/amd64), Build kodi-headless / Test (linux/arm64) — run (high): /start.sh: line 31: exec: kodi: not found
- #5750 feat(fireshare): add fireshare image — failing: Build Success, Build fireshare / Gate, Build fireshare / Test (linux/amd64), Build fireshare / Test (linux/arm64) — run (high): KeyError: 'video' (Traceback); container exited with code 1
- #5749 feat(fireflyiii): add fireflyiii image — failing: Build Success, Build fireflyiii / Gate, Build fireflyiii / Test (linux/amd64), Build fireflyiii / Test (linux/arm64) — run (high): Laravel artisan exception stack trace; container exited with code 1
- #5737 feat(dockovpn): add dockovpn image — failing: Build Success, Build dockovpn / Gate, Build dockovpn / Test (linux/amd64), Build dockovpn / Test (linux/arm64) — run (high): ERROR: /dev/net/tun is missing; start the container with --device /dev/net/tun
- #5731 feat(collabora): add collabora image — failing: Build Success, Build collabora / Gate, Build collabora / Test (linux/amd64), Build collabora / Test (linux/arm64) — run (high): "cp: cannot open '/etc/coolwsd/coolwsd.xml' for reading: Permission denied"; container exited code 1
- #5728 feat(channels-dvr): add channels-dvr image — failing: Build Success, Build channels-dvr / Gate, Build channels-dvr / Test (linux/amd64), Build channels-dvr / Test (linux/arm64) — run (high): bolt.Open(): openfile error: open settings.db: permission denied; container exited with code 1
- #5719 feat(auto-yt-dl): add auto-yt-dl image — failing: Build Success, Build auto-yt-dl / Gate, Build auto-yt-dl / Test (linux/amd64), Build auto-yt-dl / Test (linux/arm64) — run (high): "Traceback ... /app/pytubDef/__init__.py ... io.UnsupportedOperation: not readable" (app exits)
- #5718 feat(aurora-files): add aurora-files image — failing: Build Success, Build aurora-files / Gate, Build aurora-files / Test (linux/amd64), Build aurora-files / Test (linux/arm64) — run (high): [emerg] open() /tmp/nginx/fastcgi_params failed (No such file or directory) in nginx.conf:41
- #5712 feat(csi-addons-controller): add csi-addons-controller image — failing: Build Success, Build csi-addons-controller / Gate, Build csi-addons-controller / Test (linux/amd64), Build csi-addons-controller / Test (linux/arm64) — run (high): controller-runtime GetConfigOrDie stack in main.main (no kube config); container exited code 1
- #5711 feat(snapshot-controller): add snapshot-controller image — failing: Build Success, Build snapshot-controller / Gate, Build snapshot-controller / Test (linux/amd64), Build snapshot-controller / Test (linux/arm64) — run (high): "unable to load in-cluster configuration, KUBERNETES_SERVICE_HOST ... must be defined"; exits
- #5696 feat(tracearr): add tracearr image — failing: Build Success, Build tracearr / Gate, Build tracearr / Test (linux/amd64), Build tracearr / Test (linux/arm64) — run (high): Node.js ESM module error stack trace; Node.js exits; container exited with code 1
- #5687 feat(sia-daemon): add sia-daemon image — failing: Build Success, Build sia-daemon / Gate, Build sia-daemon / Test (linux/amd64), Build sia-daemon / Test (linux/arm64) — run (high): failed to parse input parameter; ...you must pass --disable-api-security to bind Siad to a non-localhost address
- #5678 feat(pingvin-share): add pingvin-share image — failing: Build Success, Build pingvin-share / Gate, Build pingvin-share / Test (linux/amd64), Build pingvin-share / Test (linux/arm64) — run (high): TypeError: Cannot read properties of undefined (reading 'prototype') in buffer-equal-constant-time; Node.js exits
- #5652 feat(hasty-paste): add hasty-paste image — failing: Build Success, Build hasty-paste / Gate, Build hasty-paste / Test (linux/amd64), Build hasty-paste / Test (linux/arm64) — run (high): "panic: env: PUBLIC_URL and AUTH_TOKEN_SECRET should not be empty" then "container exited with code 2"
- #5650 feat(golinks): add golinks image — failing: Build Success, Build golinks / Gate, Build golinks / Test (linux/amd64), Build golinks / Test (linux/arm64) — run (high): flag provided but not defined: -baseURL; app prints usage and exits
- #5647 feat(fivem): add fivem image — failing: Build Success, Build fivem / Gate, Build fivem / Test (linux/amd64) — run (high): "fivem: runtime not found in /config/server (run.sh missing); runtime download is not implemented yet"
- #5638 feat(commento-plusplus): add commento-plusplus image — failing: Build Success, Build commento-plusplus / Gate, Build commento-plusplus / Test (linux/amd64), Build commento-plusplus / Test (linux/arm64) — run (high): "fatal error: Missing config environment variable" (missing COMMENTO_ORIGIN) on both arches
- #5629 feat(audiobookshelf): add audiobookshelf image — failing: Build Success, Build audiobookshelf / Gate, Build audiobookshelf / Test (linux/amd64), Build audiobookshelf / Test (linux/arm64) — run (high): Node.js crash requiring node_modules/jwa; container exited with code 1
- #5628 feat(apt-cacher-ng): add apt-cacher-ng image — failing: Build Success, Build apt-cacher-ng / Gate, Build apt-cacher-ng / Test (linux/amd64), Build apt-cacher-ng / Test (linux/arm64) — run (high): "Error opening file /etc/apt-cacher-ng/security.conf (Permission denied), terminating."
- #5625 feat(quassel-web): add quassel-web image — failing: Build Success, Build quassel-web / Gate, Build quassel-web / Test (linux/amd64), Build quassel-web / Test (linux/arm64) — run (high): quassel-web: SyntaxError: Unexpected identifier 'assert'; Node.js exits
- #5617 feat(dillinger): add dillinger image — failing: Build Success, Build dillinger / Gate, Build dillinger / Test (linux/amd64), Build dillinger / Test (linux/arm64) — run (high): "TypeError: Cannot read properties of undefined (reading 'prototype')" then Node crash; container exited code 1
- #5596 feat(strapi): add strapi image — failing: Build Success, Build strapi / Gate, Build strapi / Test (linux/amd64), Build strapi / Test (linux/arm64) — run (high): node: error while loading shared libraries: libatomic.so.1; exited code 127
- #5592 feat(simply-shorten): add simply-shorten image — failing: Build Success, Build simply-shorten / Gate, Build simply-shorten / Test (linux/amd64), Build simply-shorten / Test (linux/arm64) — run (high): "no main manifest attribute, in /app/application.jar" (container exited with code 1)
- #5587 feat(semaphore): add semaphore image — failing: Build Success, Build semaphore / Gate, Build semaphore / Test (linux/amd64), Build semaphore / Test (linux/arm64) — run (high): Cannot Find configuration! Use --config parameter to point to a JSON or YAML file
- #5565 feat(pgadmin): add pgadmin image — failing: Build Success, Build pgadmin / Gate, Build pgadmin / Test (linux/amd64), Build pgadmin / Test (linux/arm64) — run (high): Error: gunicorn_config.py doesn't exist; container exited with code 1
- #5559 feat(openra): add openra image — failing: Build Success, Build openra / Gate, Build openra / Test (linux/amd64) — run (high): "/start.sh: line 10: /app/openra/launch-dedicated.sh: No such file or directory" (exit 127)
- #5552 feat(mymediaforalexa): add mymediaforalexa image — failing: Build Success, Build mymediaforalexa / Gate, Build mymediaforalexa / Test (linux/amd64), Build mymediaforalexa / Test (linux/arm64) — run (high): /start.sh: line 8: /app/mymediaforalexa/mymedia: No such file or directory
- #5535 feat(kapowarr): add kapowarr image — failing: Build Success, Build kapowarr / Gate, Build kapowarr / Test (linux/amd64), Build kapowarr / Test (linux/arm64) — run (high): ImportError: cannot import name '_MISSING_TYPE' from 'dataclasses' (Traceback); container exited with code 1
- #5511 feat(emby-sync): add emby-sync image — failing: Build Success, Build emby-sync / Gate, Build emby-sync / Test (linux/amd64), Build emby-sync / Test (linux/arm64) — run (high): "Usage: flask ... Error: No such command 'db'." (container exited with code 2)
- #5506 feat(cryptpad): add cryptpad image — failing: Build Success, Build cryptpad / Gate, Build cryptpad / Test (linux/amd64), Build cryptpad / Test (linux/arm64) — run (medium): cryptpad: Error at core.js:1266; TERMINATING; Child process stopped due to error
- #5495 feat(blog): add blog image — failing: Build Success, Build blog / Gate, Build blog / Test (linux/amd64), Build blog / Test (linux/arm64) — run (high): nginx "[emerg] open() /tmp/fastcgi_params failed ... in /tmp/nginx.conf:49"
- #5491 feat(adguard-home): add adguard-home image — failing: Build Success, Build adguard-home / Gate, Build adguard-home / Test (linux/amd64), Build adguard-home / Test (linux/arm64) — run (high): "[error] this is the first launch of adguard home; you must run it as administrator."; container exited with code 1
- #5489 feat(openobserve): add openobserve image — failing: Build Success, Build openobserve / Gate, Build openobserve / Test (linux/amd64), Build openobserve / Test (linux/arm64) — run (high): Panic: ZO_ROOT_USER_EMAIL/PASSWORD not set; Error: backend job init failed; exited code 1
- #5488 feat(zurg): add zurg image — failing: Build Success, Build zurg / Gate, Build zurg / Test (linux/amd64), Build zurg / Test (linux/arm64) — run (high): "Update /config/config.yml with your Real-Debrid token, then rerun zurg." then container exited with code 0
- #5477 feat(speedtest-exporter): add speedtest-exporter image — failing: Build Success, Build speedtest-exporter / Gate, Build speedtest-exporter / Test (linux/amd64), Build speedtest-exporter / Test (linux/arm64) — run (high): AttributeError: module 'pkgutil' has no attribute 'get_loader' (Flask traceback at startup)
- #5471 feat(sftpgo): add sftpgo image — failing: Build Success, Build sftpgo / Gate, Build sftpgo / Test (linux/amd64) — run (medium): amd64 only: after "Executing /start.sh" no app output; health wait "container exited with code 0"
- #5465 feat(prometheus-pve-exporter): add prometheus-pve-exporter image — failing: Build Success, Build prometheus-pve-exporter / Gate, Build prometheus-pve-exporter / Test (linux/amd64), Build prometheus-pve-exporter / Test (linux/arm64) — run (high): pve_exporter: error: unrecognized arguments: /start.sh; container exited with code 2
- #5463 feat(pocket-id): add pocket-id image — failing: Build Success, Build pocket-id / Gate, Build pocket-id / Test (linux/amd64), Build pocket-id / Test (linux/arm64) — run (high): config error: ENCRYPTION_KEY must be at least 16 bytes long; exited code 1
- #5438 feat(kiwix-serve): add kiwix-serve image — failing: Build Success, Build kiwix-serve / Gate, Build kiwix-serve / Test (linux/amd64), Build kiwix-serve / Test (linux/arm64) — run (high): No .zim file in /config. Place one there or set DOWNLOAD, then restart.
- #5435 feat(homebox): add homebox image — failing: Build Success, Build homebox / Gate, Build homebox / Test (linux/amd64), Build homebox / Test (linux/arm64) — run (high): "panic: auth.api_key_pepper must be set to at least 32 bytes"
- #5432 feat(gonic): add gonic image — failing: Build Success, Build gonic / Gate, Build gonic / Test (linux/amd64), Build gonic / Test (linux/arm64) — run (high): "checking music dir /music: path does not exist, please provide one"
- #5416 feat(cstrikeconditionzero): add cstrikeconditionzero image — failing: Build Success, Build cstrikeconditionzero / Gate, Build cstrikeconditionzero / Test (linux/amd64) — run (high): "Fatal Error: Steamcmd needs to be online to update."; container exited with code 254
- #5415 feat(cstrike1-6): add cstrike1-6 image — failing: Build Success, Build cstrike1-6 / Gate, Build cstrike1-6 / Test (linux/amd64) — run (high): steamcmd Fatal Error needs online; Error: SteamCMD failed to install app 90; exited code 1
- #5404 feat(blocky): add blocky image — failing: Build Success, Build blocky / Gate, Build blocky / Test (linux/amd64), Build blocky / Test (linux/arm64) — run (high): "failed to unmarshal config from /config/config.yml ... field cachePath not found in type config.Config"
- #5398 feat(authentik): add authentik image — failing: Build Success, Build authentik / Gate, Build authentik / Test (linux/amd64), Build authentik / Test (linux/arm64) — run (high): Error: environment variable AUTHENTIK_HOST not set; usage printed
- #5397 feat(authelia): add authelia image — failing: Build Success, Build authelia / Gate, Build authelia / Test (linux/amd64), Build authelia / Test (linux/arm64) — run (high): "/start.sh: line 34: /app/authelia/authelia: cannot execute: required file not found"; exit 127
- #5396 feat(atuin): add atuin image — failing: Build Success, Build atuin / Gate, Build atuin / Test (linux/amd64), Build atuin / Test (linux/arm64) — run (high): "Error: ATUIN_DB_URI is required (PostgreSQL connection URL)." both arches
- #5391 feat(aria2): add aria2 image — failing: Build Success, Build aria2 / Gate, Build aria2 / Test (linux/amd64), Build aria2 / Test (linux/arm64) — run (medium): "IPv6 RPC: failed to bind TCP port 6800" then "Exception: [SocketCore.cc:312] ... Failed to bind a socket" as last app line (arm64 same)
- #5374 feat(vikunja): add vikunja image — failing: Build Success, Build vikunja / Gate, Build vikunja / Test (linux/amd64), Build vikunja / Test (linux/arm64) — run (high): level=ERROR msg="service.publicurl is required when cors.enable is true"
- #5343 feat(plex-utills): add plex-utills image — failing: Build Success, Build plex-utills / Gate, Build plex-utills / Test (linux/amd64), Build plex-utills / Test (linux/arm64) — run (high): gunicorn worker: "AttributeError: 'Plex_utills' object has no attribute 'before_first_request'"; "Worker failed to boot"
- #5949 feat(pinry): add pinry image — failing: Build pinry / Test (linux/amd64), Build pinry / Test (linux/arm64), Build pinry / Gate — run (high): "AttributeError: module 'pkgutil' has no attribute 'find_loader'" (container exited with code 1)
- #5947 feat(invidious): add invidious image — failing: Build invidious / Test (linux/amd64), Build invidious / Test (linux/arm64), Build invidious / Gate — run (high): Config: Failed to load configuration file: 'config/config.yml': No such file or directory
- #5940 feat(blender): add blender image — failing: Build blender / Test (linux/amd64), Build blender / Test (linux/arm64), Build blender / Gate — run (medium): amd64: "libXfixes.so.3: cannot open shared object file" and health "exited with code 127"; arm64 inconclusive
- #5938 feat(ztcuui-aio): add ztcuui-aio image — failing: Build ztcuui-aio / Test (linux/amd64), Build ztcuui-aio / Test (linux/arm64), Build ztcuui-aio / Gate — run (high): "zerotier-one: must be run as root (uid 0)"; container exited with code 1
- #5933 feat(wallos): add wallos image — failing: Build wallos / Test (linux/amd64), Build wallos / Test (linux/arm64), Build wallos / Gate — run (high): Could not open input file /app/wallos/db/createdatabase.php; container exited code 1
- #5931 feat(valheim): add valheim image — failing: Build valheim / Test (linux/amd64), Build valheim / Gate — run (medium): "Steamcmd needs to be online to update" then "Illegal termination of worker thread"; exit 254, server never starts
- #5930 feat(v-rising): add v-rising image — failing: Build v-rising / Test (linux/amd64), Build v-rising / Gate — run (medium): Fatal Error: Steamcmd needs to be online to update; threadtools.cpp Assertion Failed; server never starts
- #5929 feat(tubesync): add tubesync image — failing: Build tubesync / Test (linux/amd64), Build tubesync / Test (linux/arm64), Build tubesync / Gate — run (high): "can't open file '/app/tubesync/manage.py': No such file or directory"; container exited code 2
- #5928 feat(tsmuxer): add tsmuxer image — failing: Build tsmuxer / Test (linux/amd64), Build tsmuxer / Gate — run (high): "/start.sh: line 30: /app/tsmuxer/tsMuxerGUI: No such file or directory"
- #5926 feat(theforest): add theforest image — failing: Build theforest / Test (linux/amd64), Build theforest / Gate — run (high): "Fatal Error: Steamcmd needs to be online to update."; container exited with code 254
- #5924 feat(tdarr): add tdarr image — failing: Build tdarr / Test (linux/amd64), Build tdarr / Test (linux/arm64), Build tdarr / Gate — run (medium): Tdarr_Node ECONNREFUSED to server; Received signal terminated; container exited with code 0
- #5920 feat(streammaster): add streammaster image — failing: Build streammaster / Test (linux/amd64), Build streammaster / Test (linux/arm64), Build streammaster / Gate — run (high): StreamMaster Program.cs:266 exception in EnsureDefaultData/MigrateAsync (Npgsql) at startup
- #5913 feat(shaarli): add shaarli image — failing: Build shaarli / Test (linux/amd64), Build shaarli / Test (linux/arm64), Build shaarli / Gate — run (high): nginx "[emerg] mkdir() /var/lib/nginx/uwsgi failed (13: Permission denied)" both arches
- #5907 feat(rstudio): add rstudio image — failing: Build rstudio / Test (linux/amd64), Build rstudio / Test (linux/arm64), Build rstudio / Gate — run (medium): Both arches: logs end at "Executing /start.sh" and "health wait docker healthcheck: container exited with code 1" (rserver exits, no output)
- #5906 feat(romm): add romm image — failing: Build romm / Test (linux/amd64), Build romm / Test (linux/arm64), Build romm / Gate — run (high): "[ERROR] Worker (pid:33) exited with code 3. Reason: Worker failed to boot." (container exited with code 3)
- #5899 feat(pixark): add pixark image — failing: Build pixark / Test (linux/amd64), Build pixark / Gate — run (medium): Fatal Error: Steamcmd needs to be online to update; threadtools.cpp Assertion Failed; server never starts
- #5894 feat(nvidia-gpu-exporter): add nvidia-gpu-exporter image — failing: Build nvidia-gpu-exporter / Test (linux/amd64), Build nvidia-gpu-exporter / Test (linux/arm64), Build nvidia-gpu-exporter / Gate — run (high): "failed to set up the nvml backend: the nvml backend is not available in this build"; container exited code 1
- #5891 feat(neko): add neko image — failing: Build neko / Test (linux/amd64), Build neko / Test (linux/arm64), Build neko / Gate — run (high): "Error: could not find config file /etc/neko/supervisord.conf"; exits
- #5890 feat(multus-cni): add multus-cni image — failing: Build multus-cni / Test (linux/amd64), Build multus-cni / Test (linux/arm64), Build multus-cni / Gate — run (high): startMultusDaemon failed to load the CNI server configuration ... "Multus Panic"; container exited with code 1
- #5881 feat(kerbalspaceprogram-lmp): add kerbalspaceprogram-lmp image — failing: Build kerbalspaceprogram-lmp / Test (linux/amd64), Build kerbalspaceprogram-lmp / Gate — run (high): ".NET SDK not found: aka.ms/dotnet/sdk-not-found" (container exited with code 155)
- #5880 feat(jdownloader2): add jdownloader2 image — failing: Build jdownloader2 / Test (linux/amd64), Build jdownloader2 / Test (linux/arm64), Build jdownloader2 / Gate — run (medium): JDownloader self update successful then shutdown hooks finished and ExitThread; app exits, port 3129 never served
- #5879 feat(immich): add immich image — failing: Build immich / Test (linux/amd64), Build immich / Test (linux/arm64), Build immich / Gate — run (high): "/start.sh: line 3: DB_PASSWORD: DB_PASSWORD must be set"; container exited code 1
- #5877 feat(homarr): add homarr image — failing: Build homarr / Test (linux/amd64), Build homarr / Test (linux/arm64), Build homarr / Gate — run (medium): SqliteError "no such table: session" / "cron_job_configuration"; health wait "container exited with code 1"
- #5867 feat(filebot): add filebot image — failing: Build filebot / Test (linux/amd64), Build filebot / Test (linux/arm64), Build filebot / Gate — run (high): "/start.sh: line 20: ./filebot.sh: No such file or directory"; "AMC run failed"; app never starts
- #5865 feat(deconz): add deconz image — failing: Build deconz / Test (linux/amd64), Build deconz / Test (linux/arm64), Build deconz / Gate — run (high): /start.sh: /usr/bin/deCONZ: Operation not permitted; container exited with code 126
- #5862 feat(czkawka): add czkawka image — failing: Build czkawka / Test (linux/amd64), Build czkawka / Test (linux/arm64), Build czkawka / Gate — run (high): "/app/czkawka/czkawka_cli: error while loading shared libraries: libheif.so.1: cannot open shared object file"
- #5861 feat(chevereto): add chevereto image — failing: Build chevereto / Test (linux/amd64), Build chevereto / Test (linux/arm64), Build chevereto / Gate — run (high): apache2: Syntax error on line 80 of /etc/apache2/apache2.conf: DefaultRuntimeDir must be a valid directory
- #5858 feat(backuppc): add backuppc image — failing: Build backuppc / Test (linux/amd64), Build backuppc / Test (linux/arm64), Build backuppc / Gate — run (high): "Error: could not find config file /etc/supervisord.conf"; container exited code 2
- #5854 feat(anything-llm): add anything-llm image — failing: Build anything-llm / Test (linux/amd64), Build anything-llm / Test (linux/arm64), Build anything-llm / Gate — run (high): TypeError: Cannot read properties of undefined (reading 'prototype') in buffer-equal-constant-time; Node.js exits
- #5852 feat(sqlitebrowser): add sqlitebrowser image — failing: Build sqlitebrowser / Test (linux/amd64), Build sqlitebrowser / Test (linux/arm64), Build sqlitebrowser / Gate — run (high): linuxdeploy-plugin-qt-hook.sh: No such file or directory; container exited code 1 (arm64 134)
- #5851 feat(remmina): add remmina image — failing: Build remmina / Test (linux/amd64), Build remmina / Test (linux/arm64), Build remmina / Gate — run (medium): "Gtk-WARNING: cannot open display" then container exited with code 1
- #5850 feat(orcaslicer): add orcaslicer image — failing: Build orcaslicer / Test (linux/amd64), Build orcaslicer / Test (linux/arm64), Build orcaslicer / Gate — run (high): orcaslicer: neither DISPLAY nor WAYLAND_DISPLAY is set; a display stack is required
- #5845 feat(digikam): add digikam image — failing: Build digikam / Test (linux/amd64), Build digikam / Gate — run (high): "digikam: error while loading shared libraries: libX11.so.6: cannot open shared object file"
- #5840 feat(audacity): add audacity image — failing: Build audacity / Test (linux/amd64), Build audacity / Test (linux/arm64), Build audacity / Gate — run (high): audacity4portable: error while loading shared libraries: libX11.so.6: cannot open shared object file; exit code 127
- #5818 feat(splunk): add splunk image — failing: Build splunk / Test (linux/amd64), Build splunk / Gate — run (high): Splunk needs SPLUNK_START_ARGS=--accept-license and SPLUNK_PASSWORD to start
- #5817 feat(spaceengineers): add spaceengineers image — failing: Build spaceengineers / Test (linux/amd64), Build spaceengineers / Gate — run (medium): steamcmd "Fatal Error: Steamcmd needs to be online to update"; container exited code 254
- #5815 feat(slink): add slink image — failing: Build slink / Test (linux/amd64), Build slink / Test (linux/arm64), Build slink / Gate — run (high): "Error [ERR_MODULE_NOT_FOUND]: Cannot find module '/app/client/index.js'" both arches
- #5808 feat(reaparr): add reaparr image — failing: Build reaparr / Test (linux/amd64), Build reaparr / Test (linux/arm64), Build reaparr / Gate — run (high): You intended to execute a .NET SDK command: No .NET SDKs were found
- #5805 feat(proxmox-backup-server): add proxmox-backup-server image — failing: Build proxmox-backup-server / Test (linux/amd64), Build proxmox-backup-server / Test (linux/arm64), Build proxmox-backup-server / Gate — run (high): "/start.sh: 24: proxmox-backup-api: not found" and "proxmox-backup-proxy: not found"
- #5790 feat(onlyoffice-document-server): add onlyoffice-document-server image — failing: Build onlyoffice-document-server / Test (linux/amd64), Build onlyoffice-document-server / Test (linux/arm64), Build onlyoffice-document-server / Gate — run (high): "cp: cannot open '/etc/onlyoffice/documentserver/default.json' for reading: Permission denied" (container exited with code 1)
- #5787 feat(observium): add observium image — failing: Build observium / Test (linux/amd64), Build observium / Test (linux/arm64), Build observium / Gate — run (medium): "[observium] waiting for database mariadb:3306"; app never starts (database dependency not met)
- #5784 feat(nosqlclient): add nosqlclient image — failing: Build nosqlclient / Test (linux/amd64), Build nosqlclient / Gate — run (medium): "uncaughtException: failed to connect to server [127.0.0.1:27017] ... MongoNetworkError" after "Starting app on port 3000"
- #5782 feat(nginx-proxy-manager): add nginx-proxy-manager image — failing: Build nginx-proxy-manager / Test (linux/amd64), Build nginx-proxy-manager / Test (linux/arm64), Build nginx-proxy-manager / Gate — run (high): nginx: [emerg] "daemon" directive is duplicate in /etc/nginx/nginx.conf:2; container exited with code 1
- #5756 feat(friendica): add friendica image — failing: Build friendica / Test (linux/amd64), Build friendica / Test (linux/arm64), Build friendica / Gate — run (high): "nginx [emerg] open() \"/defaults/fastcgi_params\" failed (2: No such file or directory)" (container exited with code 1)
- #5751 feat(firezone): add firezone image — failing: Build firezone / Test (linux/amd64), Build firezone / Test (linux/arm64), Build firezone / Gate — run (medium): Repeated "waiting for database postgres:5432"; app never reaches serving state
- #5747 feat(fileflows): add fileflows image — failing: Build fileflows / Test (linux/amd64), Build fileflows / Test (linux/arm64), Build fileflows / Gate — run (high): "Access to the path '/app/fileflows/Plugins' is denied" exception in InitPluginsDirectory; container exited code 0
- #5745 feat(ferdi-server): add ferdi-server image — failing: Build ferdi-server / Test (linux/amd64), Build ferdi-server / Test (linux/arm64), Build ferdi-server / Gate — run (high): "cp: cannot open '/app/recipes-seed/./node_modules/.pnpm-workspace-state-v1.json' for reading: Permission denied"
- #5738 feat(docuseal): add docuseal image — failing: Build docuseal / Test (linux/amd64), Build docuseal / Test (linux/arm64), Build docuseal / Gate — run (high): "Unable to load application: ActiveRecord::StatementInvalid: SQLite3::SQLException: unrecognized token" then bundler trace; exit 1
- #5725 feat(browserless-chrome): add browserless-chrome image — failing: Build browserless-chrome / Test (linux/amd64), Build browserless-chrome / Gate — run (high): Couldn't load route /chrome/bql due to missing browser binary for ChromeCDP; process finished and exited
- #5715 feat(acestream): add acestream image — failing: Build acestream / Test (linux/amd64), Build acestream / Gate — run (high): "/start.sh: line 29: gunicorn: command not found"; container exited code 127
- #5708 feat(external-dns): add external-dns image — failing: Build external-dns / Test (linux/amd64), Build external-dns / Test (linux/arm64), Build external-dns / Gate — run (high): "level=fatal msg=\"flag parsing error: required flag(s) '--provider', '--source' not provided\""
- #5707 feat(crafty-4): add crafty-4 image — failing: Build crafty-4 / Test (linux/amd64), Build crafty-4 / Test (linux/arm64), Build crafty-4 / Gate — run (high): Traceback: FileNotFoundError: '/app/crafty/logs/auth_tracker.log'; container exited with code 1
- #5706 feat(archiveteam-warrior): add archiveteam-warrior image — failing: Build archiveteam-warrior / Test (linux/amd64), Build archiveteam-warrior / Test (linux/arm64), Build archiveteam-warrior / Gate — run (high): AttributeError: module collections has no attribute MutableMapping; container exited code 1
- #5705 feat(youtubedl-material): add youtubedl-material image — failing: Build youtubedl-material / Test (linux/amd64), Build youtubedl-material / Test (linux/arm64), Build youtubedl-material / Gate — run (high): "Node.js v26.13.1" stack trace from /app/node_modules/jwa/index.js (container exited with code 1)
- #5704 feat(xonotic): add xonotic image — failing: Build xonotic / Test (linux/amd64), Build xonotic / Gate — run (high): Dedicated server requires server.cfg in your config directory, quitting
- #5701 feat(vaultwarden): add vaultwarden image — failing: Build vaultwarden / Test (linux/amd64), Build vaultwarden / Test (linux/arm64), Build vaultwarden / Gate — run (high): "No persistent volume!" then health wait "container exited with code 1" on both arches
- #5695 feat(terraria-tshock): add terraria-tshock image — failing: Build terraria-tshock / Test (linux/amd64), Build terraria-tshock / Test (linux/arm64), Build terraria-tshock / Gate — run (high): /start.sh: line 23: exec: dotnet: not found; container exited with code 127
- #5688 feat(smtp-relay): add smtp-relay image — failing: Build smtp-relay / Test (linux/amd64), Build smtp-relay / Test (linux/arm64), Build smtp-relay / Gate — run (high): exim: permission denied; not admin; container exited with code 1
- #5682 feat(retrobot): add retrobot image — failing: Build retrobot / Test (linux/amd64), Build retrobot / Test (linux/arm64), Build retrobot / Gate — run (high): "/start.sh: line 5: DISCORD_TOKEN: DISCORD_TOKEN is required (the Discord bot token)"
- #5677 feat(openbooks): add openbooks image — failing: Build openbooks / Test (linux/amd64), Build openbooks / Test (linux/arm64), Build openbooks / Gate — run (high): required flag(s) "name" not set (OpenBooks usage printed)
- #5673 feat(minecraft-java): add minecraft-java image — failing: Build minecraft-java / Test (linux/amd64), Build minecraft-java / Test (linux/arm64), Build minecraft-java / Gate — run (medium): arm64: "The Minecraft EULA is not accepted. Set EULA=TRUE"; amd64 log has only a registry EOF during manifest pull
- #5667 feat(maintainerr): add maintainerr image — failing: Build maintainerr / Test (linux/amd64), Build maintainerr / Test (linux/arm64), Build maintainerr / Gate — run (high): Nest ERROR: QueryFailedError: SqliteError: no such table: log_settings; container exited with code 1
- #5663 feat(leaf2mqtt): add leaf2mqtt image — failing: Build leaf2mqtt / Test (linux/amd64), Build leaf2mqtt / Test (linux/arm64), Build leaf2mqtt / Gate — run (high): "SEVERE: LEAF_USERNAME and LEAF_PASSWORD environment variables must be set." (container exited with code 1)
- #5662 feat(kubelet-csr-approver): add kubelet-csr-approver image — failing: Build kubelet-csr-approver / Test (linux/amd64), Build kubelet-csr-approver / Test (linux/arm64), Build kubelet-csr-approver / Gate — run (medium): arm64: unable to load in-cluster config / unable to get kubeconfig, app exits; amd64 image not found in registry
- #5661 feat(kromgo): add kromgo image — failing: Build kromgo / Test (linux/amd64), Build kromgo / Test (linux/arm64), Build kromgo / Gate — run (high): arm64: kromgo "reading config file: open /config/config.yaml: no such file or directory"; amd64 image-not-found at create
- #5658 feat(jts3servermod): add jts3servermod image — failing: Build jts3servermod / Test (linux/amd64), Build jts3servermod / Test (linux/arm64), Build jts3servermod / Gate — run (high): bot1: java.net.UnknownHostException: ts3.server.net; "Stopping all bots"; container exited with code 0
- #5657 feat(jellystat): add jellystat image — failing: Build jellystat / Test (linux/amd64), Build jellystat / Test (linux/arm64), Build jellystat / Gate — run (high): Node.js error ECONNREFUSED 127.0.0.1:5432 thrown uncaught; container exited with code 1
- #5649 feat(gamevault-backend): add gamevault-backend image — failing: Build gamevault-backend / Test (linux/amd64), Build gamevault-backend / Test (linux/arm64), Build gamevault-backend / Gate — run (high): "Error: EACCES: permission denied, mkdir '/logs/'" then Node exits
- #5646 feat(etherpad): add etherpad image — failing: Build etherpad / Test (linux/amd64), Build etherpad / Test (linux/arm64), Build etherpad / Gate — run (high): "[ERROR] server - Error: Failed to spawn pnpm: spawn pnpm ENOENT"; container exited with code 1
- #5642 feat(counterstrike2d): add counterstrike2d image — failing: Build counterstrike2d / Test (linux/amd64), Build counterstrike2d / Gate — run (high): Error: Failed to load data package lighting.package; container exited with code 0
- #5624 feat(photoshow): add photoshow image — failing: Build photoshow / Test (linux/amd64), Build photoshow / Test (linux/arm64), Build photoshow / Gate — run (high): nginx [emerg] open() /etc/photoshow/fastcgi_params failed; nginx FATAL, too many start retries
- #5620 feat(headphones): add headphones image — failing: Build headphones / Test (linux/amd64), Build headphones / Test (linux/arm64), Build headphones / Gate — run (high): "AttributeError: module 'pkgutil' has no attribute 'get_loader'"; container exited code 1
- #5619 feat(fleet): add fleet image — failing: Build fleet / Test (linux/amd64), Build fleet / Test (linux/arm64), Build fleet / Gate — run (high): "/start.sh: line 4: fleet_database_url: fleet_database_url is required"
- #5615 feat(booksonic-air): add booksonic-air image — failing: Build booksonic-air / Test (linux/amd64), Build booksonic-air / Test (linux/arm64), Build booksonic-air / Gate — run (high): Spring "Application run failed": BeanCreationException ldapContextSource; then Tomcat init errors
- #5590 feat(shapeshifter-obfuscator): add shapeshifter-obfuscator image — failing: Build shapeshifter-obfuscator / Test (linux/amd64), Build shapeshifter-obfuscator / Test (linux/arm64), Build shapeshifter-obfuscator / Gate — run (high): Shapeshifter usage/flag help printed; "Specify transports"; container exited with code 2
- #5579 feat(red-discordbot): add red-discordbot image — failing: Build red-discordbot / Test (linux/amd64), Build red-discordbot / Test (linux/arm64), Build red-discordbot / Gate — run (high): redbot: error: unrecognized arguments: --data-path /config/data
- #5577 feat(qbitrr): add qbitrr image — failing: Build qbitrr / Test (linux/amd64), Build qbitrr / Test (linux/arm64), Build qbitrr / Gate — run (high): "No module named 'qBitrr'" (ModuleNotFoundError at start); container exited code 1
- #5576 feat(pwm): add pwm image — failing: Build pwm / Test (linux/amd64), Build pwm / Test (linux/arm64), Build pwm / Gate — run (medium): Tomcat "Context [] startup failed due to previous errors" (SEVERE listener failure) while Tomcat itself starts; health deadline
- #5575 feat(prpdf): add prpdf image — failing: Build prpdf / Test (linux/amd64), Build prpdf / Test (linux/arm64), Build prpdf / Gate — run (high): PermissionError: [Errno 13] Permission denied: '/app/prpdf/autosorter.log' (Traceback); container exited with code 1
- #5569 feat(plant-it): add plant-it image — failing: Build plant-it / Test (linux/amd64), Build plant-it / Test (linux/arm64), Build plant-it / Gate — run (high): Java MySQL connection failure stack traces; container exited with code 1
- #5558 feat(openhab): add openhab image — failing: Build openhab / Test (linux/amd64), Build openhab / Test (linux/arm64), Build openhab / Gate — run (high): "KARAF_ETC is not valid: /config/userdata/etc"; openHAB never launches; container exited code 1
- #5549 feat(modsecurity-crs): add modsecurity-crs image — failing: Build modsecurity-crs / Test (linux/amd64), Build modsecurity-crs / Test (linux/arm64), Build modsecurity-crs / Gate — run (high): apache2: Syntax error on line 36: module unixd_module is built-in; container exited code 1
- #5547 feat(metatube): add metatube image — failing: Build metatube / Test (linux/amd64), Build metatube / Test (linux/arm64), Build metatube / Gate — run (high): "PermissionError: [Errno 13] Permission denied: '/app/metatube/src/migrations/versions'" (container exited with code 1)
- #5542 feat(mailpile): add mailpile image — failing: Build mailpile / Test (linux/amd64), Build mailpile / Test (linux/arm64), Build mailpile / Gate — run (high): Python "SyntaxError: invalid syntax" traceback at startup; container exited code 1
- #5534 feat(joplin-server): add joplin-server image — failing: Build joplin-server / Test (linux/amd64), Build joplin-server / Test (linux/arm64), Build joplin-server / Gate — run (high): "command not found: pm2" then exit on both arches
- #5526 feat(guacamole): add guacamole image — failing: Build guacamole / Test (linux/amd64), Build guacamole / Test (linux/arm64), Build guacamole / Gate — run (high): "cp: cannot access '/usr/local/tomcat/conf': Permission denied"; container exited with code 1
- #5522 feat(gaseous-server): add gaseous-server image — failing: Build gaseous-server / Test (linux/amd64), Build gaseous-server / Test (linux/arm64), Build gaseous-server / Gate — run (medium): "Startup: Waiting for database..." repeated (DB localhost:3306 absent), never serves 5198; both arches same
- #5518 feat(flame): add flame image — failing: Build flame / Test (linux/amd64), Build flame / Test (linux/arm64), Build flame / Gate — run (high): Node.js v26.13.1 uncaught require error with requireStack (container exited with code 1)
- #5512 feat(etesync): add etesync image — failing: Build etesync / Test (linux/amd64), Build etesync / Test (linux/arm64), Build etesync / Gate — run (high): "TypeError: FastAPI.__init__() got an unexpected keyword argument 'externalDocs'" traceback
- #5508 feat(dashmachine): add dashmachine image — failing: Build dashmachine / Test (linux/amd64), Build dashmachine / Test (linux/arm64), Build dashmachine / Gate — run (high): gunicorn "Worker failed to boot"; Shutting down: Master; container exited with code 3
- #5507 feat(dailynotes): add dailynotes image — failing: Build dailynotes / Test (linux/amd64), Build dailynotes / Test (linux/arm64), Build dailynotes / Gate — run (high): Error: Failed to find Flask application in module server; No such command db; exited code 1
- #5492 feat(airdcpp-webclient): add airdcpp-webclient image — failing: Build airdcpp-webclient / Test (linux/amd64), Build airdcpp-webclient / Test (linux/arm64), Build airdcpp-webclient / Gate — run (medium): amd64: No valid configuration found, run with --configure; arm64: /app/airdcpp-webclient/airdcppd: No such file
- #5480 feat(storm): add storm image — failing: Build storm / Test (linux/amd64), Build storm / Test (linux/arm64), Build storm / Gate — run (high): "the required flag `-H, --hostname' was not specified"; container exited code 1
- #5467 feat(recyclarr): add recyclarr image — failing: Build recyclarr / Test (linux/amd64), Build recyclarr / Test (linux/arm64), Build recyclarr / Gate — run (high): Error: Unknown command /start.sh; Exiting due to fatal error; container exited with code 1
- #5439 feat(kms): add kms image — failing: Build kms / Test (linux/amd64), Build kms / Test (linux/arm64), Build kms / Gate — run (high): "can't open file '/app/py-kms/pykms_Server.py': [Errno 2] No such file or directory" (exit code 2)
- #5433 feat(googlephotossync): add googlephotossync image — failing: Build googlephotossync / Test (linux/amd64), Build googlephotossync / Test (linux/arm64), Build googlephotossync / Gate — run (medium): Printed version 3.2.5 then health wait: container exited with code 0
- #5423 feat(dell-idrac-fan-controller): add dell-idrac-fan-controller image — failing: Build dell-idrac-fan-controller / Test (linux/amd64), Build dell-idrac-fan-controller / Test (linux/arm64), Build dell-idrac-fan-controller / Gate — run (high): "Invalid configuration, the container will not start. Add --device=/dev/ipmi0"
- #5417 feat(ctfd): add ctfd image — failing: Build ctfd / Test (linux/amd64), Build ctfd / Test (linux/arm64), Build ctfd / Gate — run (high): AttributeError: module ast has no attribute Str in werkzeug traceback; container exited code 1
- #5409 feat(colonysurvival): add colonysurvival image — failing: Build colonysurvival / Test (linux/amd64), Build colonysurvival / Gate — run (medium): Fatal Error: Steamcmd needs to be online to update; threadtools.cpp Assertion Failed; server never starts
- #5407 feat(chroma): add chroma image — failing: Build chroma / Test (linux/amd64), Build chroma / Test (linux/arm64), Build chroma / Gate — run (high): "ModuleNotFoundError: No module named 'fastapi'" in chromadb import; container exited code 1
- #5405 feat(calendarr): add calendarr image — failing: Build calendarr / Test (linux/amd64), Build calendarr / Test (linux/arm64), Build calendarr / Gate — run (high): "Configuration error. Invalid configuration. DISCORD_WEBHOOK_URL is required when USE_DISCORD is true"
- #5400 feat(avorion): add avorion image — failing: Build avorion / Test (linux/amd64), Build avorion / Gate — run (high): "Error: Avorion Steam app id is not verified yet; refusing to start."; container exited with code 1
- #5393 feat(arma3): add arma3 image — failing: Build arma3 / Test (linux/amd64), Build arma3 / Gate — run (medium): "Steamcmd needs to be online to update" fatal; exit 254, no server installed; app never starts
- #5390 feat(anope): add anope image — failing: Build anope / Test (linux/amd64), Build anope / Test (linux/arm64), Build anope / Gate — run (high): Anope: Configuration file failed to validate
- #5377 feat(wdosg): add wdosg image — failing: Build wdosg / Test (linux/amd64), Build wdosg / Test (linux/arm64), Build wdosg / Gate — run (high): TypeError: Cannot read properties of undefined (reading 'prototype') in buffer-equal-constant-time; Node.js exits
- #5311 feat(dispatcharr): add dispatcharr image — failing: Build dispatcharr / Test (linux/amd64), Build dispatcharr / Test (linux/arm64), Build dispatcharr / Gate — run (medium): "waiting for database postgresql:5432" repeated; app never starts (database dependency not met)
- #5490 feat(tauticord): add tauticord image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — container exited with code 127 during startup — run (high): "/app/entrypoint.sh: 26: crond: not found"; "/app/entrypoint.sh: 23: crontab: not found"; container exited with code 127
- #5554 feat(nightscout): add nightscout image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 4m0s (ports 1337/tcp) — run (high): API_SECRET and MONGO_CONNECTION must be set; container exited with code 1
- #5600 feat(traccar): add traccar image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 5m0s (ports 8082/tcp) — run (medium): Only Guice/JVM warnings in container logs, then "container exited with code 1"; no explicit error line
- #5425 feat(fistfuloffrags): add fistfuloffrags image — failing: Build Success, Gate, Test (linux/amd64) — container exited with code 1 during startup — run (high): Error: the dedicated server Steam app ID is not set in start.sh yet
- #5444 feat(memories-of-mars): add memories-of-mars image — failing: Build Success, Gate, Test (linux/amd64) — container exited with code 1 during startup — run (high): "Error: STEAM_APP_IDS is required"; container exited code 1
- #5458 feat(openttd): add openttd image — failing: Build Success, Gate, Test (linux/amd64) — health/tcp wait timed out after 4m0s (ports 3979/tcp) — run (high): "libgomp.so.1: cannot open shared object file: No such file or directory" from /app/openttd/openttd
- #5462 feat(plextraktsync): add plextraktsync image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — container exited with code 1 during startup — run (high): "Error: Program requested terminal, No terminal is connected: EOF when reading a line"; container exited with code 1
- #5481 feat(survivethenights): add survivethenights image — failing: Build Success, Gate, Test (linux/amd64) — container exited with code 1 during startup — run (high): "Error: STEAM_APP_IDS is required (Steam dedicated server app ID)." (container exited with code 1)
- #5539 feat(lingva): add lingva image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 4m0s (ports 3000/tcp) — run (high): Lingva server starts then TypeError: Cannot read properties of undefined (reading 'prototype') in jsonwebtoken; Node crash
- #5574 feat(protonmail-bridge): add protonmail-bridge image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — container exited with code 1 during startup — run (high): "chmod: changing permissions of '/config/.gnupg': Operation not permitted"; container exited code 1
- #5627 feat(agregarr): add agregarr image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 4m0s (ports 7171/tcp) — run (high): [error] TypeError: Cannot read properties of undefined (reading 'prototype') after Next.js warnings; container exited with code 1
- #5698 feat(tt-rss): add tt-rss image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 5m0s (ports 9000/tcp) — run (high): "php8.5-fpm.log: Permission denied (13)" then "FPM initialization failed" (exit code 78 on arm64)
- #5720 feat(automatic-ripping-machine): add automatic-ripping-machine image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 4m0s (ports 8080/tcp) — run (high): FileNotFoundError: [Errno 2] No such file or directory: '/etc/arm/config/arm.yaml'
- #5839 feat(zoneminder): add zoneminder image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 5m0s (ports 8080/tcp) — run (high): "cp: cannot open '/usr/share/zoneminder/conf.d-default/01-system-paths.conf' for reading: Permission denied"; exit 1
- #5918 feat(spegel): add spegel image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — container exited with code 1 during startup — run (high): spegel "msg":"exit with error" from main.run, container exits on both arches
- #5893 feat(neverwinternights-ee): add neverwinternights-ee image — failing: Build Success, Gate, Test (linux/amd64) — container exited with code 1 during startup — run (high): neverwinternights-ee: server binary not packaged in this draft; container exited code 1
- #5846 feat(doublecommander): add doublecommander image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 4m0s (ports 3000/tcp) — run (high): "./doublecmd: error while loading shared libraries: libgtk-x11-2.0.so.0: cannot open shared object file" (exit 127)
- #5842 feat(calibre): add calibre image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 4m0s (ports 8080/tcp) — run (medium): Both arches: 'There is no calibre library at: /config/library', 'No write access to /config/calibre' then 'container exited with code 1'
- #5803 feat(plausible): add plausible image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 4m0s (ports 8000/tcp) — run (high): "RuntimeError: BASE_URL configuration option is required"; Runtime terminating during boot; container exited with code 1
- #5800 feat(photoview): add photoview image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 4m0s (ports 8080/tcp) — run (high): libdlib.so.19.1: cannot open shared object file; container exited with code 127
- #5785 feat(notea): add notea image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 4m0s (ports 3000/tcp, 9000/tcp) — run (high): Node require error in /app/notea/next.config.js, then "Exiting on signal: TERMINATED" (container exited with code 1)
- #5768 feat(kerio-connect): add kerio-connect image — failing: Build Success, Gate, Test (linux/amd64) — health/tcp wait timed out after 4m0s (ports 110/tcp, 143/tcp, 25/tcp, 4040/tcp, 443/tcp, 465/tcp, 587/tcp, 80/tcp, 993/tcp, 995/tcp) — run (high): "cp: cannot open '/usr/share/kerio-connect-dist/./GFIAgent/GFIAgentInstaller' for reading: Permission denied"; exit 1
- #5761 feat(h5ai): add h5ai image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 4m0s (ports 8080/tcp) — run (high): nginx "[emerg] open() /tmp/fastcgi_params failed ... in /tmp/nginx.conf:41" both arches
- #5736 feat(docker): add docker image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 5m0s (ports 2376/tcp) — run (high): rootlesskit: failed to start the child: fork/exec operation not permitted; container exited code 1
- #5641 feat(corekeeper): add corekeeper image — failing: Build Success, Gate, Test (linux/amd64) — container exited with code 1 during startup — run (medium): "SteamCMD failed to install or update app 1963720"; then "script_file: unbound variable"; app never starts
- #5608 feat(wekan): add wekan image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 6m0s (ports 8080/tcp) — run (high): WeKan: Error: Must pass options.rootUrl or set ROOT_URL in the server environment
- #5553 feat(myspeed): add myspeed image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 4m0s (ports 5216/tcp) — run (high): "Error: Cannot find module 'express'" then Node.js exits; container exited code 1
- #5544 feat(mattermost): add mattermost image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 4m0s (ports 8065/tcp) — run (high): "Error: failed to load configuration ... Config.IsValid: Unable to locate local socket file director..." both arches
- #5541 feat(lyrion-music-server): add lyrion-music-server image — failing: Build Success, Gate, Test (linux/amd64) — health/tcp wait timed out after 4m0s (ports 3483/tcp, 9000/tcp, 9090/tcp) — run (high): "Can't open perl script /app/lyrion-music-server/slimserver.pl: No such file or directory"; container exited with code 2
- #5452 feat(nebula-sync): add nebula-sync image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — container exited with code 1 during startup — run (high): "ERROR: set PRIMARY (url|password) or PRIMARY_FILE" (container exited with code 1)
- #5447 feat(miniflux): add miniflux image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 4m0s (ports 8080/tcp) — run (high): ERROR: DATABASE_URL is required (postgres URL)
- #5429 feat(gatus): add gatus image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — container exited with code 1 during startup — run (high): gatus-sidecar "fatal error=\"load kubeconfig: ... no configuration has been provided\"" both arches
- #5403 feat(bitmagnet): add bitmagnet image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 4m0s (ports 3333/tcp, 3334/tcp) — run (high): Go panic dump after "dial tcp 127.0.0.1:5432: connect: connection refused"; container exited with code 2
- #5360 feat(storj-node): add storj-node image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 2m0s (ports 14002/tcp, 28967/tcp) — run (high): storj-node: no identity in /config/identity; app prints create-identity help; container exited code 1
- #5354 feat(satisfactory): add satisfactory image — failing: Build Success, Gate, Test (linux/amd64) — health/tcp wait timed out after 4m0s (ports 7777/tcp, 8888/tcp) — run (medium): "Steamcmd needs to be online to update"; "download failed (exit 254) and no installed server found"

## failed - test

The app runs: its container logs show it starting and serving (or waiting for a service it should reach), but the test or healthcheck fails.

- #5927 feat(thunderbird): add thunderbird image — failing: Build Success, Build thunderbird / Gate, Build thunderbird / Test (linux/amd64) — test (medium): glib/DBus warnings only, app stays up; healthcheck context deadline exceeded
- #5828 feat(tonido): add tonido image — failing: Build Success, Build tonido / Gate, Build tonido / Test (linux/amd64) — test (high): Tonido: v14.90.0.34042 started; file wait test -f /usr/share/licenses/tonido deadline exceeded
- #5827 feat(tinymediamanager): add tinymediamanager image — failing: Build Success, Build tinymediamanager / Gate, Build tinymediamanager / Test (linux/arm64) — test (medium): Xvnc/openbox/nginx started, then "file wait test -f /app/tinyMediaManager/tinyMediaManager: context deadline exceeded"
- #5791 feat(openaudible): add openaudible image — failing: Build Success, Build openaudible / Gate, Build openaudible / Test (linux/amd64) — test (high): Openbox/nginx started, HTTP/TCP waits passed; file wait #4 test -f /usr/share/licenses/openaudible deadline exceeded
- #5788 feat(octoprint): add octoprint image — failing: Build Success, Build octoprint / Gate, Build octoprint / Test (linux/amd64), Build octoprint / Test (linux/arm64) — test (high): octoprint serving requests on :5000 (PreemptiveCache 200s); failing check "test -f /usr/share/licenses/octoprint"
- #5771 feat(lancache-monolithic): add lancache-monolithic image — failing: Build Success, Build lancache-monolithic / Gate, Build lancache-monolithic / Test (linux/amd64), Build lancache-monolithic / Test (linux/arm64) — test (medium): nginx config test successful, then "file wait test -f /app/cachedomains: context deadline exceeded"
- #5762 feat(hoobs): add hoobs image — failing: Build Success, Build hoobs / Gate, Build hoobs / Test (linux/amd64), Build hoobs / Test (linux/arm64) — test (medium): "HOOBS listening on port 80." but test waits on TCP 8581; app keeps running (unhandled rejection is non-fatal)
- #5740 feat(dropbox-by-otherguy): add dropbox-by-otherguy image — failing: Build Success, Build dropbox-by-otherguy / Gate, Build dropbox-by-otherguy / Test (linux/amd64) — test (medium): Dropbox CLI running and printing link prompt (not linked); health wait "context deadline exceeded"
- #5721 feat(baikal): add baikal image — failing: Build Success, Build baikal / Gate, Build baikal / Test (linux/amd64), Build baikal / Test (linux/arm64) — test (medium): fpm ready to handle connections; file wait test -f /usr/share/licenses/baikal failed on docker exec inspect
- #5702 feat(watcharr): add watcharr image — failing: Build Success, Build watcharr / Gate, Build watcharr / Test (linux/amd64), Build watcharr / Test (linux/arm64) — test (medium): "Watcharr is listening." on :3080; then fails at "file wait test -f /app/watcharr/ui" (exec inspect error)
- #5691 feat(starmade): add starmade image — failing: Build Success, Build starmade / Gate, Build starmade / Test (linux/amd64), Build starmade / Test (linux/arm64) — test (medium): Both arches: StarMade updater downloading game files to /config (normal startup); no crash; 4242 not up within 11m timeout
- #5685 feat(shelfmark): add shelfmark image — failing: Build Success, Build shelfmark / Gate, Build shelfmark / Test (linux/amd64), Build shelfmark / Test (linux/arm64) — test (medium): Shelfmark started and 8084 HTTP/TCP waits passed; file wait #2 test -f /app/shelfmark/frontend-dist deadline exceeded
- #5681 feat(redm): add redm image — failing: Build Success, Build redm / Gate, Build redm / Test (linux/amd64) — test (medium): amd64 only: healthcheck "curl: (22) ... returned error: 404" so server answers on port; check fails on 404
- #5670 feat(metube): add metube image — failing: Build Success, Build metube / Gate, Build metube / Test (linux/amd64), Build metube / Test (linux/arm64) — test (high): INFO Listening on 0.0.0.0:8081; file wait test -f /app/ui/dist/metube deadline exceeded
- #5636 feat(cloudcommander): add cloudcommander image — failing: Build Success, Build cloudcommander / Gate, Build cloudcommander / Test (linux/amd64), Build cloudcommander / Test (linux/arm64) — test (medium): Prints "url: http://localhost:8000/" with no crash; then health wait context deadline exceeded (same on arm64)
- #5613 feat(yourls): add yourls image — failing: Build Success, Build yourls / Gate, Build yourls / Test (linux/amd64), Build yourls / Test (linux/arm64) — test (high): yourls serving "GET /admin/ 200" repeatedly; failing check "file wait test -f /app/yourls/index.php"
- #5603 feat(twofauth): add twofauth image — failing: Build Success, Build twofauth / Gate, Build twofauth / Test (linux/amd64), Build twofauth / Test (linux/arm64) — test (medium): php-fpm "entered RUNNING state"; no crash; health wait context deadline exceeded
- #5580 feat(redisinsight): add redisinsight image — failing: Build Success, Build redisinsight / Gate, Build redisinsight / Test (linux/amd64), Build redisinsight / Test (linux/arm64) — test (medium): Both arches fail on 'file wait #2 test -f /app/redisinsight/redisinsight/ui/dist' (a directory, test -f); no app crash in logs
- #5570 feat(plaxt): add plaxt image — failing: Build Success, Build plaxt / Gate, Build plaxt / Test (linux/amd64), Build plaxt / Test (linux/arm64) — test (high): "Started on 0.0.0.0:8000!" both arches; failing check "file wait test -f /app/plaxt/static"
- #5567 feat(photoprism): add photoprism image — failing: Build Success, Build photoprism / Gate, Build photoprism / Test (linux/amd64), Build photoprism / Test (linux/arm64) — test (high): "server: listening on 0.0.0.0:2342"; then "file wait #2 test -f /opt/photoprism/assets: context deadline exceeded"
- #5550 feat(mojopaste): add mojopaste image — failing: Build Success, Build mojopaste / Gate, Build mojopaste / Test (linux/amd64), Build mojopaste / Test (linux/arm64) — test (medium): Mojopaste prefork workers started; file wait #2 test -f /app/mojopaste/lib deadline exceeded
- #5536 feat(kitchenowl): add kitchenowl image — failing: Build Success, Build kitchenowl / Gate, Build kitchenowl / Test (linux/amd64), Build kitchenowl / Test (linux/arm64) — test (high): uWSGI "WSGI app 0 ready", "bound to TCP6 address [::]:5000" but test waits on 8080/tcp: port mismatch (both arches)
- #5529 feat(imgpush): add imgpush image — failing: Build Success, Build imgpush / Gate, Build imgpush / Test (linux/amd64), Build imgpush / Test (linux/arm64) — test (high): Uvicorn startup complete; GET /liveness 200 OK; healthcheck timed out
- #5497 feat(broadcast-box): add broadcast-box image — failing: Build Success, Build broadcast-box / Gate, Build broadcast-box / Test (linux/amd64), Build broadcast-box / Test (linux/arm64) — test (medium): Broadcast-box "Starting HTTP address=:8080" matches wait port; health wait deadline exceeded while app runs
- #5475 feat(soft-serve): add soft-serve image — failing: Build Success, Build soft-serve / Gate, Build soft-serve / Test (linux/amd64), Build soft-serve / Test (linux/arm64) — test (medium): soft-serve starts HTTP 23232/SSH 23231/Git; health check on 23232 deadline exceeded while app runs
- #5381 feat(xmrig): add xmrig image — failing: Build Success, Build xmrig / Gate, Build xmrig / Test (linux/amd64), Build xmrig / Test (linux/arm64) — test (high): xmrig running (HTTP API on 37845); healthcheck on 8080 deadline exceeded; app stays up
- #5368 feat(truenas-exporter): add truenas-exporter image — failing: Build Success, Build truenas-exporter / Gate, Build truenas-exporter / Test (linux/amd64), Build truenas-exporter / Test (linux/arm64) — test (high): graphite_exporter "Listening on address=[::]:9108" (HTTP wait port); test also waits on TCP 9109, which is never served
- #5364 feat(threadfin): add threadfin image — failing: Build Success, Build threadfin / Gate, Build threadfin / Test (linux/amd64), Build threadfin / Test (linux/arm64) — test (medium): threadfin prints "Web Interface: http://172.17.0.3:34400/web/" and runs; health wait deadline, no startup error
- #5359 feat(sshwifty): add sshwifty image — failing: Build Success, Build sshwifty / Gate, Build sshwifty / Test (linux/amd64), Build sshwifty / Test (linux/arm64) — test (high): Sshwifty serving: "Request completed: GET /" repeated with no crash; then health wait context deadline exceeded
- #5358 feat(sqlite-web): add sqlite-web image — failing: Build Success, Build sqlite-web / Gate, Build sqlite-web / Test (linux/amd64), Build sqlite-web / Test (linux/arm64) — test (high): Serving on 0.0.0.0:8080; healthcheck context deadline exceeded
- #5357 feat(slack-invite): add slack-invite image — failing: Build Success, Build slack-invite / Gate, Build slack-invite / Test (linux/amd64), Build slack-invite / Test (linux/arm64) — test (medium): App serves "GET / 200" repeatedly, then "health wait docker healthcheck: context deadline exceeded"
- #5356 feat(shortipy): add shortipy image — failing: Build Success, Build shortipy / Gate, Build shortipy / Test (linux/amd64), Build shortipy / Test (linux/arm64) — test (medium): uWSGI spawned workers; GET / => generated 4222 bytes (HTTP/1.1 200); wait failed on port 4321
- #5349 feat(rcon-webadmin): add rcon-webadmin image — failing: Build Success, Build rcon-webadmin / Gate, Build rcon-webadmin / Test (linux/amd64), Build rcon-webadmin / Test (linux/arm64) — test (medium): Node app running: 'RWA_PASSWORD not set, starting without env-based user/server setup' + only DEP0169 warning; healthcheck deadline exceeded both arches
- #5325 feat(icloudpd): add icloudpd image — failing: Build Success, Build icloudpd / Gate, Build icloudpd / Test (linux/amd64), Build icloudpd / Test (linux/arm64) — test (medium): "Starting web server for WebUI authentication", "Session file does not exist" on both arches: app runs, waits for auth; healthcheck on 8080 times out
- #5312 feat(domoticz): add domoticz image — failing: Build Success, Build domoticz / Gate, Build domoticz / Test (linux/amd64), Build domoticz / Test (linux/arm64) — test (high): domoticz web running, incoming connections logged; file wait test -f /app/www deadline exceeded
- #5944 feat(xwiki): add xwiki image — failing: Build xwiki / Test (linux/amd64), Build xwiki / Test (linux/arm64), Build xwiki / Gate — test (medium): HTTP GET / on 8080 expected 200, last observed 500; app serving but DB connection errors in log
- #5922 feat(tasmoadmin): add tasmoadmin image — failing: Build tasmoadmin / Test (linux/amd64), Build tasmoadmin / Test (linux/arm64), Build tasmoadmin / Gate — test (medium): nginx/php serve "GET / 302" and "GET /login 200"; then "file wait test -f /config/data: context deadline exceeded"
- #5917 feat(sonsoftheforest): add sonsoftheforest image — failing: Build sonsoftheforest / Test (linux/amd64), Build sonsoftheforest / Gate — test (high): No container started; runner check: expected 'wine64' not found in output '-v: 1: Syntax error: Unterminated quoted string' (bad test command quoting)
- #5911 feat(scrypted): add scrypted image — failing: Build scrypted / Test (linux/amd64), Build scrypted / Test (linux/arm64), Build scrypted / Gate — test (medium): "Scrypted server starting ... Scrypted Server (Local): https://localhost:10443/" with no crash; then file wait #1 context deadline exceeded
- #5883 feat(kubernetes-reflector): add kubernetes-reflector image — failing: Build kubernetes-reflector / Test (linux/amd64), Build kubernetes-reflector / Test (linux/arm64), Build kubernetes-reflector / Gate — test (medium): amd64 log empty; arm64 shows app started and listening; healthcheck context deadline exceeded
- #5856 feat(archivebox): add archivebox image — failing: Build archivebox / Test (linux/amd64), Build archivebox / Test (linux/arm64), Build archivebox / Gate — test (medium): amd64: "Uvicorn running on http://0.0.0.0:5797" yet health wait times out; arm64 shows sonic/cargo install traceback but amd64 proves app serves
- #5835 feat(xen-orchestra): add xen-orchestra image — failing: Build xen-orchestra / Test (linux/amd64), Build xen-orchestra / Test (linux/arm64), Build xen-orchestra / Gate — test (medium): xo-server ran and set up routes/plugins; healthcheck context deadline exceeded, EACCES on audit mkdir only
- #5834 feat(wisemapping): add wisemapping image — failing: Build wisemapping / Test (linux/amd64), Build wisemapping / Test (linux/arm64), Build wisemapping / Gate — test (high): Both arches: 'Started Application in 7.4 seconds' (Spring Boot, HSQLDB) then docker healthcheck wait context deadline exceeded
- #5812 feat(rss-proxy): add rss-proxy image — failing: Build rss-proxy / Test (linux/amd64), Build rss-proxy / Test (linux/arm64), Build rss-proxy / Gate — test (medium): Feedless/Logback startup banner with no crash; then file wait #2 test -f /app/public: context deadline exceeded
- #5811 feat(root): add root image — failing: Build root / Test (linux/amd64), Build root / Gate — test (high): Jupyter server listening on 127.0.0.1:8888; healthcheck context deadline exceeded
- #5809 feat(ring-mqtt): add ring-mqtt image — failing: Build ring-mqtt / Test (linux/amd64), Build ring-mqtt / Test (linux/arm64), Build ring-mqtt / Gate — test (high): "[webrtc] listen udp ... 8555" and "[api] listen addr=127.0.0.1:1984" then "file wait test -f /usr/share/licenses/ring-mqtt: context deadline exceeded"
- #5806 feat(prusaslicer-novnc): add prusaslicer-novnc image — failing: Build prusaslicer-novnc / Test (linux/amd64), Build prusaslicer-novnc / Test (linux/arm64), Build prusaslicer-novnc / Gate — test (high): Openbox/nginx started, HTTP/TCP waits passed; file wait #3 test -f /usr/share/licenses/prusaslicer-novnc deadline exceeded
- #5801 feat(phpldapadmin): add phpldapadmin image — failing: Build phpldapadmin / Test (linux/amd64), Build phpldapadmin / Test (linux/arm64), Build phpldapadmin / Gate — test (medium): App serves requests: GET /login returns 500; health expects 200 ("last observed 500"); "LDAP_HOST is not set" warning
- #5798 feat(passwordpusher): add passwordpusher image — failing: Build passwordpusher / Test (linux/amd64), Build passwordpusher / Test (linux/arm64), Build passwordpusher / Gate — test (medium): Request log lines show app serving; file wait exec inspect error on db/migrate check
- #5773 feat(lemur-cfssl): add lemur-cfssl image — failing: Build lemur-cfssl / Test (linux/amd64), Build lemur-cfssl / Test (linux/arm64), Build lemur-cfssl / Gate — test (high): Now listening on 0.0.0.0:8888; healthcheck context deadline exceeded
- #5729 feat(clamav): add clamav image — failing: Build clamav / Test (linux/amd64), Build clamav / Test (linux/arm64), Build clamav / Gate — test (medium): clamd running (self checking every 600s); file wait test -f /usr/bin/clamscan exec inspect error
- #5703 feat(wizarr): add wizarr image — failing: Build wizarr / Test (linux/amd64), Build wizarr / Test (linux/arm64), Build wizarr / Gate — test (high): Wizarr "Startup complete... Ready to accept connections!"; file wait #2 test -f /app/wizarr/app deadline exceeded
- #5668 feat(mealie): add mealie image — failing: Build mealie / Test (linux/amd64), Build mealie / Test (linux/arm64), Build mealie / Gate — test (high): mealie "Uvicorn running on socket ('::', 9000)" and "GET /api/app/about 200"; failing check "file wait test -f /nltk_data"
- #5666 feat(littlelink): add littlelink image — failing: Build littlelink / Test (linux/amd64), Build littlelink / Test (linux/arm64), Build littlelink / Gate — test (medium): Next.js Ready on port 3000; file wait test -f /app/.next/static failed on docker exec inspect
- #5659 feat(kanboard): add kanboard image — failing: Build kanboard / Test (linux/amd64), Build kanboard / Test (linux/arm64), Build kanboard / Gate — test (medium): arm64: app serves "GET /healthcheck.php 200", failing check "test -f /app/www/app"; amd64 only "No such image" at create (infra)
- #5656 feat(humhub): add humhub image — failing: Build humhub / Test (linux/amd64), Build humhub / Test (linux/arm64), Build humhub / Gate — test (medium): App serves "GET / 302" and installer 200; then "file wait test -f /app/humhub/vendor/autoload.php: context deadline exceeded" (arm64; amd64 docker exec error)
- #5654 feat(homepage): add homepage image — failing: Build homepage / Test (linux/amd64), Build homepage / Test (linux/arm64), Build homepage / Gate — test (medium): Homepage runs but rejects healthcheck: Host validation failed for localhost:32769; set HOMEPAGE_ALLOWED_HOSTS
- #5651 feat(hammond): add hammond image — failing: Build hammond / Test (linux/amd64), Build hammond / Test (linux/arm64), Build hammond / Gate — test (medium): Both arches: Assets Dir /config/assets then GIN serves 'GET / 500' with recovered nil-pointer panic in handler; app listens, / returns 500 (expected 200)
- #5611 feat(wordpress): add wordpress image — failing: Build wordpress / Test (linux/amd64), Build wordpress / Test (linux/arm64), Build wordpress / Gate — test (medium): App returns "GET / 500" repeatedly; then "health wait docker healthcheck: context deadline exceeded"
- #5609 feat(whisper-asr-webservice): add whisper-asr-webservice image — failing: Build whisper-asr-webservice / Test (linux/amd64), Build whisper-asr-webservice / Test (linux/arm64), Build whisper-asr-webservice / Gate — test (medium): uvicorn: GET /docs HTTP/1.1 200 and model loaded; health+wait check still failed on port 9000
- #5604 feat(universal-media-server): add universal-media-server image — failing: Build universal-media-server / Test (linux/amd64), Build universal-media-server / Test (linux/arm64), Build universal-media-server / Gate — test (medium): Universal Media Server Jetty webplayer running; HTTP wait on 9001 deadline exceeded while app keeps running
- #5601 feat(troddit): add troddit image — failing: Build troddit / Test (linux/amd64), Build troddit / Test (linux/arm64), Build troddit / Gate — test (medium): "Listening on port 3000 url: http://0.0.0.0:3000" on both arches; only internal ECONNREFUSED 127.0.0.1:<port> errors; docker healthcheck times out
- #5591 feat(signal-cli-rest-api): add signal-cli-rest-api image — failing: Build signal-cli-rest-api / Test (linux/amd64), Build signal-cli-rest-api / Test (linux/arm64), Build signal-cli-rest-api / Gate — test (high): "Started Signal Messenger REST API"; health expects 200 on /v1/health but last observed 204
- #5589 feat(servas): add servas image — failing: Build servas / Test (linux/amd64), Build servas / Test (linux/arm64), Build servas / Gate — test (medium): App serves "GET /login 200" and "GET / 302"; then "file wait test -f /app/public/build: context deadline exceeded"
- #5563 feat(peanut): add peanut image — failing: Build peanut / Test (linux/amd64), Build peanut / Test (linux/arm64), Build peanut / Gate — test (medium): Next.js started, "WebSocket server has started"; then "file wait test -f /app/.next/static: context deadline exceeded"
- #5562 feat(pasta): add pasta image — failing: Build pasta / Test (linux/amd64), Build pasta / Test (linux/arm64), Build pasta / Gate — test (medium): [PASTA] Listening on http://0.0.0.0:3000 (Server Mode); combined health+wait check failed on port 3000
- #5557 feat(ollama): add ollama image — failing: Build ollama / Test (linux/amd64), Build ollama / Test (linux/arm64), Build ollama / Gate — test (medium): ollama starts (inference compute, model recommendations logged); failing check "file wait test -f /app/ollama/lib/ollama"
- #5551 feat(multi-scrobbler): add multi-scrobbler image — failing: Build multi-scrobbler / Test (linux/amd64), Build multi-scrobbler / Test (linux/arm64), Build multi-scrobbler / Gate — test (medium): "Scheduler started." with no crash; then file wait #2 test -f /app/node_modules: container exec inspect error
- #5543 feat(maloja): add maloja image — failing: Build maloja / Test (linux/amd64), Build maloja / Test (linux/arm64), Build maloja / Gate — test (medium): arm64: Maloja Listening on *:42010 and running; health wait context deadline exceeded (amd64 log empty)
- #5516 feat(fenrus): add fenrus image — failing: Build fenrus / Test (linux/amd64), Build fenrus / Test (linux/arm64), Build fenrus / Gate — test (medium): Request finished HTTP/1.1 GET / - 302; CalendarEventWorker running; health+wait check failed on port 3000
- #5514 feat(fastcom-mqtt): add fastcom-mqtt image — failing: Build fastcom-mqtt / Test (linux/amd64), Build fastcom-mqtt / Gate — test (medium): start.sh: 'MQTT_SERVER is not set; nothing to publish to. Idling. Waiting for 3600 seconds...' intentional idle; docker healthcheck times out; amd64 only
- #5505 feat(cryptofolio): add cryptofolio image — failing: Build cryptofolio / Test (linux/amd64), Build cryptofolio / Test (linux/arm64), Build cryptofolio / Gate — test (medium): App serves "GET / [200]"; then "file wait test -f /app/cryptofolio/api: context deadline exceeded"
- #5473 feat(shlink-web-client): add shlink-web-client image — failing: Build shlink-web-client / Test (linux/amd64), Build shlink-web-client / Test (linux/arm64), Build shlink-web-client / Gate — test (medium): nginx serves; "GET / HTTP/1.1" 403 (directory index forbidden) against expected 200, both arches
- #5395 feat(assettocorsa): add assettocorsa image — failing: Build assettocorsa / Test (linux/amd64), Build assettocorsa / Gate — test (high): Health check passed ("Container ready", completed successfully); combined check fails on file wait "test -f /config" (a directory)
- #5337 feat(ntfy): add ntfy image — failing: Build ntfy / Test (linux/amd64), Build ntfy / Test (linux/arm64), Build ntfy / Gate — test (high): "Listening on :8080[http], ntfy 2.38.3" then "file wait test -f /usr/share/licenses/ntfy: context deadline exceeded"
- #5474 feat(slskd): add slskd image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 4m0s (ports 5030/tcp, 50300/tcp, 5031/tcp) — test (high): slskd logs Version 0.26.2.0 up to date, app running; healthcheck context deadline exceeded
- #5594 feat(snippet-box): add snippet-box image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 4m0s (ports 5000/tcp) — test (medium): app keeps running, logs "errorHandler: ENOENT ... /app/snippet-box/public/index.html" per request; health deadline both arches
- #5683 feat(reubah): add reubah image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 4m0s (ports 8081/tcp) — test (high): Server starting on :8081; GET / requests served 200; file wait test -f /app/templates deadline exceeded
- #5898 feat(pihole): add pihole image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 4m0s (ports 53/tcp, 8080/tcp) — test (medium): FTL started, config written, certs generated, no crash; webserver on ports 80/443 while test waits on 53 and 8080; healthcheck timeout
- #5841 feat(boinc): add boinc image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 4m0s (ports 31416/tcp) — test (high): Both arches: boinc client runs ('Initialization completed', 'Running CPU benchmarks', 'Benchmark results'); docker healthcheck deadline exceeded
- #5823 feat(tanoshi): add tanoshi image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 4m0s (ports 8080/tcp) — test (medium): tanoshi keeps running (periodic updates logged); http wait "GET / expected status 200, last observed 404" both arches
- #5770 feat(lancache-dns): add lancache-dns image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 4m0s (ports 53/tcp) — test (medium): BIND: all zones loaded, running; health+wait check failed on port 53/tcp
- #5748 feat(fileshelter): add fileshelter image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 4m0s (ports 5091/tcp) — test (high): Serving: "wthttp: 127.0.0.1 GET / HTTP/1.1 200"; then file wait #2 test -f /usr/local/share/fileshelter/approot: context deadline exceeded
- #5521 feat(gaps): add gaps image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 4m0s (ports 8484/tcp) — test (medium): amd64 log is a HTTP 503 rate-limit (no data); arm64: GapsApplication started on 8484, healthcheck deadline exceeded
- #5430 feat(gitea): add gitea image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 4m0s (ports 2222/tcp, 3000/tcp) — test (medium): Gitea "Listen: http://0.0.0.0:3000" install page up; healthcheck deadline exceeded while app keeps running
- #5279 feat(cloudflared): add cloudflared image — failing: Build Success, Gate, Test (linux/amd64), Test (linux/arm64) — health/tcp wait timed out after 2m0s (ports 20241/tcp) — test (medium): cloudflared idle mode (no tunnel configured); process idles without serving; wait on port 2024 failed

## failed - unclear

None. All entries moved to retry on 2026-12-03.

## Still going


