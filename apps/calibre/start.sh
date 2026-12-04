#!/usr/bin/env bash

# Library directory is a plan choice, not an upstream fact.
# calibre-server does not create a library; it exits when none exists.
# On first run, create an empty library (metadata.db) with calibredb.
LIBRARY=/config/library
if [ ! -f "${LIBRARY}/metadata.db" ]; then
  echo "No calibre library at ${LIBRARY}, creating an empty one"
  mkdir -p "${LIBRARY}"
  /opt/calibre/calibredb --with-library "${LIBRARY}" list >/dev/null || {
    echo "Failed to create calibre library at ${LIBRARY}" >&2
    exit 1
  }
fi

# UNVERIFIED: binary name and flags for the calibre content server; confirm on first build.
exec /opt/calibre/calibre-server --listen-on 0.0.0.0 --port 8080 /config/library
