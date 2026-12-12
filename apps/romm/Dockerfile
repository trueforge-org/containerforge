
# Frontend build. Upstream builds the frontend on node alpine. romm's package.json requires node 24 and npm >=11.10,
# which the python base does not provide (it ships node 26), so this stage uses the node 24 image instead.
# The trueforge ubuntu base ships node and git, so node: is not needed.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS frontend-build

ARG VERSION
USER root

# No upstream checksum is published on the release.
# UNVERIFIED: the sha256 of this tarball must be self-computed and pinned before merge.
RUN echo "*** Fetching romm ${VERSION} source for the frontend ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends curl && \
  npm install -g npm@11.20.0 && \
  mkdir -p /src && \
  curl -fsSL -o /tmp/romm.tar.gz \
    "https://github.com/rommapp/romm/archive/refs/tags/${VERSION}.tar.gz" && \
  tar xzf /tmp/romm.tar.gz -C /src --strip-components=1 && \
  rm /tmp/romm.tar.gz && \
  cd /src/frontend && \
  npm ci --ignore-scripts --no-audit --no-fund && \
  npm run build && \
  mv dist /front-dist && \
  rm -rf /var/lib/apt/lists/*

# Backend build: the Python dependencies go into /app/venv, outside the runtime path that is read-only at runtime.
FROM ghcr.io/trueforge-org/python:3.15.2@sha256:064e0c7d1d04ba647bfd1f91e2bee22b8f8d1ad91e00997f3eae4deea94d2e9d AS build

ARG VERSION
ARG UV_VERSION=0.13.4
USER root

# Build headers for the Python wheels that compile against native libraries: libpq for psycopg, and
# MariaDB Connector/C (provides mariadb_config) for the mariadb Python package. python3-dev supplies Python.h
# for the C extension build (mariadb-python compiles against the system interpreter headers).
RUN apt-get update && \
  apt-get install -y --no-install-recommends \
    build-essential \
    libmariadb-dev \
    libpq-dev \
    python3-dev && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/*

# UNVERIFIED: the uv project sits at the source root (pyproject.toml and uv.lock). Confirm the layout at the tag.
RUN echo "*** Fetching romm ${VERSION} source ***" && \
  mkdir -p /src /app && \
  curl -fsSL -o /tmp/romm.tar.gz \
    "https://github.com/rommapp/romm/archive/refs/tags/${VERSION}.tar.gz" && \
  tar xzf /tmp/romm.tar.gz -C /src --strip-components=1 && \
  rm /tmp/romm.tar.gz

RUN echo "*** Installing Python dependencies with uv ***" && \
  pip install --no-cache-dir "uv==${UV_VERSION}" && \
  cd /src && \
  UV_PROJECT_ENVIRONMENT=/app/venv uv sync --frozen --no-cache && \
  cp -a /src/backend /app/backend && \
  install -Dm644 /src/LICENSE /usr/share/licenses/romm/LICENSE

# Runtime stage. The python base already runs as apps.
FROM ghcr.io/trueforge-org/python:3.15.2@sha256:064e0c7d1d04ba647bfd1f91e2bee22b8f8d1ad91e00997f3eae4deea94d2e9d

ARG VERSION
USER root

# UNVERIFIED: the apt package set (taken from the upstream Alpine runtime) and whether the python base already ships any of it.
# Valkey is not installed here. The chart uses the apps/valkey sibling instead.
RUN apt-get update && \
  apt-get install -y --no-install-recommends \
    libarchive-tools \
    libmagic1 \
    libpq5 \
    p7zip-full \
    tzdata && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/*

COPY --from=build /app /app
COPY --from=build /usr/share/licenses/romm /usr/share/licenses/romm
COPY --from=frontend-build /front-dist /app/frontend

RUN chown -R apps:apps /app && chmod -R 755 /app

ENV \
  HOME=/config \
  PYTHONDONTWRITEBYTECODE=1 \
  PYTHONUNBUFFERED=1 \
  PYTHONPATH=/app/backend \
  PATH=/app/venv/bin:${PATH}

USER apps
COPY --chmod=0755 . /

EXPOSE 10680

VOLUME /config
