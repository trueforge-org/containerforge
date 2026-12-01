#!/usr/bin/env bash
set -euo pipefail

# Config-file mode when a non-empty config exists; otherwise env mode (FRITZ_* vars).
# Without credentials the exporter exits 1, so idle and log instead of crash-looping.
CONFIG_FILE="${FRITZ_CONFIG_FILE:-/config/config.yaml}"

if [ ! -f /config/config.example.yaml ]; then
  cp /defaults/config.example.yaml /config/config.example.yaml
fi

if [ -s "${CONFIG_FILE}" ]; then
  echo "Using config file ${CONFIG_FILE}"
  exec /app/venv/bin/python -m fritzexporter --config "${CONFIG_FILE}" "$@"
fi

if [ -z "${FRITZ_USERNAME:-}" ] || { [ -z "${FRITZ_PASSWORD:-}" ] && [ -z "${FRITZ_PASSWORD_FILE:-}" ]; }; then
  echo "No ${CONFIG_FILE} and no FRITZ_USERNAME/FRITZ_PASSWORD(_FILE): not configured, idling. See /config/config.example.yaml." >&2
  echo "avm-exporter started in idle mode: answering 503 on port 9787, add credentials and restart to start the exporter."
  # Serve a 503 on the exporter port so the container is reachable (and probeable) while unconfigured.
  exec /app/venv/bin/python -c '
import http.server, os
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        body = b"avm-exporter is not configured: set FRITZ_USERNAME and FRITZ_PASSWORD or mount /config/config.yaml\n"
        self.send_response(503)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)
    def log_message(self, *args):
        pass
http.server.ThreadingHTTPServer((os.environ.get("FRITZ_LISTEN_ADDRESS", "0.0.0.0"), int(os.environ.get("FRITZ_PORT", "9787"))), H).serve_forever()
'
fi

exec /app/venv/bin/python -m fritzexporter "$@"
