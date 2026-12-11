#!/usr/bin/env bash
set -euo pipefail

# Replaces upstream entrypoint.sh. Upstream paths /.storage are remapped to /config/storage.
# Not carried over: HA add-on option import (HA_ADDON), SECRETS_PATH, and the
# nodemon config watch (config changes then need a restart).

store="/config/storage"
mkdir -p "${store}/matches" "${store}/train" "${store}/latest" "${store}/config"

export CONFIG_PATH="${CONFIG_PATH:-${store}/config}"

cd /double-take || exit 1

# Upstream runs this check before the API starts.
node -e 'require("./api/src/constants")()'

exec node api/server.js
