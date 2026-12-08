#!/usr/bin/env bash

mkdir -p /config/data

cd /app/mininote || exit 1
exec node index.js
