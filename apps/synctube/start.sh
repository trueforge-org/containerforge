#!/usr/bin/env bash

mkdir -p /config/user


cd /app || exit 1
exec node build/server.js
