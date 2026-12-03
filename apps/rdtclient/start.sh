#!/usr/bin/env bash

# Only /config is writable at runtime. Create the XDG config folder when it is missing.
mkdir -p /config/xdg /config/db

cd /app || exit 1
exec dotnet /app/RdtClient.Web.dll
