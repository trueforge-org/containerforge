#!/usr/bin/env bash

mkdir -p /config/plugins
cd /config
exec /usr/local/bin/octoprint --basedir /config serve --host 0.0.0.0 --port 5000
