# Initial draft from plan.md. Not built or tested.
# OPEN (plan sections 3 and 10): web layer (gunicorn only here, or an nginx/openresty front), process supervisor, and port 4848 vs 8080.
# TODO (plan section 1): upstream FFmpeg download is incomplete (FFMPEG_DATE and SHA256_FFMPEG_* are undefined upstream). Not added yet.

############## build ##############
FROM ghcr.io/trueforge-org/python:3.15.2@sha256:064e0c7d1d04ba647bfd1f91e2bee22b8f8d1ad91e00997f3eae4deea94d2e9d AS build

ARG VERSION
# The source tarball has no published checksum. This value is self-computed from the GitHub archive for v0.19.3 and must be updated with VERSION.
ARG SHA256_SOURCE="d756bfe31608e3633bed65ecf9c46172f7c1a6792e028afae8895414cf21deba"

USER root

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      ca-certificates \
      curl \
      build-essential \
      default-libmysqlclient-dev \
      libonig-dev \
      pkg-config; \
    rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    mkdir -p /tmp/src; \
    curl -fL -o /tmp/tubesync.tar.gz "https://github.com/meeb/tubesync/archive/refs/tags/v${VERSION}.tar.gz"; \
    echo "${SHA256_SOURCE}  /tmp/tubesync.tar.gz" | sha256sum -c -; \
    tar xzf /tmp/tubesync.tar.gz -C /tmp/src --strip-components=1; \
    rm -f /tmp/tubesync.tar.gz

# Upstream v0.19.3 ships a Pipfile only (no Pipfile.lock, no requirements.txt), so the lock and
# requirements list are generated here with pipenv, the same way upstream's Dockerfile does.
# pipenv lives in its own venv in /tmp so it is not installed into /app/venv.
# hat-syslog 0.7.28 (pinned upstream) only ships wheels up to cp314, and this base is Python 3.15, so bump to 0.7.29 (cp315 wheel).
# The venv is built at its final path (/app/venv), because venv scripts keep absolute shebangs.
RUN set -eux; \
    sed -i 's/hat-syslog = "==0.7.28"/hat-syslog = "==0.7.29"/' /tmp/src/Pipfile; \
    grep -q 'hat-syslog.*0.7.29' /tmp/src/Pipfile; \
    python -m venv /tmp/pipenv-venv; \
    PIP_NO_CACHE_DIR=1 PIP_CACHE_DIR=/tmp/pip-cache /tmp/pipenv-venv/bin/pip install pipenv; \
    cd /tmp/src; \
    PIPENV_CACHE_DIR=/tmp/pipenv-cache PIPENV_VENV_IN_PROJECT=0 /tmp/pipenv-venv/bin/pipenv lock; \
    PIPENV_CACHE_DIR=/tmp/pipenv-cache /tmp/pipenv-venv/bin/pipenv requirements --from-pipfile > /tmp/requirements.txt; \
    rm -f /tmp/src/Pipfile.lock; \
    python -m venv /app/venv; \
    PIP_NO_CACHE_DIR=1 PIP_CACHE_DIR=/tmp/pip-cache /app/venv/bin/pip install -r /tmp/requirements.txt; \
    SITE_PACKAGES="$(/app/venv/bin/python -c 'import sysconfig; print(sysconfig.get_paths()["purelib"])')"; \
    cp -a /tmp/src/patches/yt_dlp/. "${SITE_PACKAGES}/yt_dlp/"; \
    cp -a /tmp/src/patches/hat/. "${SITE_PACKAGES}/hat/"

############## runtime ##############
FROM ghcr.io/trueforge-org/python:3.15.2@sha256:064e0c7d1d04ba647bfd1f91e2bee22b8f8d1ad91e00997f3eae4deea94d2e9d

ARG VERSION

USER root

# TODO (UNVERIFIED): ffmpeg and ffprobe are required (plan section 4, step 4). The asset name, date and sha256 are not in the plan.
# yt-dlp is not pinned yet (plan section 10).

# Shared library needed at runtime by onigurumacffi (pulled in by babi) in /app/venv.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends libonig5; \
    rm -rf /var/lib/apt/lists/*

COPY --from=build /tmp/src/tubesync /app/tubesync
COPY --from=build /app/venv /app/venv

RUN set -eux; \
    rm /app/tubesync/tubesync/local_settings.py.example; \
    mv /app/tubesync/tubesync/local_settings.py.container /app/tubesync/tubesync/local_settings.py; \
    sed -i "s|^DOWNLOADS_BASE_DIR = ROOT_DIR / 'downloads'\$|DOWNLOADS_BASE_DIR = CONFIG_BASE_DIR / 'downloads'|" /app/tubesync/tubesync/local_settings.py; \
    grep -qx "DOWNLOADS_BASE_DIR = CONFIG_BASE_DIR / 'downloads'" /app/tubesync/tubesync/local_settings.py; \
    mkdir -p /usr/share/licenses/tubesync
COPY --from=build /tmp/src/LICENSE /usr/share/licenses/tubesync/LICENSE

ENV PYTHONPATH=/app/tubesync \
    HOME=/config \
    XDG_CONFIG_HOME=/config/tubesync \
    XDG_STATE_HOME=/config/state \
    XDG_CACHE_HOME=/tmp/cache \
    SQLITE_TMPDIR=/tmp/cache \
    PYTHONPYCACHEPREFIX=/tmp/pycache \
    DENO_DIR=/tmp/deno \
    S6_CMD_WAIT_FOR_SERVICES_MAXTIME=0

USER apps
COPY --chmod=0755 . /

EXPOSE 4848

VOLUME /config
VOLUME /downloads
WORKDIR /config
