#!/usr/bin/env bash
set -euo pipefail

# gluetun runs OpenVPN as the account with uid PUID. For a uid that has no
# account, gluetun appends one to /etc/passwd with an empty group field. musl
# (upstream's Alpine) accepts that line, glibc does not, so OpenVPN exits with
# "failed to find UID". Add a valid account first: gluetun then finds the uid
# and writes nothing itself. The default PUID (568, user apps) already exists.
# The account must not be named "nonrootuser": for an existing account of that
# name gluetun hands OpenVPN an empty user name.
puid="${PUID:-568}"
pgid="${PGID:-568}"
if [[ ! "${puid}" =~ ^[0-9]+$ || ! "${pgid}" =~ ^[0-9]+$ ]]; then
    echo "start.sh: PUID and PGID must be numbers, got PUID='${puid}' PGID='${pgid}'" >&2
    exit 1
fi
if ! getent passwd "${puid}" >/dev/null; then
    if [[ -w /etc/passwd ]]; then
        echo "gluetun:x:${puid}:${pgid}::/nonexistent:/usr/sbin/nologin" >> /etc/passwd
    else
        echo "start.sh: PUID=${puid} has no account and /etc/passwd is read-only;" \
            "use the default PUID=568 or a writable root filesystem" >&2
        exit 1
    fi
fi

exec /usr/local/bin/gluetun "$@"
