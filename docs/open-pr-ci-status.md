# Open PR CI status

Generated 2026-12-01T21:39:45Z from `gh pr list --state open`. Status is based on the check runs and status contexts attached to each PR's head commit. Successful PRs were then checked against their Test job logs and the app's `container-test.yaml`.

| Status | Count |
| --- | --- |
| merged | 193 |
| success - Issue | 33 |
| success - Verified | 0 |
| success - Weak | 0 |
| closed (duplicate) | 4 |
| retry  | 110 |
| failed - build | 23 |
| failed - lint | 14 |
| failed - plan | 3 |
| success - pending log review | 0 |
| failed - run/test | 280 |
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
| #5299 | filebrowser | Verified | Live GET /health returns 200 on amd64 and arm64; admin password printed to the ephemeral CI log (not a real secret, flagged). |
| #5315 | filebrowser | Verified | Same config as 5299: live GET /health returns 200 on both arches; randomly generated admin password printed in the ephemeral CI log (not a real secret, flagged). |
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

## retry

Refreshed 2026-12-02 from the live check runs on each PR's head. A PR stays here while a job is still running, or when no Pull Request workflow jobs have run on the head (only Labeler, GitGuardian and license/cla checks). The Result and Notes columns below are the earlier notes, unchanged.

| PR | App | Result | Notes |
| --- | --- | --- | --- |
| #5321 | feat(guacd): add guacd image | retry | Pushed bc1afe96a. guacd: -Wno-deprecated-declarations for FreeRDP probe. Not built. |
| #5388 | feat(americasarmy-pg): add americasarmy-pg image | retry | Pushed e8b705a52. americasarmy-pg: test -x health command for steamcmd. Lint passes locally. Not built. |
| #5425 | feat(fistfuloffrags): add fistfuloffrags image | retry | Pushed 63653316c. fistfuloffrags: one-shot head -n 1 /start.sh runner check (shebang only, weak). Lint passes. |
| #5436 | feat(hurtworld): add hurtworld image | retry | Pushed aef394c01. hurtworld: one-shot runner check (weak). Lint passes. |
| #5437 | feat(insurgencysandstorm): add insurgencysandstorm image | retry | Pushed 2397e3889. insurgencysandstorm: steamcmd base pinned to published 20180105 tag. Not built. |
| #5444 | feat(memories-of-mars): add memories-of-mars image | retry | Pushed d0c6e9dae. memories-of-mars: one-shot runner check (weak). Lint passes. |
| #5453 | feat(necesse): add necesse image | retry | Pushed 1b17de15e. necesse: one-shot runner check (weak). Lint passes. |
| #5458 | feat(openttd): add openttd image | retry | Pushed 0fd119bbd. openttd: license read from COPYING.md; tarball contents unchecked. Not built. |
| #5459 | feat(palworld): add palworld image | retry | Pushed 732612f7c. palworld: one-shot ls runner check (weak). Lint passes. |
| #5462 | feat(plextraktsync): add plextraktsync image | retry | Pushed 6eecea9fb. plextraktsync: license find limited to files. Not built. |
| #5464 | feat(postscriptum): add postscriptum image | retry | Pushed aca322eee. postscriptum: one-shot ls runner check (weak). Lint passes. |
| #5469 | feat(rust): add rust image | retry | Pushed f98c15b61. rust: one-shot ls runner check (weak). Lint passes. |
| #5474 | feat(slskd): add slskd image | retry | Pushed e28bbe479. slskd: tcp probe 5031 added; lint passes. Build Test amd64/arm64 still fail (health wait timeout), not diagnosed. |
| #5479 | feat(stationeers): add stationeers image | retry | Pushed b390c024c. stationeers: one-shot ls runner check (weak). Lint passes. |
| #5481 | feat(survivethenights): add survivethenights image | retry | Pushed 6594bb7d5. survivethenights: steamcmd base pinned to published tag. Not built. |
| #5498 | feat(cadquery-server): add cadquery-server image | retry | Pushed 9a657fc2f. cadquery-server: cadquery installed --no-deps with explicit deps. Not built; not rebased. |
| #5499 | feat(chronos): add chronos image | retry | Pushed b043e2402. chronos: node-sass replaced with sass 1.32.13. Not built; not rebased. |
| #5504 | feat(crypto-exchanges-gateway): add crypto-exchanges-gateway image | retry | Pushed 0fbb9470b. crypto-exchanges-gateway: LICENSE copy removed; setuptools on arm64. Not built; not rebased. |
| #5523 | feat(go-playground): add go-playground image | retry | Pushed c9d316088. go-playground: corepack@0.36.0 installed before enable. Not built; not rebased. |
| #5539 | feat(lingva): add lingva image | retry | Pushed 9b874b762. lingva: Node 22 on PATH for yarn. Not built. |
| #5540 | feat(livestreamdvr): add livestreamdvr image | retry | Pushed dbfe8282f. livestreamdvr: libxml2/libxslt dev headers added. Not built. |
| #5548 | feat(mininote): add mininote image | retry | Pushed 47d593ea0. mininote: YARN_VERSION bake variable 4.19.0. bake --print not run. |
| #5555 | feat(nitter): add nitter image | retry | Pushed c2b9df660. nitter: build-essential added; Nim 2.2.6 to 2.4.2 (toolchain change, needs review). Not built. |
| #5560 | feat(owi2plex): add owi2plex image | retry | Pushed 7ad059924. owi2plex: installed --no-deps after requirements. Not built. |
| #5564 | feat(peppermint): add peppermint image | retry | Pushed 5d7f53174. peppermint: @types pins to upstream lock. Not built. |
| #5566 | feat(photo-stream): add photo-stream image | retry | Pushed 4eb786cb6. photo-stream: jekyll 4.3.4. Not built. |
| #5572 | feat(pretend-youre-xyzzy): add pretend-youre-xyzzy image | retry | Pushed f0808fb59. pretend-youre-xyzzy: --add-opens java.base/java.lang.reflect. Not built. |
| #5574 | feat(protonmail-bridge): add protonmail-bridge image | retry | Pushed 74f30f5cb. protonmail-bridge: libcbor-dev added for arm64. Not built. |
| #5581 | feat(remotely): add remotely image | retry | Pushed 31a602b4c. remotely: env -u VERSION for dotnet publish. Not built. |
| #5582 | feat(rss-to-telegram): add rss-to-telegram image | retry | Pushed 1830dc253. rss-to-telegram: carbon-now-cli postinstall skipped, prisma rebuilt. Not built. |
| #5586 | feat(seedsync): add seedsync image | retry | Pushed b225b6660. seedsync: runs upstream PyInstaller bundle; runtime model change, needs human review. Not built. |
| #5588 | feat(serpbear): add serpbear image | retry | Pushed 13be41f6c. serpbear: pinned Node 24 on PATH for build. Not built. |
| #5594 | feat(snippet-box): add snippet-box image | retry | Pushed bed5425ed. snippet-box: NODE_OPTIONS openssl legacy provider for build. Not built. |
| #5599 | feat(tileserver-gl): add tileserver-gl image | retry | Pushed ab3f953f2. tileserver-gl: libwebp7 runtime dependency. Not built. |
| #5627 | feat(agregarr): add agregarr image | retry | Pushed 10591e942. agregarr: pinned Node 20.19.5 tarball. Not built. |
| #5643 | feat(dashy): add dashy image | retry | Pushed 4064937d7. dashy: build with NODE_ENV=development. Not built. |
| #5645 | feat(double-take): add double-take image | retry | Pushed 7db9a1445. double-take: libjpeg-turbo8 runtime package. Not built. |
| #5674 | feat(muse): add muse image | retry | Pushed 293bd8c40. muse: copy schema.prisma from root. Not built. |
| #5679 | feat(pocketmine-mp): add pocketmine-mp image | retry | Pushed 3788727c0. pocketmine-mp: automake and libtool added. Not built. |
| #5683 | feat(reubah): add reubah image | retry | Pushed 5ad3f3ab3. reubah: libheif-dev from bookworm-backports for build. Not built. |
| #5684 | feat(rss-bridge): add rss-bridge image | retry | Pushed 300e24f38. rss-bridge: LICENSE copy removed. Not built. |
| #5697 | feat(tracks): add tracks image | retry | Pushed c204502d3. tracks: bundle config without development/test; COPYING copy removed. Not built. |
| #5698 | feat(tt-rss): add tt-rss image | retry | Pushed ef165ecc5. tt-rss: license install step removed. Not built. |
| #5717 | feat(anonaddy): add anonaddy image | retry | Pushed dd49b9464. anonaddy: narrowed comment lowercased; APP_URL for vite build. Lint passes. Not built. |
| #5720 | feat(automatic-ripping-machine): add automatic-ripping-machine image | retry | Pushed 8c3331d5e. automatic-ripping-machine: copies .abcde.conf dotfile. Not built. |
| #5733 | feat(damselfly): add damselfly image | retry | Pushed b90bff58e. damselfly: python-is-python3 for arm64 emscripten. Not built. |
| #5744 | feat(farmos): add farmos image | retry | Pushed 6590647ca. farmos: VERSION 3.5.12 for drupal/core. PHP 8.5 concern from plan.md still open. Not built. |
| #5802 | feat(piaware): add piaware image | retry | Pushed 9b91557d3. piaware: make faup1090 added. Lint still fails: port-no-probe 30003 and 30005 (needs runtime change). |
| #5804 | feat(post-recording): add post-recording image | retry | Pushed 82b89085b. post-recording: comskip SHA256 and comchap commit set; comchap HEAD not reviewed. Not built. |
| #5832 | feat(weblate): add weblate image | retry | Pushed 2375232ef. weblate: liblz4-dev and libzstd-dev added. Not built. |
| #5838 | feat(zilean): add zilean image | retry | Pushed 557bf0067. zilean: levenshtein split out of requirements. Not built. |
| #5839 | feat(zoneminder): add zoneminder image | retry | Pushed 052033354. zoneminder: apt source line corrected. Not built. |
| #5873 | feat(gpodder): add gpodder image | retry | Pushed c5e71f13c. gpodder: cairo and gobject-introspection headers added. Not built. |
| #5884 | feat(linkwarden): add linkwarden image | retry | Pushed 54365ae2a. linkwarden: narrowed comment; lint passes. Build still fails in yarn postinstall/web build, cause unconfirmed. |
| #5896 | feat(paperless-ngx): add paperless-ngx image | retry | Pushed 550dc360b. paperless-ngx: SOURCE_SHA256 pinned from GitHub digest; narrowed comment; lint passes. Not built. |
| #5918 | feat(spegel): add spegel image | retry | Pushed 90b8d4fc1. spegel: tarball extract strip-components; arm64 layout unchecked. Not built. |
| #5902 | feat(qwantify): add qwantify image | no checks | Failing: Build Success, Build qwantify / Gate, Build qwantify / Plan |
| #5898 | feat(pihole): add pihole image | incomplete | Failing: Build Success, Build pihole / Build (linux/amd64), Build pihole / Build (linux/arm64), Build pihole / Gate |
| #5893 | feat(neverwinternights-ee): add neverwinternights-ee image | retry | Lint fixed in 2b73baf69 (runner start.sh server binary error). Runtime not verified. |
| #5853 | feat(affine): add affine image | retry | Lint fixed in 25186a8c1 (tcp 3010; probably skipped with mainRunner disabled). Stale comment remains. |
| #5846 | feat(doublecommander): add doublecommander image | retry | Lint fixed in 10d08f570 (tcp 3000; may fail at run/test, display stack unverified). |
| #5842 | feat(calibre): add calibre image | no checks | Failing: Build Success, Build calibre / Build (linux/amd64), Build calibre / Build (linux/arm64), Build calibre / Gate |
| #5841 | feat(boinc): add boinc image | no checks | Failing: Build Success, Build boinc / Build (linux/amd64), Build boinc / Build (linux/arm64), Build boinc / Gate |
| #5833 | feat(website-shot): add website-shot image | no checks | Failing: Build Success, Build website-shot / Build (linux/amd64), Build website-shot / Build (linux/arm64), Build website-shot / Gate |
| #5823 | feat(tanoshi): add tanoshi image | no checks | Failing: Build Success, Build tanoshi / Build (linux/amd64), Build tanoshi / Build (linux/arm64), Build tanoshi / Gate |
| #5821 | feat(standardnotes-web): add standardnotes-web image | no checks | Failing: Build Success, Build standardnotes-web / Build (linux/amd64), Build standardnotes-web / Build (linux/arm64), Build standardnotes-web / Gate |
| #5820 | feat(stackedit): add stackedit image | no checks | Failing: Build Success, Build stackedit / Build (linux/amd64), Build stackedit / Build (linux/arm64), Build stackedit / Gate |
| #5814 | feat(ser2sock): add ser2sock image | no checks | Failing: Build Success, Build ser2sock / Build (linux/amd64), Build ser2sock / Build (linux/arm64), Build ser2sock / Gate |
| #5810 | feat(rmlint): add rmlint image | no checks | Failing: Build Success, Build rmlint / Build (linux/amd64), Build rmlint / Build (linux/arm64), Build rmlint / Gate |
| #5803 | feat(plausible): add plausible image | no checks | Failing: Build Success, Build plausible / Build (linux/amd64), Build plausible / Build (linux/arm64), Build plausible / Gate |
| #5800 | feat(photoview): add photoview image | no checks | Failing: Build Success, Build photoview / Build (linux/amd64), Build photoview / Build (linux/arm64), Build photoview / Gate |
| #5785 | feat(notea): add notea image | no checks | Failing: Build Success, Build notea / Build (linux/amd64), Build notea / Build (linux/arm64), Build notea / Gate |
| #5780 | feat(nextpvr): add nextpvr image | no checks | Failing: Build Success, Build nextpvr / Build (linux/amd64), Build nextpvr / Gate |
| #5778 | feat(misskey): add misskey image | no checks | Failing: Build Success, Build misskey / Build (linux/amd64), Build misskey / Build (linux/arm64), Build misskey / Gate |
| #5777 | feat(mediagoblin): add mediagoblin image | no checks | Failing: Build Success, Build mediagoblin / Build (linux/amd64), Build mediagoblin / Build (linux/arm64), Build mediagoblin / Gate |
| #5776 | feat(mediaelch): add mediaelch image | no checks | Failing: Build Success, Build mediaelch / Build (linux/amd64), Build mediaelch / Build (linux/arm64), Build mediaelch / Gate |
| #5772 | feat(lanraragi): add lanraragi image | no checks | Failing: Build Success, Build lanraragi / Build (linux/amd64), Build lanraragi / Build (linux/arm64), Build lanraragi / Gate |
| #5770 | feat(lancache-dns): add lancache-dns image | no checks | Failing: Build Success, Build lancache-dns / Build (linux/amd64), Build lancache-dns / Build (linux/arm64), Build lancache-dns / Gate |
| #5768 | feat(kerio-connect): add kerio-connect image | no checks | Failing: Build Success, Build kerio-connect / Build (linux/amd64), Build kerio-connect / Gate |
| #5767 | feat(ispy-agent-dvr): add ispy-agent-dvr image | no checks | Failing: Build Success, Build ispy-agent-dvr / Build (linux/amd64), Build ispy-agent-dvr / Build (linux/arm64), Build ispy-agent-dvr / Gate |
| #5761 | feat(h5ai): add h5ai image | no checks | Failing: Build Success, Build h5ai / Build (linux/amd64), Build h5ai / Build (linux/arm64), Build h5ai / Gate |
| #5758 | feat(ghostfolio): add ghostfolio image | retry | Lint fixed in 6a46e670e (tcp 3333; probably skipped with mainRunner disabled). Narrowed comment lowercased. |
| #5748 | feat(fileshelter): add fileshelter image | no checks | Failing: Build Success, Build fileshelter / Build (linux/amd64), Build fileshelter / Build (linux/arm64), Build fileshelter / Gate |
| #5742 | feat(fabulinus): add fabulinus image | no checks | Failing: Build Success, Build fabulinus / Gate, Build fabulinus / Plan |
| #5741 | feat(ecodms): add ecodms image | no checks | Failing: Build Success, Build ecodms / Gate, Build ecodms / Plan |
| #5736 | feat(docker): add docker image | no checks | Failing: Build Success, Build docker / Build (linux/amd64), Build docker / Build (linux/arm64), Build docker / Gate |
| #5641 | feat(corekeeper): add corekeeper image | retry | Lint fixed in 2f189c73f (runner start.sh STEAM_PASSWORD error). Runtime not verified. |
| #5640 | feat(convos): add convos image | incomplete | cpanm replaced with packaged 1.7048; install judged by its output line |
| #5608 | feat(wekan): add wekan image | incomplete | ln -s changed to ln -sf so the bundled Node replaces the base image node |
| #5607 | feat(vertex): add vertex image | no checks | Failing: Build Success, Build vertex / Build (linux/amd64), Build vertex / Build (linux/arm64), Build vertex / Gate |
| #5556 | feat(notarius): add notarius image | no checks | Failing: Build Success, Build notarius / Build (linux/amd64), Build notarius / Build (linux/arm64), Build notarius / Gate |
| #5553 | feat(myspeed): add myspeed image | no checks | Failing: Build Success, Build myspeed / Build (linux/amd64), Build myspeed / Build (linux/arm64), Build myspeed / Gate |
| #5544 | feat(mattermost): add mattermost image | retry | Lint fixed in a739e733a (narrowed postgresql comment). Narrowing preconditions UNVERIFIED. added narrowed comment (postgresql dependency; test checks tcp and ping on 8065 and file paths) |
| #5541 | feat(lyrion-music-server): add lyrion-music-server image | no checks | Failing: Build Success, Build lyrion-music-server / Build (linux/amd64), Build lyrion-music-server / Gate |
| #5537 | feat(lama-cleaner): add lama-cleaner image | retry | Fix pushed (80d5d9634): The build failed because IOPaint 1.6.0 pins Pillow==9.5.0, which has no wheel for Python 3.15 and failed to build from source (KeyError: '__version__'... Build not verified; CI needs to re-run. |
| #5521 | feat(gaps): add gaps image | no checks | Failing: Build Success, Build gaps / Build (linux/amd64), Build gaps / Build (linux/arm64), Build gaps / Gate |
| #5520 | feat(fotosho): add fotosho image | no checks | Failing: Build Success, Build fotosho / Build (linux/amd64), Build fotosho / Build (linux/arm64), Build fotosho / Gate |
| #5519 | feat(flowise): add flowise image | no checks | Failing: Build Success, Build flowise / Build (linux/amd64), Build flowise / Build (linux/arm64), Build flowise / Gate |
| #5496 | feat(breitbandmessung-de): add breitbandmessung-de image | incomplete | added runner: entrypoint /usr/local/bin/supercronic, cmd -version, expectedOutput 0.2.52 |
| #5466 | feat(pvk-ii): add pvk-ii image | no checks | Failing: Build Success, Build pvk-ii / Build (linux/amd64), Build pvk-ii / Gate |
| #5457 | feat(onlinecheckyourserver): add onlinecheckyourserver image | retry | Lint fixed in 0fb18b6c9 (runner start.sh PING_INTERVAL error). Runtime not verified. |
| #5452 | feat(nebula-sync): add nebula-sync image | retry | Lint fixed in 87888805a (runner start.sh PRIMARY error). Runtime not verified. |
| #5449 | feat(mordhau): add mordhau image | retry | Lint fixed in 759cd56d5 (runner start.sh whitespace error). Runtime not verified. |
| #5447 | feat(miniflux): add miniflux image | retry | Lint fixed in 751771782 (tcp 8080; may fail without DB). |
| #5430 | feat(gitea): add gitea image | retry | Lint fixed in 64674357c (tcp 2222; may fail if SSH not enabled). Push retried after transient rejection. |
| #5429 | feat(gatus): add gatus image | retry | Lint fixed in 3e657cc64 (runner gatus-sidecar --help). Runtime not verified. |
| #5403 | feat(bitmagnet): add bitmagnet image | retry | Lint fixed in fdfc5144a (tcp 3334, narrowed postgresql). Tcp probe may fail without DB. Runtime not verified. added tcp probe on 3334 (settings tcp, docs and chart confirm tcp); added narrowed comment (postgresql) |
| #5360 | feat(storj-node): add storj-node image | retry | Lint fixed in 4ca4f89f0 (tcp 28967, 14002; expected to fail at run/test, no identity). |
| #5354 | feat(satisfactory): add satisfactory image | retry | Lint fixed in bd1a0d57b (tcp 7777, 8888; likely fail at run/test during SteamCMD download). |
| #5279 | feat(cloudflared): add cloudflared image | retry | Lint fixed in b45282a04 (tcp 20241; expected to fail at run/test, no TUNNEL_TOKEN). |

## failed - build

Not open on 2026-12-03 and removed from the failed sections: #5304, #5309, #5313.

Moved from retry after the check runs on the current head showed a failing Build job.

- #5925 feat(tdarr-node): add tdarr-node image — failing: Build tdarr-node / Build (linux/amd64), Build tdarr-node / Build (linux/arm64), Build tdarr-node / Gate — Unfixable: DATE empty, zip URL 404; correct value needs bucket access.
- #5912 feat(sd-webui): add sd-webui image — failing: Build sd-webui / Build (linux/amd64), Build sd-webui / Build (linux/arm64), Build sd-webui / Gate — Unfixable: pinned stack has no cp315 wheels; re-pin is a design change.
- #5888 feat(mkvcleaver): add mkvcleaver image — failing: Build mkvcleaver / Build (linux/amd64), Build mkvcleaver / Gate — Transient: vendor host returns 403 for the download. Rerun may not help.
- #5886 feat(mediainfo): add mediainfo image — failing: Build mediainfo / Build (linux/amd64), Build mediainfo / Build (linux/arm64), Build mediainfo / Gate — Unfixable: CLI CMake path missing; GUI scope needs a decision with the user.
- #5882 feat(krusader): add krusader image — failing: Build krusader / Build (linux/arm64), Build krusader / Gate — Push denied: write_package on ghcr.io/trueforge-org/krusader (permission, not code).
- #5857 feat(avidemux): add avidemux image — failing: Build avidemux / Build (linux/amd64), Build avidemux / Build (linux/arm64), Build avidemux / Gate — Unfixable: avidemux packages absent from Ubuntu resolute/noble components.
- #5797 feat(papermerge): add papermerge image — failing: Build papermerge / Build (linux/amd64), Build papermerge / Build (linux/arm64), Build papermerge / Gate — Unfixable: locked watchfiles 1.0.4 has no cp315 wheel; lock pin not verified.
- #5794 feat(openwebrxplus): add openwebrxplus image — failing: Build openwebrxplus / Build (linux/amd64), Build openwebrxplus / Build (linux/arm64), Build openwebrxplus / Gate — Unfixable: openwebrx needs python3-csdr (<3.13) vs base Python 3.14; needs 3.12 spike.
- #5700 feat(urban-terror): add urban-terror image — failing: Build urban-terror / Build (linux/amd64), Build urban-terror / Gate — Unfixable: placeholder SHA256; download URL returns HTML interstitial.
- #5699 feat(twtxt): add twtxt image — failing: Build twtxt / Build (linux/amd64), Build twtxt / Build (linux/arm64), Build twtxt / Gate — Unfixable: source tag 0.1.1 returns 404; bake checksum empty.
- #5686 feat(shorturl): add shorturl image — failing: Build shorturl / Build (linux/amd64), Build shorturl / Build (linux/arm64), Build shorturl / Gate — Unfixable: make deps uses GOPATH go get; vendored deps are empty submodules.
- #5600 feat(traccar): add traccar image — failing: Build traccar / Merge, Build traccar / Gate — Transient: ghcr.io login EOF in Merge job. Rerun only.
- #5573 feat(promcord): add promcord image — failing: Build promcord / Build (linux/amd64), Build promcord / Build (linux/arm64), Build promcord / Gate — Unfixable: net.dv8tion:JDA:4.2.0_247 not resolvable; fix needs JDA 5 port (out of scope).
- #5554 feat(nightscout): add nightscout image — failing: Build nightscout / Build (linux/amd64), Build nightscout / Gate — Transient: ghcr.io login EOF. Rerun only.
- #5517 feat(filestash): add filestash image — failing: Build filestash / Build (linux/amd64), Build filestash / Gate — Build succeeds; push denied: write_package on ghcr.io/trueforge-org/filestash (permission, not code).
- #5490 feat(tauticord): add tauticord image — failing: Build tauticord / Merge, Build tauticord / Gate — Transient: ghcr.io login EOF in Merge job. Rerun only.
- #5460 feat(pavlovvr): add pavlovvr image — failing: Build pavlovvr / Build (linux/amd64), Build pavlovvr / Gate — Transient: ghcr token EOF on pull. Rerun only.
- #5440 feat(lastoasis): add lastoasis image — failing: Build lastoasis / Build (linux/amd64), Build lastoasis / Gate — Transient: ghcr.io EOF on pull. Rerun only.
- #5427 feat(fossil): add fossil image — failing: Build fossil / Build (linux/amd64), Build fossil / Gate — Push denied: write_package on ghcr.io/trueforge-org/fossil (permission, not code).
- #5383 feat(nntp2nntp): add nntp2nntp image — failing: Build nntp2nntp / Build (linux/amd64), Build nntp2nntp / Build (linux/arm64), Build nntp2nntp / Gate — Unfixable: upstream nntp2nntp 0.3 is Python 2 only; image BLOCKED pending a Python 3 source.
- #5372 feat(venstar2mqtt): add venstar2mqtt image — failing: Build venstar2mqtt / Build (linux/amd64), Build venstar2mqtt / Gate — Transient: ghcr.io EOF. Rerun only; no code change.
- #5347 feat(radarrsync): add radarrsync image — failing: Build radarrsync / Build (linux/amd64), Build radarrsync / Gate — Transient: ghcr.io login 503. Rerun only; no code change.
- #5341 feat(plex-auto-languages): add plex-auto-languages image — failing: Build plex-auto-languages / Build (linux/amd64), Build plex-auto-languages / Gate — Transient: ghcr.io EOF during build. Rerun only; no code change.

## failed - lint

Failing Validate container-test.yaml, or another lint step. Where a PR also fails a build or test job, it is listed here because lint runs first.

- #5951 feat(minecraft-proxy): add minecraft-proxy image — failing: Validate container-test.yaml, Build minecraft-proxy / Test (linux/amd64), Build minecraft-proxy / Test (linux/arm64), Build minecraft-proxy / Gate — Unfixable: run-bungeecord.sh missing from image; needs upstream script pinning.
- #5727 feat(cannery): add cannery image — failing: Validate container-test.yaml, Build cannery / Build (linux/amd64), Build cannery / Build (linux/arm64), Build cannery / Gate — Unfixable: Ubuntu Elixir 1.18.3 vs required 1.20.5; lint probe needs DB-free boot.
- #5723 feat(baserow): add baserow image — failing: Validate container-test.yaml, Build baserow / Build (linux/amd64), Build baserow / Build (linux/arm64), Build baserow / Gate — Unfixable: netifaces needs python3-dev (candidate, not committed); lint port 8080 needs DB.
- #5714 feat(volsync): add volsync image — failing: Validate container-test.yaml, Build volsync / Build (linux/amd64), Build volsync / Build (linux/arm64), Build volsync / Gate — Unfixable: build needs 'build' arg (candidate, not committed); lint needs Kubernetes API.
- #5672 feat(minecraft-bedrock): add minecraft-bedrock image — failing: Validate container-test.yaml, Build minecraft-bedrock / Test (linux/amd64), Build minecraft-bedrock / Gate — Unfixable (lint): EULA=TRUE required; Bedrock is UDP, not probeable by schema.
- #5634 feat(bookorbit): add bookorbit image — failing: Validate container-test.yaml, Build bookorbit / Build (linux/amd64), Build bookorbit / Build (linux/arm64), Build bookorbit / Gate — Unfixable (lint): start.sh needs JWT_SECRET, bootstrap token and database; no probe can pass.
- #5633 feat(booklore): add booklore image — failing: Validate container-test.yaml, Build booklore / Test (linux/amd64), Build booklore / Test (linux/arm64), Build booklore / Gate — Unfixable (lint): start.sh needs DATABASE_PASSWORD; no probe can pass in test.
- #5441 feat(left4dead): add left4dead image — failing: Validate container-test.yaml — Unfixable (lint): tcp 27015 never served in CI; dropping the entry is an owner decision.
- #5434 feat(halflife2deathmatch): add halflife2deathmatch image — failing: Validate container-test.yaml — Unfixable (lint): tcp 27015 never served in CI; dropping the entry is an owner decision.
- #5414 feat(cssource): add cssource image — failing: Validate container-test.yaml — Unfixable (lint): port 27015 optional, not served during test.
- #5413 feat(csgo): add csgo image — failing: Validate container-test.yaml — Unfixable (lint): port 27015 optional, not served during test.
- #5412 feat(cs2): add cs2 image — failing: Validate container-test.yaml — Unfixable (lint): port 27020 optional, not served during test.
- #5389 feat(amule): add amule image — failing: Validate container-test.yaml, Build amule / Build (linux/amd64), Build amule / Build (linux/arm64), Build amule / Gate — Unfixable (lint): port 4712 optional, remote GUI not enabled; needs maintainer decision.
- #5308 feat(arksurvivalevolved): add arksurvivalevolved image — failing: Validate container-test.yaml — Rebase conflict on FROM line (steamcmd vs ubuntu base); aborted, unchanged. Lint: port-no-probe 27020.

## failed - plan

- #5952 feat(cloud9): add cloud9 image — failing: Build cloud9 / Plan, Build cloud9 / Gate — Plan blocked: no bake file; licence check (upstream archived, NOASSERTION) and tooling decision.
- #5443 feat(longvinter): add longvinter image — failing: Build longvinter / Plan, Build longvinter / Gate — Plan blocked: no bake file; Steam app ID unconfirmed (plan.md section 10).
- #5384 feat(pixapop): add pixapop image — failing: Build pixapop / Plan, Build pixapop / Gate — Plan blocked: no docker-bake.hcl; upstream PHP 7 EOL and source 404; needs runtime decision.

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
- #5949 feat(pinry): add pinry image — failing: Build pinry / Test (linux/amd64), Build pinry / Test (linux/arm64), Build pinry / Gate
- #5947 feat(invidious): add invidious image — failing: Build invidious / Test (linux/amd64), Build invidious / Test (linux/arm64), Build invidious / Gate
- #5944 feat(xwiki): add xwiki image — failing: Build xwiki / Test (linux/amd64), Build xwiki / Test (linux/arm64), Build xwiki / Gate
- #5940 feat(blender): add blender image — failing: Build blender / Test (linux/amd64), Build blender / Test (linux/arm64), Build blender / Gate
- #5938 feat(ztcuui-aio): add ztcuui-aio image — failing: Build ztcuui-aio / Test (linux/amd64), Build ztcuui-aio / Test (linux/arm64), Build ztcuui-aio / Gate
- #5933 feat(wallos): add wallos image — failing: Build wallos / Test (linux/amd64), Build wallos / Test (linux/arm64), Build wallos / Gate
- #5931 feat(valheim): add valheim image — failing: Build valheim / Test (linux/amd64), Build valheim / Gate
- #5930 feat(v-rising): add v-rising image — failing: Build v-rising / Test (linux/amd64), Build v-rising / Gate
- #5929 feat(tubesync): add tubesync image — failing: Build tubesync / Test (linux/amd64), Build tubesync / Test (linux/arm64), Build tubesync / Gate
- #5928 feat(tsmuxer): add tsmuxer image — failing: Build tsmuxer / Test (linux/amd64), Build tsmuxer / Gate
- #5926 feat(theforest): add theforest image — failing: Build theforest / Test (linux/amd64), Build theforest / Gate
- #5924 feat(tdarr): add tdarr image — failing: Build tdarr / Test (linux/amd64), Build tdarr / Test (linux/arm64), Build tdarr / Gate
- #5922 feat(tasmoadmin): add tasmoadmin image — failing: Build tasmoadmin / Test (linux/amd64), Build tasmoadmin / Test (linux/arm64), Build tasmoadmin / Gate
- #5920 feat(streammaster): add streammaster image — failing: Build streammaster / Test (linux/amd64), Build streammaster / Test (linux/arm64), Build streammaster / Gate
- #5917 feat(sonsoftheforest): add sonsoftheforest image — failing: Build sonsoftheforest / Test (linux/amd64), Build sonsoftheforest / Gate
- #5913 feat(shaarli): add shaarli image — failing: Build shaarli / Test (linux/amd64), Build shaarli / Test (linux/arm64), Build shaarli / Gate
- #5911 feat(scrypted): add scrypted image — failing: Build scrypted / Test (linux/amd64), Build scrypted / Test (linux/arm64), Build scrypted / Gate
- #5907 feat(rstudio): add rstudio image — failing: Build rstudio / Test (linux/amd64), Build rstudio / Test (linux/arm64), Build rstudio / Gate
- #5906 feat(romm): add romm image — failing: Build romm / Test (linux/amd64), Build romm / Test (linux/arm64), Build romm / Gate
- #5899 feat(pixark): add pixark image — failing: Build pixark / Test (linux/amd64), Build pixark / Gate
- #5894 feat(nvidia-gpu-exporter): add nvidia-gpu-exporter image — failing: Build nvidia-gpu-exporter / Test (linux/amd64), Build nvidia-gpu-exporter / Test (linux/arm64), Build nvidia-gpu-exporter / Gate
- #5891 feat(neko): add neko image — failing: Build neko / Test (linux/amd64), Build neko / Test (linux/arm64), Build neko / Gate
- #5890 feat(multus-cni): add multus-cni image — failing: Build multus-cni / Test (linux/amd64), Build multus-cni / Test (linux/arm64), Build multus-cni / Gate
- #5883 feat(kubernetes-reflector): add kubernetes-reflector image — failing: Build kubernetes-reflector / Test (linux/amd64), Build kubernetes-reflector / Test (linux/arm64), Build kubernetes-reflector / Gate
- #5881 feat(kerbalspaceprogram-lmp): add kerbalspaceprogram-lmp image — failing: Build kerbalspaceprogram-lmp / Test (linux/amd64), Build kerbalspaceprogram-lmp / Gate
- #5880 feat(jdownloader2): add jdownloader2 image — failing: Build jdownloader2 / Test (linux/amd64), Build jdownloader2 / Test (linux/arm64), Build jdownloader2 / Gate
- #5879 feat(immich): add immich image — failing: Build immich / Test (linux/amd64), Build immich / Test (linux/arm64), Build immich / Gate
- #5877 feat(homarr): add homarr image — failing: Build homarr / Test (linux/amd64), Build homarr / Test (linux/arm64), Build homarr / Gate
- #5867 feat(filebot): add filebot image — failing: Build filebot / Test (linux/amd64), Build filebot / Test (linux/arm64), Build filebot / Gate
- #5865 feat(deconz): add deconz image — failing: Build deconz / Test (linux/amd64), Build deconz / Test (linux/arm64), Build deconz / Gate
- #5862 feat(czkawka): add czkawka image — failing: Build czkawka / Test (linux/amd64), Build czkawka / Test (linux/arm64), Build czkawka / Gate
- #5861 feat(chevereto): add chevereto image — failing: Build chevereto / Test (linux/amd64), Build chevereto / Test (linux/arm64), Build chevereto / Gate
- #5858 feat(backuppc): add backuppc image — failing: Build backuppc / Test (linux/amd64), Build backuppc / Test (linux/arm64), Build backuppc / Gate
- #5856 feat(archivebox): add archivebox image — failing: Build archivebox / Test (linux/amd64), Build archivebox / Test (linux/arm64), Build archivebox / Gate
- #5854 feat(anything-llm): add anything-llm image — failing: Build anything-llm / Test (linux/amd64), Build anything-llm / Test (linux/arm64), Build anything-llm / Gate
- #5852 feat(sqlitebrowser): add sqlitebrowser image — failing: Build sqlitebrowser / Test (linux/amd64), Build sqlitebrowser / Test (linux/arm64), Build sqlitebrowser / Gate
- #5851 feat(remmina): add remmina image — failing: Build remmina / Test (linux/amd64), Build remmina / Test (linux/arm64), Build remmina / Gate
- #5850 feat(orcaslicer): add orcaslicer image — failing: Build orcaslicer / Test (linux/amd64), Build orcaslicer / Test (linux/arm64), Build orcaslicer / Gate
- #5849 feat(mysql-workbench): add mysql-workbench image — failing: Build mysql-workbench / Test (linux/amd64), Build mysql-workbench / Gate
- #5845 feat(digikam): add digikam image — failing: Build digikam / Test (linux/amd64), Build digikam / Gate
- #5840 feat(audacity): add audacity image — failing: Build audacity / Test (linux/amd64), Build audacity / Test (linux/arm64), Build audacity / Gate
- #5835 feat(xen-orchestra): add xen-orchestra image — failing: Build xen-orchestra / Test (linux/amd64), Build xen-orchestra / Test (linux/arm64), Build xen-orchestra / Gate
- #5834 feat(wisemapping): add wisemapping image — failing: Build wisemapping / Test (linux/amd64), Build wisemapping / Test (linux/arm64), Build wisemapping / Gate
- #5818 feat(splunk): add splunk image — failing: Build splunk / Test (linux/amd64), Build splunk / Gate
- #5817 feat(spaceengineers): add spaceengineers image — failing: Build spaceengineers / Test (linux/amd64), Build spaceengineers / Gate
- #5815 feat(slink): add slink image — failing: Build slink / Test (linux/amd64), Build slink / Test (linux/arm64), Build slink / Gate
- #5812 feat(rss-proxy): add rss-proxy image — failing: Build rss-proxy / Test (linux/amd64), Build rss-proxy / Test (linux/arm64), Build rss-proxy / Gate
- #5811 feat(root): add root image — failing: Build root / Test (linux/amd64), Build root / Gate
- #5809 feat(ring-mqtt): add ring-mqtt image — failing: Build ring-mqtt / Test (linux/amd64), Build ring-mqtt / Test (linux/arm64), Build ring-mqtt / Gate
- #5808 feat(reaparr): add reaparr image — failing: Build reaparr / Test (linux/amd64), Build reaparr / Test (linux/arm64), Build reaparr / Gate
- #5806 feat(prusaslicer-novnc): add prusaslicer-novnc image — failing: Build prusaslicer-novnc / Test (linux/amd64), Build prusaslicer-novnc / Test (linux/arm64), Build prusaslicer-novnc / Gate
- #5805 feat(proxmox-backup-server): add proxmox-backup-server image — failing: Build proxmox-backup-server / Test (linux/amd64), Build proxmox-backup-server / Test (linux/arm64), Build proxmox-backup-server / Gate
- #5801 feat(phpldapadmin): add phpldapadmin image — failing: Build phpldapadmin / Test (linux/amd64), Build phpldapadmin / Test (linux/arm64), Build phpldapadmin / Gate
- #5798 feat(passwordpusher): add passwordpusher image — failing: Build passwordpusher / Test (linux/amd64), Build passwordpusher / Test (linux/arm64), Build passwordpusher / Gate
- #5790 feat(onlyoffice-document-server): add onlyoffice-document-server image — failing: Build onlyoffice-document-server / Test (linux/amd64), Build onlyoffice-document-server / Test (linux/arm64), Build onlyoffice-document-server / Gate
- #5789 feat(omada-controller): add omada-controller image — failing: Build omada-controller / Test (linux/amd64), Build omada-controller / Test (linux/arm64), Build omada-controller / Gate
- #5787 feat(observium): add observium image — failing: Build observium / Test (linux/amd64), Build observium / Test (linux/arm64), Build observium / Gate
- #5784 feat(nosqlclient): add nosqlclient image — failing: Build nosqlclient / Test (linux/amd64), Build nosqlclient / Gate
- #5782 feat(nginx-proxy-manager): add nginx-proxy-manager image — failing: Build nginx-proxy-manager / Test (linux/amd64), Build nginx-proxy-manager / Test (linux/arm64), Build nginx-proxy-manager / Gate
- #5773 feat(lemur-cfssl): add lemur-cfssl image — failing: Build lemur-cfssl / Test (linux/amd64), Build lemur-cfssl / Test (linux/arm64), Build lemur-cfssl / Gate
- #5756 feat(friendica): add friendica image — failing: Build friendica / Test (linux/amd64), Build friendica / Test (linux/arm64), Build friendica / Gate
- #5751 feat(firezone): add firezone image — failing: Build firezone / Test (linux/amd64), Build firezone / Test (linux/arm64), Build firezone / Gate
- #5747 feat(fileflows): add fileflows image — failing: Build fileflows / Test (linux/amd64), Build fileflows / Test (linux/arm64), Build fileflows / Gate
- #5745 feat(ferdi-server): add ferdi-server image — failing: Build ferdi-server / Test (linux/amd64), Build ferdi-server / Test (linux/arm64), Build ferdi-server / Gate
- #5738 feat(docuseal): add docuseal image — failing: Build docuseal / Test (linux/amd64), Build docuseal / Test (linux/arm64), Build docuseal / Gate
- #5729 feat(clamav): add clamav image — failing: Build clamav / Test (linux/amd64), Build clamav / Test (linux/arm64), Build clamav / Gate
- #5726 feat(bwapp): add bwapp image — failing: Build bwapp / Test (linux/amd64), Build bwapp / Test (linux/arm64), Build bwapp / Gate
- #5725 feat(browserless-chrome): add browserless-chrome image — failing: Build browserless-chrome / Test (linux/amd64), Build browserless-chrome / Gate
- #5715 feat(acestream): add acestream image — failing: Build acestream / Test (linux/amd64), Build acestream / Gate
- #5708 feat(external-dns): add external-dns image — failing: Build external-dns / Test (linux/amd64), Build external-dns / Test (linux/arm64), Build external-dns / Gate
- #5707 feat(crafty-4): add crafty-4 image — failing: Build crafty-4 / Test (linux/amd64), Build crafty-4 / Test (linux/arm64), Build crafty-4 / Gate
- #5706 feat(archiveteam-warrior): add archiveteam-warrior image — failing: Build archiveteam-warrior / Test (linux/amd64), Build archiveteam-warrior / Test (linux/arm64), Build archiveteam-warrior / Gate
- #5705 feat(youtubedl-material): add youtubedl-material image — failing: Build youtubedl-material / Test (linux/amd64), Build youtubedl-material / Test (linux/arm64), Build youtubedl-material / Gate
- #5704 feat(xonotic): add xonotic image — failing: Build xonotic / Test (linux/amd64), Build xonotic / Gate
- #5703 feat(wizarr): add wizarr image — failing: Build wizarr / Test (linux/amd64), Build wizarr / Test (linux/arm64), Build wizarr / Gate
- #5701 feat(vaultwarden): add vaultwarden image — failing: Build vaultwarden / Test (linux/amd64), Build vaultwarden / Test (linux/arm64), Build vaultwarden / Gate
- #5695 feat(terraria-tshock): add terraria-tshock image — failing: Build terraria-tshock / Test (linux/amd64), Build terraria-tshock / Test (linux/arm64), Build terraria-tshock / Gate
- #5688 feat(smtp-relay): add smtp-relay image — failing: Build smtp-relay / Test (linux/amd64), Build smtp-relay / Test (linux/arm64), Build smtp-relay / Gate
- #5682 feat(retrobot): add retrobot image — failing: Build retrobot / Test (linux/amd64), Build retrobot / Test (linux/arm64), Build retrobot / Gate
- #5677 feat(openbooks): add openbooks image — failing: Build openbooks / Test (linux/amd64), Build openbooks / Test (linux/arm64), Build openbooks / Gate
- #5673 feat(minecraft-java): add minecraft-java image — failing: Build minecraft-java / Test (linux/amd64), Build minecraft-java / Test (linux/arm64), Build minecraft-java / Gate
- #5668 feat(mealie): add mealie image — failing: Build mealie / Test (linux/amd64), Build mealie / Test (linux/arm64), Build mealie / Gate
- #5667 feat(maintainerr): add maintainerr image — failing: Build maintainerr / Test (linux/amd64), Build maintainerr / Test (linux/arm64), Build maintainerr / Gate
- #5666 feat(littlelink): add littlelink image — failing: Build littlelink / Test (linux/amd64), Build littlelink / Test (linux/arm64), Build littlelink / Gate
- #5663 feat(leaf2mqtt): add leaf2mqtt image — failing: Build leaf2mqtt / Test (linux/amd64), Build leaf2mqtt / Test (linux/arm64), Build leaf2mqtt / Gate
- #5662 feat(kubelet-csr-approver): add kubelet-csr-approver image — failing: Build kubelet-csr-approver / Test (linux/amd64), Build kubelet-csr-approver / Test (linux/arm64), Build kubelet-csr-approver / Gate
- #5661 feat(kromgo): add kromgo image — failing: Build kromgo / Test (linux/amd64), Build kromgo / Test (linux/arm64), Build kromgo / Gate
- #5659 feat(kanboard): add kanboard image — failing: Build kanboard / Test (linux/amd64), Build kanboard / Test (linux/arm64), Build kanboard / Gate
- #5658 feat(jts3servermod): add jts3servermod image — failing: Build jts3servermod / Test (linux/amd64), Build jts3servermod / Test (linux/arm64), Build jts3servermod / Gate
- #5657 feat(jellystat): add jellystat image — failing: Build jellystat / Test (linux/amd64), Build jellystat / Test (linux/arm64), Build jellystat / Gate
- #5656 feat(humhub): add humhub image — failing: Build humhub / Test (linux/amd64), Build humhub / Test (linux/arm64), Build humhub / Gate
- #5654 feat(homepage): add homepage image — failing: Build homepage / Test (linux/amd64), Build homepage / Test (linux/arm64), Build homepage / Gate
- #5651 feat(hammond): add hammond image — failing: Build hammond / Test (linux/amd64), Build hammond / Test (linux/arm64), Build hammond / Gate
- #5649 feat(gamevault-backend): add gamevault-backend image — failing: Build gamevault-backend / Test (linux/amd64), Build gamevault-backend / Test (linux/arm64), Build gamevault-backend / Gate
- #5646 feat(etherpad): add etherpad image — failing: Build etherpad / Test (linux/amd64), Build etherpad / Test (linux/arm64), Build etherpad / Gate
- #5642 feat(counterstrike2d): add counterstrike2d image — failing: Build counterstrike2d / Test (linux/amd64), Build counterstrike2d / Gate
- #5630 feat(aurral): add aurral image — failing: Build aurral / Test (linux/amd64), Build aurral / Gate
- #5624 feat(photoshow): add photoshow image — failing: Build photoshow / Test (linux/amd64), Build photoshow / Test (linux/arm64), Build photoshow / Gate
- #5620 feat(headphones): add headphones image — failing: Build headphones / Test (linux/amd64), Build headphones / Test (linux/arm64), Build headphones / Gate
- #5619 feat(fleet): add fleet image — failing: Build fleet / Test (linux/amd64), Build fleet / Test (linux/arm64), Build fleet / Gate
- #5616 feat(clarkson): add clarkson image — failing: Build clarkson / Test (linux/amd64), Build clarkson / Test (linux/arm64), Build clarkson / Gate
- #5615 feat(booksonic-air): add booksonic-air image — failing: Build booksonic-air / Test (linux/amd64), Build booksonic-air / Test (linux/arm64), Build booksonic-air / Gate
- #5611 feat(wordpress): add wordpress image — failing: Build wordpress / Test (linux/amd64), Build wordpress / Test (linux/arm64), Build wordpress / Gate
- #5609 feat(whisper-asr-webservice): add whisper-asr-webservice image — failing: Build whisper-asr-webservice / Test (linux/amd64), Build whisper-asr-webservice / Test (linux/arm64), Build whisper-asr-webservice / Gate
- #5604 feat(universal-media-server): add universal-media-server image — failing: Build universal-media-server / Test (linux/amd64), Build universal-media-server / Test (linux/arm64), Build universal-media-server / Gate
- #5601 feat(troddit): add troddit image — failing: Build troddit / Test (linux/amd64), Build troddit / Test (linux/arm64), Build troddit / Gate
- #5591 feat(signal-cli-rest-api): add signal-cli-rest-api image — failing: Build signal-cli-rest-api / Test (linux/amd64), Build signal-cli-rest-api / Test (linux/arm64), Build signal-cli-rest-api / Gate
- #5590 feat(shapeshifter-obfuscator): add shapeshifter-obfuscator image — failing: Build shapeshifter-obfuscator / Test (linux/amd64), Build shapeshifter-obfuscator / Test (linux/arm64), Build shapeshifter-obfuscator / Gate
- #5589 feat(servas): add servas image — failing: Build servas / Test (linux/amd64), Build servas / Test (linux/arm64), Build servas / Gate
- #5579 feat(red-discordbot): add red-discordbot image — failing: Build red-discordbot / Test (linux/amd64), Build red-discordbot / Test (linux/arm64), Build red-discordbot / Gate
- #5577 feat(qbitrr): add qbitrr image — failing: Build qbitrr / Test (linux/amd64), Build qbitrr / Test (linux/arm64), Build qbitrr / Gate
- #5576 feat(pwm): add pwm image — failing: Build pwm / Test (linux/amd64), Build pwm / Test (linux/arm64), Build pwm / Gate
- #5575 feat(prpdf): add prpdf image — failing: Build prpdf / Test (linux/amd64), Build prpdf / Test (linux/arm64), Build prpdf / Gate
- #5569 feat(plant-it): add plant-it image — failing: Build plant-it / Test (linux/amd64), Build plant-it / Test (linux/arm64), Build plant-it / Gate
- #5563 feat(peanut): add peanut image — failing: Build peanut / Test (linux/amd64), Build peanut / Test (linux/arm64), Build peanut / Gate
- #5562 feat(pasta): add pasta image — failing: Build pasta / Test (linux/amd64), Build pasta / Test (linux/arm64), Build pasta / Gate
- #5558 feat(openhab): add openhab image — failing: Build openhab / Test (linux/amd64), Build openhab / Test (linux/arm64), Build openhab / Gate
- #5557 feat(ollama): add ollama image — failing: Build ollama / Test (linux/amd64), Build ollama / Test (linux/arm64), Build ollama / Gate
- #5551 feat(multi-scrobbler): add multi-scrobbler image — failing: Build multi-scrobbler / Test (linux/amd64), Build multi-scrobbler / Test (linux/arm64), Build multi-scrobbler / Gate
- #5549 feat(modsecurity-crs): add modsecurity-crs image — failing: Build modsecurity-crs / Test (linux/amd64), Build modsecurity-crs / Test (linux/arm64), Build modsecurity-crs / Gate
- #5547 feat(metatube): add metatube image — failing: Build metatube / Test (linux/amd64), Build metatube / Test (linux/arm64), Build metatube / Gate
- #5543 feat(maloja): add maloja image — failing: Build maloja / Test (linux/amd64), Build maloja / Test (linux/arm64), Build maloja / Gate
- #5542 feat(mailpile): add mailpile image — failing: Build mailpile / Test (linux/amd64), Build mailpile / Test (linux/arm64), Build mailpile / Gate
- #5534 feat(joplin-server): add joplin-server image — failing: Build joplin-server / Test (linux/amd64), Build joplin-server / Test (linux/arm64), Build joplin-server / Gate
- #5526 feat(guacamole): add guacamole image — failing: Build guacamole / Test (linux/amd64), Build guacamole / Test (linux/arm64), Build guacamole / Gate
- #5522 feat(gaseous-server): add gaseous-server image — failing: Build gaseous-server / Test (linux/amd64), Build gaseous-server / Test (linux/arm64), Build gaseous-server / Gate
- #5518 feat(flame): add flame image — failing: Build flame / Test (linux/amd64), Build flame / Test (linux/arm64), Build flame / Gate
- #5516 feat(fenrus): add fenrus image — failing: Build fenrus / Test (linux/amd64), Build fenrus / Test (linux/arm64), Build fenrus / Gate
- #5514 feat(fastcom-mqtt): add fastcom-mqtt image — failing: Build fastcom-mqtt / Test (linux/amd64), Build fastcom-mqtt / Gate
- #5512 feat(etesync): add etesync image — failing: Build etesync / Test (linux/amd64), Build etesync / Test (linux/arm64), Build etesync / Gate
- #5508 feat(dashmachine): add dashmachine image — failing: Build dashmachine / Test (linux/amd64), Build dashmachine / Test (linux/arm64), Build dashmachine / Gate
- #5507 feat(dailynotes): add dailynotes image — failing: Build dailynotes / Test (linux/amd64), Build dailynotes / Test (linux/arm64), Build dailynotes / Gate
- #5505 feat(cryptofolio): add cryptofolio image — failing: Build cryptofolio / Test (linux/amd64), Build cryptofolio / Test (linux/arm64), Build cryptofolio / Gate
- #5492 feat(airdcpp-webclient): add airdcpp-webclient image — failing: Build airdcpp-webclient / Test (linux/amd64), Build airdcpp-webclient / Test (linux/arm64), Build airdcpp-webclient / Gate
- #5480 feat(storm): add storm image — failing: Build storm / Test (linux/amd64), Build storm / Test (linux/arm64), Build storm / Gate
- #5473 feat(shlink-web-client): add shlink-web-client image — failing: Build shlink-web-client / Test (linux/amd64), Build shlink-web-client / Test (linux/arm64), Build shlink-web-client / Gate
- #5470 feat(sdtd): add sdtd image — failing: Build sdtd / Test (linux/amd64), Build sdtd / Gate
- #5467 feat(recyclarr): add recyclarr image — failing: Build recyclarr / Test (linux/amd64), Build recyclarr / Test (linux/arm64), Build recyclarr / Gate
- #5439 feat(kms): add kms image — failing: Build kms / Test (linux/amd64), Build kms / Test (linux/arm64), Build kms / Gate
- #5433 feat(googlephotossync): add googlephotossync image — failing: Build googlephotossync / Test (linux/amd64), Build googlephotossync / Test (linux/arm64), Build googlephotossync / Gate
- #5428 feat(garrysmod): add garrysmod image — failing: Build garrysmod / Test (linux/amd64), Build garrysmod / Gate
- #5423 feat(dell-idrac-fan-controller): add dell-idrac-fan-controller image — failing: Build dell-idrac-fan-controller / Test (linux/amd64), Build dell-idrac-fan-controller / Test (linux/arm64), Build dell-idrac-fan-controller / Gate
- #5418 feat(dayofdefeatsource): add dayofdefeatsource image — failing: Build dayofdefeatsource / Test (linux/amd64), Build dayofdefeatsource / Gate
- #5417 feat(ctfd): add ctfd image — failing: Build ctfd / Test (linux/amd64), Build ctfd / Test (linux/arm64), Build ctfd / Gate
- #5411 feat(craftopia): add craftopia image — failing: Build craftopia / Test (linux/amd64), Build craftopia / Gate
- #5409 feat(colonysurvival): add colonysurvival image — failing: Build colonysurvival / Test (linux/amd64), Build colonysurvival / Gate
- #5407 feat(chroma): add chroma image — failing: Build chroma / Test (linux/amd64), Build chroma / Test (linux/arm64), Build chroma / Gate
- #5405 feat(calendarr): add calendarr image — failing: Build calendarr / Test (linux/amd64), Build calendarr / Test (linux/arm64), Build calendarr / Gate
- #5400 feat(avorion): add avorion image — failing: Build avorion / Test (linux/amd64), Build avorion / Gate
- #5395 feat(assettocorsa): add assettocorsa image — failing: Build assettocorsa / Test (linux/amd64), Build assettocorsa / Gate
- #5393 feat(arma3): add arma3 image — failing: Build arma3 / Test (linux/amd64), Build arma3 / Gate
- #5390 feat(anope): add anope image — failing: Build anope / Test (linux/amd64), Build anope / Test (linux/arm64), Build anope / Gate
- #5387 feat(alienswarm-reactivedrop): add alienswarm-reactivedrop image — failing: Build alienswarm-reactivedrop / Test (linux/amd64), Build alienswarm-reactivedrop / Gate
- #5386 feat(alienswarm): add alienswarm image — failing: Build alienswarm / Test (linux/amd64), Build alienswarm / Gate
- #5377 feat(wdosg): add wdosg image — failing: Build wdosg / Test (linux/amd64), Build wdosg / Test (linux/arm64), Build wdosg / Gate
- #5353 feat(s3sync): add s3sync image — failing: Build s3sync / Test (linux/amd64), Build s3sync / Gate
- #5337 feat(ntfy): add ntfy image — failing: Build ntfy / Test (linux/amd64), Build ntfy / Test (linux/arm64), Build ntfy / Gate
- #5319 feat(godaddy-ddns): add godaddy-ddns image — failing: Build godaddy-ddns / Test (linux/amd64), Build godaddy-ddns / Gate
- #5311 feat(dispatcharr): add dispatcharr image — failing: Build dispatcharr / Test (linux/amd64), Build dispatcharr / Test (linux/arm64), Build dispatcharr / Gate
- #5297 feat(external-ip): add external-ip image — failing: Build external-ip / Test (linux/arm64), Build external-ip / Gate
- #4466 feat(deps): update stashapp/stash v0.31.1 → v0.32.0 — failing: Build stash / Test (linux/arm64), Build stash / Gate

## Still going


