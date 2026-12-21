#!/usr/bin/env bash

# persistent state (config, database, cloud identity) lives in /config; caches and logs go to /tmp
mkdir -p /config/netdata/etc /config/netdata/lib /tmp/netdata/cache /tmp/netdata/log /tmp/netdata/lock

# seed the stock config only when it is missing or empty; never overwrite user changes
if [ -z "$(ls -A /config/netdata/etc 2>/dev/null)" ]; then
  cp -a /opt/netdata/etc/netdata/. /config/netdata/etc/
fi

# netdata does not read NETDATA_*_DIR env vars; point its directories away from the read-only /opt/netdata/var
# run in the foreground so netdata is PID 1 and receives signals
exec /opt/netdata/bin/srv/netdata -D \
  -W set directories config /config/netdata/etc \
  -W set directories lib /config/netdata/lib \
  -W set directories cache /tmp/netdata/cache \
  -W set directories log /tmp/netdata/log \
  -W set directories lock /tmp/netdata/lock
