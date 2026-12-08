#!/usr/bin/env bash
set -euo pipefail

# /app/livestreamdvr/data is a symlink to /config/data. The subfolders follow the chart mounts.
mkdir -p /config/data/config /config/data/cache /config/data/logs /config/data/storage

# The release bundle includes buffer-equal-constant-time, which needs buffer.SlowBuffer. Node 25 and later removed it.
cat > /tmp/slowbuffer-shim.cjs <<'JS'
const buffer = require('buffer');
if (!buffer.SlowBuffer) {
  buffer.SlowBuffer = function SlowBuffer(size) {
    return Buffer.allocUnsafeSlow(size);
  };
  buffer.SlowBuffer.prototype = Buffer.prototype;
}
JS

cd /app/livestreamdvr/server
exec node --require /tmp/slowbuffer-shim.cjs --enable-source-maps build/server.js
