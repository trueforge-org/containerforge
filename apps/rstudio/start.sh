#!/usr/bin/env bash

# Single-user mode: no PAM logins, the server runs as the image user.
# Seed config only when missing; never overwrite user state.
mkdir -p /config/rstudio/run /config/rstudio/data /config/home /config/workspace
[ -f /config/rstudio/rserver.conf ] || touch /config/rstudio/rserver.conf
# Use SQLite with its database file under /config. The default SQLite location is
# /var/lib/rstudio-server, which is read-only at runtime, and the packaged /etc/rstudio/database.conf is root-only.
[ -f /config/rstudio/database.conf ] || printf 'provider=sqlite\ndirectory=/config/rstudio/data\n' > /config/rstudio/database.conf

# /etc/rstudio is read-only at runtime, so config, database, data dir and pid file all live under /config.
exec /usr/lib/rstudio-server/bin/rserver \
  --server-daemonize=0 \
  --www-address=0.0.0.0 \
  --www-port=8787 \
  --server-user="$(id -un)" \
  --auth-none=1 \
  --config-file=/config/rstudio/rserver.conf \
  --database-config-file=/config/rstudio/database.conf \
  --server-data-dir=/config/rstudio/data \
  --secure-cookie-key-file=/config/rstudio/data/secure-cookie-key \
  --server-pid-file=/config/rstudio/run/rserver.pid
