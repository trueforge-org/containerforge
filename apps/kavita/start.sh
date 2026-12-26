#!/usr/bin/env bash

if [[ ! -f "/config/appsettings.json" ]]; then
    if [[ -f /defaults/appsettings-init.json ]]; then
        cp /defaults/appsettings-init.json /config/appsettings.json
    elif [[ -f /app/config/appsettings-init.json ]]; then
        cp /app/config/appsettings-init.json /config/appsettings.json
    fi
fi

cd /app
exec /app/Kavita $@

