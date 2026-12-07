#!/usr/bin/env bash
set -euo pipefail

mkdir -p /config/logs

# Seed the default instance config only when /config/config is missing or empty.
# Existing user state is never overwritten.
if [ ! -d /config/config ] || [ -z "$(ls -A /config/config 2>/dev/null)" ]; then
    mkdir -p /config/config
    cp -a /defaults/jts3servermod-config/. /config/config/
fi

# Run from /config: the plugin writes its bot log files relative to its working directory,
# and /app is read-only at runtime.
cd /config

# JTS3_JAVA_ARGS is intentionally word-split so several JVM flags can be passed in one variable.
# shellcheck disable=SC2086
exec java ${JTS3_JAVA_ARGS:--Xmx256M} -Djava.io.tmpdir=/tmp \
  -jar /app/jts3servermod/JTS3ServerMod.jar -log "${JTS3_LOG:-/config/logs/JTS3ServerMod_InstanceManager.cfg}"
