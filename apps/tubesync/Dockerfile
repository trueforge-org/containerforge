# Initial draft from plan.md. Not built or tested.
# OPEN (plan sections 3 and 10): web layer (gunicorn only here, or an nginx/openresty front), process supervisor, and port 4848 vs 8080.
# TODO (plan section 1): upstream FFmpeg download is incomplete (FFMPEG_DATE and SHA256_FFMPEG_* are undefined upstream). Not added yet.

############## build ##############
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc AS build

ARG VERSION

USER root

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      ca-certificates \
      curl; \
    rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    mkdir -p /tmp/src; \
    curl -fL -o /tmp/tubesync.tar.gz "https://github.com/meeb/tubesync/archive/refs/tags/v${VERSION}.tar.gz"; \
    tar xzf /tmp/tubesync.tar.gz -C /tmp/src --strip-components=1; \
    rm -f /tmp/tubesync.tar.gz

# The venv is built at its final path (/app/venv), because venv scripts keep absolute shebangs.
# Upstream ships a Pipfile (pipenv). pipenv's lock fails on mysqlclient (build libs) and its
# requirements output is empty, so install the packages directly with pip instead.
# mysqlclient is excluded: the app defaults to SQLite and only needs it when DATABASE_CONNECTION
# points at MySQL/MariaDB.
RUN set -eux; \
    python -m venv /app/venv; \
    PIP_NO_CACHE_DIR=1 PIP_CACHE_DIR=/tmp/pip-cache /app/venv/bin/pip install --no-cache-dir --only-binary=:all: \
      django==6.0.* \
      django-huey \
      pillow \
      whitenoise \
      gunicorn \
      httptools \
      django-basicauth \
      "psycopg[binary,pool]" \
      PySocks \
      "urllib3[socks]" \
      "requests[socks]" \
      curl-cffi \
      yt-dlp \
      emoji \
      brotli \
      html5lib \
      yt-dlp-remote-cipher \
      babi \
      "bgutil-ytdlp-pot-provider==2.0.2" \
      "django-tasks-db==0.13.0" \
      "hat-syslog==0.7.30" \
      "huey[stats]==3.5.4"

############## runtime ##############
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

ARG VERSION

USER root

# TODO (UNVERIFIED): ffmpeg and ffprobe are required (plan section 4, step 4). The asset name, date and sha256 are not in the plan.
# yt-dlp is not pinned yet (plan section 10).

COPY --from=build /tmp/src /app/tubesync
COPY --from=build /app/venv /app/venv

RUN set -eux; \
    mkdir -p /usr/share/licenses/tubesync; \
    cp /app/tubesync/LICENSE /usr/share/licenses/tubesync/LICENSE; \
    cp /app/tubesync/tubesync/tubesync/local_settings.py.container /app/tubesync/tubesync/tubesync/local_settings.py

ENV PYTHONPATH=/app/tubesync/tubesync \
    HOME=/config \
    XDG_CONFIG_HOME=/config/tubesync \
    XDG_STATE_HOME=/config/state \
    XDG_CACHE_HOME=/tmp/cache \
    SQLITE_TMPDIR=/tmp/cache \
    PYTHONPYCACHEPREFIX=/tmp/pycache \
    DENO_DIR=/tmp/deno \
    S6_CMD_WAIT_FOR_SERVICES_MAXTIME=0

# Install the app's vendored yt_dlp patches so `import yt_dlp.patch.check_thumbnails` resolves.
RUN set -eux; \
    YTDLP_DIR=$(/app/venv/bin/python -c 'import yt_dlp, os; print(os.path.dirname(yt_dlp.__file__))'); \
    cp -r /app/tubesync/patches/yt_dlp/* "${YTDLP_DIR}/"; \
    mkdir -p /downloads/cache /downloads/audio /downloads/video; \
    chown -R apps:apps /downloads; \
    chmod -R 775 /downloads

# WhiteNoise serves the CSS, fonts and images from STATIC_ROOT, which is read-only at runtime.
# os._exit skips the app's syslog handlers, which retry for 90s at exit when no syslog server runs.
# Loading the app creates files in /config and /downloads, so remove them again.
RUN set -eux; \
    cd /app/tubesync/tubesync; \
    DJANGO_SETTINGS_MODULE=tubesync.settings /app/venv/bin/python -Bu -c 'import os, django; from django.core.management import call_command; django.setup(); call_command("collectstatic", interactive=False); os._exit(0)'; \
    test -s static/styles/tubesync.css; \
    rm -rf /config/cache /config/tasks /downloads/cache/.ignore /tmp/cache /tmp/pycache

USER apps
COPY --chmod=0755 . /

EXPOSE 4848
HEALTHCHECK CMD ["/healthcheck.sh"]

VOLUME /config
VOLUME /downloads
WORKDIR /config
