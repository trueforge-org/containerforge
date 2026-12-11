#!/usr/bin/env bash
set -euo pipefail

export HOME=/config

mkdir -p /config/jdownloader /config/output

# Copy the JAR to /config on first start so the app can write its files there.
# /app stays read-only. The copy is not refreshed when the image is updated.
if [ ! -f /config/jdownloader/JDownloader.jar ]; then
    cp /app/jdownloader/JDownloader.jar /config/jdownloader/JDownloader.jar
fi

heap_args=()
if [ -n "${JDOWNLOADER_MAX_MEM:-}" ]; then
    heap_args=("-Xmx${JDOWNLOADER_MAX_MEM}")
fi

cd /config/jdownloader

# After a self update, JDownloader starts its new version itself and the launcher exits.
# If the container's PID 1 exits, the container stops, so this script stays in the foreground.
# It starts JDownloader only when no instance is running, and stops the instances on SIGTERM/SIGINT.
jd_pids() {
    local p
    for p in /proc/[0-9]*; do
        case "$(tr '\0' ' ' < "${p}/cmdline" 2>/dev/null)" in
            *"-jar "*"JDownloader.jar"*) echo "${p#/proc/}" ;;
        esac
    done
}

stop_jd() {
    local pid
    for pid in $(jd_pids); do
        kill -TERM "${pid}" 2>/dev/null || true
    done
    exit 0
}
trap stop_jd TERM INT

while true; do
    if [ -z "$(jd_pids)" ]; then
        java "${heap_args[@]}" \
            -Djava.io.tmpdir=/tmp \
            -Djava.awt.headless=true \
            -jar /config/jdownloader/JDownloader.jar &
    fi
    sleep 5 &
    wait $!
done
