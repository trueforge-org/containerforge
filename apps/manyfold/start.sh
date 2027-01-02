#!/usr/bin/env bash
set -euo pipefail

# /app is read-only at runtime: logs, tmp and pids live under /tmp and are
# symlinked from /app/www at build time. start.sh creates the /tmp targets.
# Persistent state (secret key, sqlite database) lives in /config.
mkdir -p /tmp/manyfold/log /tmp/manyfold/tmp /tmp/manyfold/pids

# Secret key: from the environment, else generated once into /config and reused
# on later starts. Never logged.
SECRET_FILE="/config/secret_key_base.txt"
if [ -n "${SECRET_KEY_BASE:-}" ]; then
    echo "**** SECRET_KEY_BASE set in environment. ****"
elif [ -f "${SECRET_FILE}" ] && [ -s "${SECRET_FILE}" ]; then
    export SECRET_KEY_BASE="$(cat "${SECRET_FILE}" | tr -d '[:space:]')"
else
    echo "**** SECRET_KEY_BASE not set, generating. ****"
    KEY="$(ruby -rsecurerandom -e 'puts SecureRandom.hex(64)')"
    echo "${KEY}" > "${SECRET_FILE}"
    export SECRET_KEY_BASE="${KEY}"
fi

# Database: default to SQLite in /config for standalone operation. Manyfold's
# config/database.yml reads DATABASE_ADAPTER/DATABASE_NAME, not DATABASE_URL.
export DATABASE_ADAPTER="${DATABASE_ADAPTER:-sqlite3}"
export DATABASE_NAME="${DATABASE_NAME:-/config/manyfold.sqlite3}"

# Remove old pid in the event of an unclean shutdown
rm -f /tmp/manyfold/pids/server.pid

cd /app/www/ || exit 1

echo "**** Running Manyfold database init. ****"
/usr/bin/bundle exec rails db:prepare

cd /app/www
exec foreman start
