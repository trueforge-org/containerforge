#!/usr/bin/env bash

set -euo pipefail

mkdir -p /config/custom_footers /config/logs

# Upstream exits 1 when USE_DISCORD is true (its default) and no webhook is set.
# A labelled placeholder lets the container start. Real delivery needs a real webhook.
if [[ -z "${DISCORD_WEBHOOK_URL:-}" ]]; then
  echo "WARNING: DISCORD_WEBHOOK_URL is not set. Discord delivery will fail until a real webhook is configured."
  export DISCORD_WEBHOOK_URL="PLACEHOLDER-set-DISCORD_WEBHOOK_URL"
fi

# Seed the footer templates only when missing or empty; never overwrite user files.
for f in discord_footer.md slack_footer.md; do
  if [[ ! -s /config/custom_footers/$f && -f /defaults/custom_footers/$f ]]; then
    cp "/defaults/custom_footers/$f" "/config/custom_footers/$f"
  fi
done

cd /app
exec /app/venv/bin/python -m calendarr
