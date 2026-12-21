FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

ARG VERSION

ENV \
  PYTHONUNBUFFERED=1 \
  PYTHONPATH=/app/invitarr

USER root

# discord.py 2.x compatibility patch for app/bot/cogs/app.py and run.py at ce30f13.
COPY scripts/invitarr-compat.patch /tmp/invitarr-compat.patch

RUN set -eux; \
    mkdir -p /app/invitarr /usr/share/licenses/invitarr; \
    curl -fsSL "https://github.com/Sleepingpirates/Invitarr/archive/${VERSION}.tar.gz" | tar xz -C /app/invitarr --strip-components=1; \
    cd /app/invitarr; \
    patch -p1 < /tmp/invitarr-compat.patch; \
    cp /app/invitarr/LICENSE /usr/share/licenses/invitarr/LICENSE; \
    /app/venv/bin/pip install --no-cache-dir "discord.py==2.7.1" "PlexAPI==4.18.3" texttable python-dotenv; \
    chown -R apps:apps /app; \
    chmod -R 755 /app; \
    rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

VOLUME /config

WORKDIR /config
