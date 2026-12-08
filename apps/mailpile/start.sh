#!/usr/bin/env bash
set -euo pipefail

# Only the GnuPG home is created here. Mailpile state goes to /config via HOME=/config.
mkdir -p /config/gnupg
chmod 700 /config/gnupg

cd /app/mailpile

# Mailpile 1.0.0rc6 is Python 2 code and the image only ships Python 3.
# Try to start it; if the interpreter rejects the source, say so and idle
# instead of exiting, so the container stays inspectable.
rc=0
/app/venv/bin/python ./mp --www=0.0.0.0:33411 --wait || rc=$?
echo "[start] Mailpile exited with code ${rc}: its Python 2 source does not run on the Python 3 base. Idling." >&2
exec sleep infinity
