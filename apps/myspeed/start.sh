#!/usr/bin/env bash

mkdir -p /config/data /config/bin

cd /app/myspeed || exit 1
exec node server
