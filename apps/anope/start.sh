#!/usr/bin/env bash
set -euo pipefail

export HOME=/config
mkdir -p /config
cd /config

# Seed the services config only when it is missing. Never overwrite user state.
if [ ! -f /config/services.conf ]; then
    cp /defaults/services.conf /config/services.conf
fi

# Foreground run (PID 1 via exec), config and databases kept in /config.
# Debian installs protocol modules under /usr/lib/anope/modules, so point
# Anope at that directory via --modulesdir.
exec anope --nofork --modulesdir=/usr/lib/anope --confdir=/config --datadir=/config
