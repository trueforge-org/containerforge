#!/usr/bin/env bash

# UMS reads its profile from UMS_PROFILE (set in the Dockerfile to /config/profile).
profile="${UMS_PROFILE:-/config/profile}"
mkdir -p "${profile}"

# run from the install directory: UMS loads its web resources (web/) and jars relative to the
# working directory, as upstream UMS.sh does. Nothing is written there at runtime (/app is read-only).
cd /app/ums || exit 1

exec java -jar /app/ums/ums.jar "$@"
