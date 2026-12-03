#!/usr/bin/env bash

# The server keeps its config, logs and library data in /config. Only that path is written.
mkdir -p /config
cd /config || exit 1

# The server needs a command. "start" runs the server in the foreground (see --help in the CI log).
exec /app/bin/YACReaderLibraryServer start
