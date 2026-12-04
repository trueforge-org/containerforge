#!/usr/bin/env bash

mkdir -p /config/Config /config/Universe /config/Plugins /config/logs

# UNVERIFIED: seed the server's default config into /config with `cp -n` once the file names are known.
# UNVERIFIED: the bind address. Check that the server listens on 0.0.0.0, not localhost.

cd /config || exit 1
# The zip is a self-contained apphost that runs on its bundled runtime, not /usr/bin/dotnet. exec keeps it as PID 1.
exec /app/lmp/LMPServer-linux-x64/Server
