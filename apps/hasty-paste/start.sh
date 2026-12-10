#!/usr/bin/env bash
set -eu

# Database and attachments live under /config/data (DB_URI, ATTACHMENTS_PATH).
# UNVERIFIED: whether `serve` runs DB migrations on start; check before release.
mkdir -p /config/data/attachments

# AUTH_TOKEN_SECRET and SESSION_SECRET are required by the app. Generate them once
# and keep them in /config. A value set in the environment takes precedence.
SECRETS_FILE=/config/data/secrets.env
if [[ ! -s "${SECRETS_FILE}" ]]; then
    umask 077
    {
        echo "AUTH_TOKEN_SECRET=$(tr -dc A-Za-z0-9 </dev/urandom | head -c 64)"
        echo "SESSION_SECRET=$(tr -dc A-Za-z0-9 </dev/urandom | head -c 64)"
    } > "${SECRETS_FILE}"
    echo "*** No AUTH_TOKEN_SECRET or SESSION_SECRET found, so random ones were generated and written to ${SECRETS_FILE} ***"
fi
AUTH_TOKEN_SECRET="${AUTH_TOKEN_SECRET:-$(grep -m1 '^AUTH_TOKEN_SECRET=' "${SECRETS_FILE}" | cut -d= -f2-)}"
SESSION_SECRET="${SESSION_SECRET:-$(grep -m1 '^SESSION_SECRET=' "${SECRETS_FILE}" | cut -d= -f2-)}"
export AUTH_TOKEN_SECRET SESSION_SECRET

cd /app
exec ./hasty-paste serve
