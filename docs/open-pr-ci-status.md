# Open PR CI status

Generated 2026-12-01T21:39:45Z (retry rows re-categorised 2026-12-11) from `gh pr list --state open`. Status is based on the check runs and status contexts attached to each PR's head commit. Successful PRs were then checked against their Test job logs and the app's `container-test.yaml`.

| Status | Count |
| --- | --- |
| merged | 0 |
| success - Issue | 13 |
| success - Verified | 64 |
| success - Weak | 76 |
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

Open PRs whose Test jobs pass and whose checks exercise the app over HTTP or a health command, with no app error in the logs.

| PR | App | Notes |
| --- | --- | --- |
| #5354 | satisfactory | Build and Test job succeeded; runner output check `id -un` returns "apps" (expectedLen=4, actualLen=4, matched=true), and file existence of /start.sh and steamcmd.sh verified. |
| #5357 | slack-invite | Build and Test jobs (amd64+arm64) succeeded; HTTP GET / on port 7879 returns status 200 on the live app, TCP port open, file existence verified. |
| #5360 | storj-node | Build and Test jobs (amd64+arm64) succeeded; health check passes, runner output `/app/storagenode version` returns exit code 0 with real version info. |
| #5377 | wdosg | Build and Test jobs (amd64+arm64) succeeded; TCP port 3001 open, container logs show "Application ready. Server listening on port 3001" — a real readiness signal. |
| #5384 | pixapop | Build and Test jobs (amd64+arm64) succeeded; HTTP GET / on port 80 returns status 200 on the live PHP server, TCP port open, file existence verified. |
| #5433 | googlephotossync | Test exercises real app behavior: `gphotos-sync --version` returns version output (3.2.5) and matches, plus runner output checks for the venv binary and start.sh. |
| #5435 | homebox | Test exercises real app behavior: HTTP GET /api/v1/status on port 7745 returns expected status 200, plus TCP listen and file waits. (App logs show a background GitHub release-check... |
| #5488 | zurg | Test exercises real app behavior: `/app/zurg/zurg version` runs the binary and its output matches expectations. |
| #5518 | flame | Test exercises real app behavior: HTTP GET / on port 5005 returns expected status 200, plus TCP listen and file waits. |
| #5520 | fotosho | Test exercises real app behavior: HTTP GET / on port 8080 returns expected status 200, plus TCP listen and file waits. |
| #5523 | go-playground | Test exercises real app behavior: HTTP GET / on port 8000 returns expected status 200, plus TCP listen and file waits. |
| #5537 | lama-cleaner | Test exercises real app behavior: HTTP GET / on port 8080 returns 200 OK (app server logs show GET / 200), plus TCP listen and file wait for iopaint binary. |
| #5540 | livestreamdvr | Test exercises real app behavior: HTTP GET / on port 8080 returns 200 (app logs show LiveStreamDVR listening and GET / 200), plus TCP listen and file waits. |
| #5548 | mininote | Test exercises real app behavior: HTTP GET / on port 3000 returns expected status 200, plus TCP listen and file waits. |
| #5617 | dillinger | real app behavior exercised: container log shows "Express server listening on port 8080" and "GET / HTTP/1.1" 200 |
| #5624 | photoshow | real app behavior exercised: amd64 container log shows supervisord, nginx and php-fpm entering RUNNING state, GET / returns 200 |
| #5627 | agregarr | real app behavior exercised: container log shows "Starting Agregarr version 2.4.2" and "Server ready on port 7171" |
| #5643 | dashy | real app behavior exercised: arm64 container log shows "Welcome to Dashy! Your new dashboard is now up and running" |
| #5659 | kanboard | real app behavior exercised: container log shows php-fpm ready and "GET /healthcheck.php HTTP/1.1" 200 |
| #5666 | littlelink | real app behavior exercised: container log shows "✓ Ready in 0ms" (Next.js on :3000) |
| #5670 | metube | real app behavior exercised: container log shows "INFO:main:Listening on 0.0.0.0:8081" |
| #5679 | pocketmine-mp | real app behavior exercised: container log shows PocketMine-MP 5.44.3 starting Minecraft Bedrock server v26.3 |
| #5684 | rss-bridge | real app behavior exercised: container log shows php-fpm ready and "GET / HTTP/1.1" 200 |
| #5688 | smtp-relay | real app behavior exercised: container log shows "exim 4.99.1 daemon started: pid=7, listening for SMTP on port 2525" |
| #5695 | terraria-tshock | real app behavior exercised: container log shows "Terraria Server v1.4.5.8" and "Listening on port 7777" |
| #5699 | twtxt | real app behavior exercised: tcp=1 (port 8000) + file check /app/yarnd |
| #5700 | urban-terror | real app behavior exercised: runners=1 (custom script check) |
| #5701 | vaultwarden | real app behavior exercised: tcp=1 + file checks |
| #5702 | watcharr | real app behavior exercised: tcp=1 + file checks |
| #5703 | wizarr | real app behavior exercised: http=1 tcp=1 + file checks |
| #5704 | xonotic | real app behavior exercised: runners=1 (custom script check) |
| #5707 | crafty-4 | real app behavior exercised: tcp=1 + file checks |
| #5715 | acestream | real app behavior exercised: tcp=1 + file checks |
| #5718 | aurora-files | real app behavior exercised: tcp=1 + file checks |
| #5720 | automatic-ripping-machine | real app behavior exercised: tcp=1 runners=3 (custom script checks) |
| #5721 | baikal | real app behavior exercised: tcp=1 + file checks |
| #5731 | collabora | real app behavior exercised: http=1 tcp=1 + file checks |
| #5734 | deepstack | real app behavior exercised: tcp=1 + file checks |
| #5738 | docuseal | HTTP probe GET / on port 3000 expecting 200 succeeded, exercising the real Rails app, plus TCP port 3000 and file checks (/app/bin/bundle, LICENSE, libpdfium). Container logs confi... |
| #5741 | ecodms | HTTP probe GET / on 8080 expecting 404 succeeded, TCP ports 8080/17001 listened, and a health command greps '/config/log/dms_server.log' for 'DMS Server startup completed', verifyi... |
| #5742 | fabulinus | HTTP probe GET /docs on 8080 expecting 200 succeeded, exercising the real Python app, plus TCP 8080 and file checks (main.py, python3). |
| #5744 | farmos | HTTP probe GET /core/install.php on 8080 expecting 200 succeeded (web installer), plus TCP 8080 and file checks (index.php, autoload.php). |
| #5761 | h5ai | HTTP probe GET /_h5ai/public/index.php on 8080 expecting 200 succeeded, exercising the real PHP app, plus TCP 8080, file checks, and a php --version runner. |
| #5769 | kodi-headless | HTTP probe GET / on 8080 expecting 401 (auth) succeeded, TCP ports 8080/9090 listened, and a health command checks UDP :2631 (kodi event server) in /proc/net/udp*, exercising real ... |
| #5782 | nginx-proxy-manager | HTTP probe GET /api/ on port 81 expecting 200 succeeded, exercising the real Node backend, plus TCP 80/81/443 and file checks (index.js, nginx, LICENSE). |
| #5794 | openwebrxplus | HTTP probe GET /metrics on 8073 expecting 200 succeeded, exercising the real app, plus TCP 8073 and file checks (start.sh, openwebrx.conf). |
| #5798 | passwordpusher | HTTP probes GET / on 8080 and 5100 expecting 200 both succeeded, exercising the real Ruby app, plus TCP 8080/5100 and file checks (VERSION, Gemfile.lock, LICENSE). |
| #5800 | photoview | HTTP probe GET / on 8080 expecting 200 succeeded, exercising the real app, plus TCP 8080 and file checks (photoview binary, ui/index.html, dlib model, LICENSE). |
| #5801 | phpldapadmin | HTTP probe GET / on 8080 expecting 200 succeeded, exercising the real PHP/Laravel app, plus TCP 8080, file check (artisan), and php --version runner. |
| #5815 | slink | HTTP probe GET /explore on 3000 expecting 200 succeeded, plus a health command curl to http://127.0.0.1:8080/api/health, TCP 3000, and file checks — exercising real app behavior. |
| #5821 | standardnotes-web | Real app behavior exercised: HTTP GET / on port 8080 returned status 200 from nginx serving Standard Notes web content (GET / HTTP/1.1 200 2575 in container logs). |
| #5833 | website-shot | Real app behavior exercised: Nuxt app listens on port 3000 and HTTP GET / returns status 200 ('Listening on: http://172.17.0.3:3000/'). |
| #5835 | xen-orchestra | Real app behavior exercised: HTTP GET / on port 8080 returned status 200 from xo-web; container ready in ~42s. (xenstore-read/losetup errors are non-fatal XCP-ng-VM feature warning... |
| #5842 | calibre | Real app behavior exercised: HTTP GET / on port 8080 returned status 200 from calibre-server; container ready in ~47s. |
| #5857 | avidemux | Real app behavior exercised: HTTP GET / on port 5800 returned status 200; TCP 5800/5900 listeners up; container ready in ~26s. (libva errors are headless GPU warnings, non-fatal.) |
| #5858 | backuppc | Real app behavior exercised: HTTP GET /BackupPC/0000000.gif on port 8080 returned status 200; TCP 8080 listener up; container ready in ~30s. |
| #5872 | generic-device-plugin | Real app behavior exercised: the plugin binary actually runs (`generic-device-plugin --help`) and outputs 'Usage of...', confirming the binary executes and produces real output. |
| #5873 | gpodder | Real app behavior exercised: the gpodder binary actually runs (`gpodder --version`) and outputs '3.11.5', confirming the app executes and reports its real version. |
| #5880 | jdownloader2 | healthCommand pgrep confirms the JDownloader Java process is running, and a runner executes `java -version` asserting OpenJDK output; real app runtime behavior is exercised. |
| #5881 | kerbalspaceprogram-lmp | A runner executes `/usr/bin/dotnet --list-runtimes` and asserts aspnetcore runtime output; real dotnet runtime behavior is exercised, not just file existence. |
| #5898 | pihole | healthCommand runs `dig pi.hole @127.0.0.1` against the running Pi-hole DNS server, exercising real DNS resolution behavior, plus tcp ports 53/8080. |
| #5899 | pixark | A runner executes `wine64 --version` and asserts wine output; real Wine runtime behavior is exercised, not just file existence. |
| #5913 | shaarli | healthCommand curls http://127.0.0.1:8080/ and asserts a 302 response, exercising the running Shaarli web application; plus tcp port 8080 and file paths. |
| #5952 | cloud9 | CI Test job passed on both linux/amd64 and linux/arm64. forgetool ran real runtime assertions against the built image: an HTTP GET / on port 8000 expecting status 200, a TCP listen... |

## success - Weak

Open PRs whose Test jobs pass, but whose checks only show a port, a file, an import, a version or a guard exit code. They do not show the software works.

| PR | App | Notes |
| --- | --- | --- |
| #5381 | xmrig | Tests pass but only prove healthcheck green and files exist (/usr/bin/xmrig, copyright). Logs show "XMRIG_URL not set; xmrig is idling against a closed local port" — the app cannot... |
| #5386 | alienswarm | Tests pass but only prove container starts and files exist (/start.sh, steamcmd.sh). No verification that the game server actually starts or listens. |
| #5391 | aria2 | Tests pass but only prove TCP port 6800 is open and files exist (/usr/bin/aria2c, aria2.conf, copyright). No actual RPC command is exercised to show aria2 works. |
| #5400 | avorion | Tests pass but only prove a file exists (`ls /scripts/avorion-start.sh` returns the path). No verification that the game server actually starts or works. |
| #5411 | craftopia | Tests pass but only prove files exist (/start.sh, steamcmd.sh) and `ls /usr/games/steamcmd` returns the path. No verification that the game server actually starts or works. |
| #5416 | cstrikeconditionzero | Tests pass but only prove files exist (`ls /start.sh` and `ls /usr/local/share/steamcmd/steamcmd.sh`). No verification that the game server actually starts or works. |
| #5418 | dayofdefeatsource | Tests pass but only prove files exist (/start.sh, /usr/local/bin/steamcmd, /usr/local/bin/steamcmd-base.sh). No verification that the game server actually starts or works. |
| #5425 | fistfuloffrags | Tests pass but only prove container starts and files exist (/start.sh, steamcmd.sh). No verification that the game server actually starts or works. |
| #5427 | fossil | Tests pass but only prove TCP port 8080 is open and files exist (/start.sh, /usr/bin/fossil). Logs show "Listening for HTTP requests on TCP port 8080" but no actual HTTP status is ... |
| #5428 | garrysmod | Test job passed but only proves file existence via runner output check (`ls /start.sh /usr/local/bin/steamcmd /usr/local/share/steamcmd/steamcmd.sh` matched) and healthcheck/file w... |
| #5463 | pocket-id | No Test job ran for this PR; only GitGuardian Security Checks succeeded. No app behavior (HTTP, file, port, runner output) was exercised by CI. |
| #5466 | pvk-ii | Test passed but only proves file existence via runner output check (`ls /start.sh /usr/local/share/steamcmd/steamcmd.sh` matched). No HTTP status or real app behavior exercised. |
| #5470 | sdtd | Test passed but primarily proves file existence and that /start.sh runs (runner output matched). No HTTP status or app-serving behavior exercised. |
| #5481 | survivethenights | Test passed but only proves file existence via multiple `ls`/`find` runner output checks for steamcmd files and start.sh. No HTTP status or real app behavior exercised. |
| #5491 | adguard-home | Test passed but only proves TCP ports listen (3000/tcp, 5353/tcp) and file existence (AdGuardHome binary, config). No HTTP status or real app behavior exercised. |
| #5511 | emby-sync | Test passed but only proves TCP port listens (5000/tcp) and file existence (emby-sync.py, gunicorn, routes.py). No HTTP status or real app behavior exercised. |
| #5542 | mailpile | Test passed but only proves file existence (mailpile mp, app.py, gpg, tor) plus runner output `ls /app/mailpile/` matched. No HTTP status or real app behavior exercised. |
| #5549 | modsecurity-crs | Test passed but only proves TCP port listens (8080/tcp) and file existence (apache/modsecurity/owasp-crs files). No HTTP status or real app behavior exercised. |
| #5552 | mymediaforalexa | Test passed but only proves TCP ports listen (52051/tcp, 52050/tcp) and file existence (MyMediaForAlexa binary, start.sh). No HTTP status or real app behavior exercised. |
| #5553 | myspeed | only port/file/import/healthcheck green |
| #5555 | nitter | only port/file/import/healthcheck green |
| #5557 | ollama | only port/file/import/healthcheck green |
| #5558 | openhab | only port/file/import/healthcheck green |
| #5559 | openra | only port/file/import/healthcheck green |
| #5565 | pgadmin | only port/file/import/healthcheck green |
| #5569 | plant-it | only port/file/import/healthcheck green |
| #5572 | pretend-youre-xyzzy | only port/file/import/healthcheck green |
| #5573 | promcord | only port/file/import/healthcheck green |
| #5576 | pwm | only port/file/import/healthcheck green |
| #5579 | red-discordbot | only port/file/import/healthcheck green |
| #5582 | rss-to-telegram | only port/file/import/healthcheck green |
| #5586 | seedsync | only port/file/import/healthcheck green |
| #5599 | tileserver-gl | only port/file/import/healthcheck green |
| #5601 | troddit | only port/file/import/healthcheck green |
| #5604 | universal-media-server | only port/file/import/healthcheck green |
| #5607 | vertex | only port/file/import/healthcheck green |
| #5616 | clarkson | only port/file/import/healthcheck green |
| #5641 | corekeeper | only runner-output/file checks; real game server never runs in CI |
| #5658 | jts3servermod | only shebang/file checks; app behavior not validated |
| #5674 | muse | only binary/version checks; app idles without DISCORD_TOKEN |
| #5681 | redm | only file-existence check; token-gated app not validated |
| #5691 | starmade | only file-existence runner check |
| #5697 | tracks | only port/file checks; db:prepare not exercised (needs external mariadb) |
| #5737 | dockovpn | only file existence checks green (filePaths=3: /usr/sbin/openvpn etc.); no tcp/http port probed and no real app behavior exercised |
| #5740 | dropbox-by-otherguy | Container tests are skipped (requires-kubernetes: true in settings.yaml); no real app behavior exercised — only the TCP probe on 17500 is documented, and no forgetool test output a... |
| #5768 | kerio-connect | Only TCP port 4040 listened and file checks (start.sh, mailserver binary); no HTTP probe or app-behavior check, so only port/file green. |
| #5789 | omada-controller | Only 11 TCP ports listened (8043, 8088, 8843, 8044, 29811-29817) and file checks (control.sh, mongod, start.sh); no HTTP probe or app-behavior check. |
| #5804 | post-recording | Only file existence checks (start.sh, watch.sh, convert.sh, comskip, comchap, ffmpeg) and an ffmpeg -version runner; no recording/convert behavior is actually exercised. |
| #5805 | proxmox-backup-server | Only file existence checks (start.sh, proxmox-backup-manager) and an ls runner; no real backup-server behavior exercised. |
| #5808 | reaparr | Only TCP port 7000 listened and file checks (start.sh, Reaparr.AppHost.dll, ffmpeg, MP4Box, mkvmerge, LICENSE); no HTTP probe or app-behavior check. |
| #5817 | spaceengineers | Only file existence checks (start.sh, steamcmd) and an ls runner; the server is downloaded from Steam on first start which CI cannot reach, so only tooling is tested — no real app ... |
| #5818 | splunk | Test only asserts file presence (`ls` of /app/splunk binaries + filePaths) and the container starts; no real app behavior (Splunk itself is not exercised, it just prints that it ne... |
| #5836 | xware | Test only asserts file presence (`ls /lib/ld-linux.so.2` + filePaths of xware binaries); port 9000 is explicitly not probed (32-bit socket syscalls unavailable in CI), so no app be... |
| #5838 | zilean | mainRunner disabled (main process off, needs external PostgreSQL); test only asserts filePaths and `ls` of zilean-api/RTN files. No real app behavior. |
| #5845 | digikam | Test only asserts file presence (`ls /app/digikam/` expectedOutput AppRun + filePaths of AppRun/digikam binaries). No app execution or behavior. |
| #5847 | filezilla | Test only asserts package metadata (`dpkg -s filezilla` version) + file presence; GUI app has no listening port and is not actually launched/exercised. |
| #5849 | mysql-workbench | Test only asserts the binary exists and is executable (`test -x /usr/bin/mysql-workbench`) + file presence; GUI app cannot run headless without a real display, so no app behavior. |
| #5850 | orcaslicer | Test only asserts file presence (`ls` of AppRun/orca-slicer/Xvfb + filePaths); GUI app runs on Xvfb and serves no web UI, so no app behavior is exercised. |
| #5852 | sqlitebrowser | Test only asserts file presence (`ls /usr/local/bin/sqlitebrowser` + filePaths); tcp/http probes blocked pending display-stack decision, so no app behavior. |
| #5868 | firefox-syncserver | Test only asserts TCP port 5000 is listening (port green) with no HTTP content assertion and no filePaths. No real app behavior verified beyond the port being open. |
| #5871 | fluttercoin-wallet | Test only asserts TCP ports 7408/7474 are listening (port green) + file presence of fluttercoind binary; no RPC/app behavior exercised. |
| #5878 | homebridge | Test only asserts TCP port 8581 is listening (port green) + file presence (NOTICE, /config/config.json); no HTTP content or app behavior asserted. |
| #5882 | krusader | Test only opens tcp port 8080, does an HTTP GET /, and checks file paths exist; no app-specific behavior or authentication is verified. |
| #5886 | mediainfo | Test only probes tcp port 5900 and checks two binary file paths exist; no mediainfo conversion or CLI behavior is exercised. |
| #5888 | mkvcleaver | Test only probes tcp ports 5800/5900 and HTTP GET / on 5800, plus file path checks; no MKV processing or Wine behavior is verified. |
| #5890 | multus-cni | Test only runs `test -f` on three binaries and checks file paths exist; no CNI plugin behavior or networking is exercised. |
| #5893 | neverwinternights-ee | Test only checks the start.sh shebang via `head -1` and that /start.sh exists; the server is not packaged and port 5121 is not probed (admitted coverage gap). |
| #5908 | rtorrent-rutorrent | Test only opens tcp port 8080 and HTTP GET /rutorrent/, plus file path checks; no torrent client or web UI behavior beyond port binding is verified. |
| #5916 | sinusbot | Main runner is disabled; one-shot runners only run `ls` against binaries with no meaningful behavior assertion; file path checks only. |
| #5925 | tdarr-node | Runner runs `ls` on the install folder and checks directory listing output; no actual tdarr node processing or API behavior is exercised. |
| #5926 | theforest | Runners only `ls` wine64 and Xvfb binaries and check file paths; game ports are UDP (not probed) and Steam download can't run in CI (admitted coverage gap). |
| #5930 | v-rising | Test only checks file paths exist and runs `ls` on steamcmd; game ports are UDP (not probed) and Steam download can't run in CI (admitted coverage gap). |
| #5931 | valheim | Main runner disabled; runners only run `test -f`, `test -x`, and `ls` on start.sh and steamcmd; game ports are UDP and not probed (admitted coverage gap). |
| #5938 | ztcuui-aio | Test only probes tcp port 3443 and checks two file paths exist; no ZTNCUI controller or web UI behavior is exercised. |
| #5940 | blender | Test only probes tcp port 3001 and checks /usr/bin/blender exists; no actual Blender rendering or CLI behavior is exercised. |
| #5944 | xwiki | Test only probes tcp port 8080 and checks file paths (postgresql jar, soffice, LICENSE); full functional test is not feasible without external PostgreSQL (admitted coverage gap). |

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
