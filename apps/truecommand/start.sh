#!/bin/bash
set -euo pipefail

# TrueCommand Middleware persists its state and logs in /data. Bind /data to /config
# so state survives restarts; /config is an empty volume at container start.
mkdir -p /config/log

# The middleware reads its config from TC_CONFIG_FILE_PATH (default /etc/middleware/config.yaml)
# which is baked into the image read-only. It writes logs to /data/log (-> /config/log).
exec /usr/bin/truecommand-mw --type site
