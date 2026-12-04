#!/usr/bin/env bash
set -euo pipefail

mkdir -p /config/logs
export HOME=/config

interval="${AMC_INTERVAL:-1800}"
action="${AMC_ACTION:-test}"
conflict="${AMC_CONFLICT:-auto}"
lang="${AMC_LANG:-English}"
input="${AMC_INPUT_DIR:-/watch}"
output="${AMC_OUTPUT_DIR:-/output}"

cd /app/filebot

# filebot.sh puts its data folder under /app/filebot/data by default, and /app is read-only.
# These system properties are appended after its defaults, so they point the data, cache and prefs at /config and /tmp.
export FILEBOT_OPTS="-Dapplication.dir=/config/data -Dapplication.cache=/tmp/filebot/cache -Duser.home=/config/data -Dnet.filebot.util.prefs.file=/config/data/prefs.properties -Dnet.filebot.license=/config/data/.license"

# The loop keeps AMC running on the interval, so this foreground loop does not use exec.
# AMC exits 100 when the input folder has no files to process, which is a normal idle result.
while true; do
    rc=0
    ./filebot.sh -script fn:amc \
        --output "${output}" \
        --action "${action}" \
        --conflict "${conflict}" \
        --lang "${lang}" \
        "${input}" 2>&1 | tee -a /config/logs/amc.log || rc=$?
    if [ "${rc}" -ne 0 ] && [ "${rc}" -ne 100 ]; then
        echo "AMC run failed (exit ${rc}), see /config/logs/amc.log"
    fi
    sleep "${interval}"
done
