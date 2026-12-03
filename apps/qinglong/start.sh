#!/usr/bin/env bash

# Data lives in /config/data, which the image links to /app/qinglong/data.
mkdir -p /config/data

cd "${QL_DIR:-/app/qinglong}" || exit 1

# Replace this line with the real start command after reading those files in the probe run.
exec npm --prefix "${QL_DIR:-/app/qinglong}" run start
