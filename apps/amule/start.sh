#!/usr/bin/env bash
set -euo pipefail

# HOME=/config puts amule's data in /config/.aMule.
export HOME=/config
mkdir -p /config/.aMule /config/downloads/incoming /config/downloads/temp
cd /config

# On first start, seed a minimal amule.conf so external connections work.
# aMule daemon refuses to start without AcceptExternalConnections=1 and a
# non-empty ECPassword. These are placeholder credentials for a fresh container;
# replace them in /config/.aMule/amule.conf after first start.
if [ ! -f /config/.aMule/amule.conf ]; then
  cat > /config/.aMule/amule.conf <<'EOF'
[eMule]
Nick=amule
[ExternalConnect]
AcceptExternalConnections=1
ECPassword=amule-placeholder-change-me
EOF
fi

# exec amuled in the foreground (no -f, which forks to the background).
exec amuled
