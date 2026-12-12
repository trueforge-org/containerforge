FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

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
