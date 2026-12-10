#!/usr/bin/env bash
set -euo pipefail

export HOME=/config
export PTS_CONFIG_DIR=/config
export PTS_LOG_DIR=/config
export PTS_CACHE_DIR=/tmp/plextraktsync

mkdir -p /config "${PTS_CACHE_DIR}"
cd /config

# OPEN: run mode. The chart runs a CronJob, so this image runs one sync and exits by default.
# UNVERIFIED: the sync subcommand name and its flags; confirm with `plextraktsync --help`.
# Without a Plex token (servers.yml) and Trakt token (.pytrakt.json), `sync` prompts for
# login and fails with EOF when no terminal is attached. On first run, stay up instead and
# wait for the credentials to be created with `docker exec -it <container> plextraktsync login`.
has_credentials() {
    [ -s /config/.pytrakt.json ] &&
        grep -Eq '^[[:space:]]*token:[[:space:]]*[^[:space:]~]' /config/servers.yml 2>/dev/null &&
        ! grep -Eq '^[[:space:]]*token:[[:space:]]*(null|~)?[[:space:]]*$' /config/servers.yml
}

if [ "$#" -eq 0 ]; then
    if ! has_credentials; then
        echo "First run: no Plex/Trakt credentials in /config. Run 'plextraktsync login' in this container to create them."
        trap 'exit 0' TERM INT
        while true; do
            sleep 3600 &
            wait $!
        done
    fi
    set -- sync
fi

exec /app/venv/bin/plextraktsync "$@"
