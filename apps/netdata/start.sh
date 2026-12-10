#!/usr/bin/env bash

# persistent state (config, database, cloud identity) lives in /config; caches and logs go to /tmp
mkdir -p /config/netdata/etc /config/netdata/lib /tmp/netdata/cache /tmp/netdata/log

# seed the stock config only when it is missing or empty; never overwrite user changes
if [ -z "$(ls -A /config/netdata/etc 2>/dev/null)" ]; then
  cp -a /opt/netdata/etc/netdata/. /config/netdata/etc/
fi

export NETDATA_CONFIG_DIR=/config/netdata/etc
export NETDATA_LIB_DIR=/config/netdata/lib
export NETDATA_CACHE_DIR=/tmp/netdata/cache
export NETDATA_LOG_DIR=/tmp/netdata/log


# run in the foreground so netdata is PID 1 and receives signals
exec /opt/netdata/bin/srv/netdata -D
