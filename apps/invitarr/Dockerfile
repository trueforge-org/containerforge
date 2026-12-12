FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573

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
