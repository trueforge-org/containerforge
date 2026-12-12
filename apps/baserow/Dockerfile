
# Build stage: Python backend venv and Nuxt web frontend.
# Baserow requires Python ==3.14.*, so the backend venv uses a uv-managed CPython 3.14 (it ships Python.h for
# sdist-only wheels such as netifaces) installed under /app/baserow/python and copied to the runtime stage.
FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573 AS build

ARG VERSION
USER root
ENV \
  UV_CACHE_DIR=/tmp/baserow_uv_cache \
  YARN_CACHE_FOLDER=/tmp/yarn \
  UV_PYTHON_INSTALL_DIR=/app/baserow/python \
  UV_PYTHON_PREFERENCE=only-managed \
  NODE_OPTIONS=--max-old-space-size=4096 \
  HOME=/tmp

# uv is not in the python base, so it is copied from the same pinned image flexget uses.
COPY --from=ghcr.io/astral-sh/uv:0.13.14@sha256:c27ad011934a5ce853963fef628d402706dac38f6621bf9ccdae416e8fb225e8 /uv /uvx /bin/

# UNVERIFIED: the install commands below are a sketch. Check deploy/all-in-one and backend/docker at the tag for the exact
# uv and yarn steps.
RUN echo "*** Building Baserow ${VERSION} ***" && \
  mkdir -p /src /app/baserow && \
  curl -fsSL "https://github.com/baserow/baserow/archive/refs/tags/${VERSION}.tar.gz" | tar xz --strip-components=1 -C /src && \
  cd /src/backend && \
  uv python install 3.14 && \
  uv venv --python 3.14 /app/baserow/venv && \
  VIRTUAL_ENV=/app/baserow/venv uv sync --active --frozen --no-dev && \
  cp -a /src/backend /app/baserow/backend && \
  cd /src/web-frontend && \
  yarn install --frozen-lockfile && \
  yarn build && \
  cp -a /src/web-frontend /app/baserow/web-frontend && \
  rm -rf /tmp/yarn /tmp/baserow_uv_cache

# Runtime stage. Caddy comes from the sibling caddy image (binary at /app/caddy there).
# UNVERIFIED: no digest pinned for the caddy image. Pin it before merging.
FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573

ARG VERSION
USER root

ENV \
  HOME=/config \
  DATA_DIR=/config \
  BASEROW_PLUGIN_DIR=/config/plugins \
  UV_CACHE_DIR=/tmp/baserow_uv_cache \
  PYTHONUNBUFFERED=1 \
  PYTHONPYCACHEPREFIX=/tmp/pycache \
  DJANGO_SETTINGS_MODULE=baserow.config.settings.base \
  XDG_DATA_HOME=/config/caddy \
  XDG_CONFIG_HOME=/tmp \
  PYTHONPATH=/app/baserow/backend/src \
  PATH=/app/baserow/venv/bin:${PATH}

# UNVERIFIED: the apt package set is inferred from the upstream all-in-one image. Confirm the postgresql-client version matches the server.
RUN echo "*** Installing runtime packages ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    gettext \
    libpq5 \
    postgresql-client \
    supervisor \
    xmlsec1 && \
  rm -rf /var/lib/apt/lists/*

COPY --from=ghcr.io/trueforge-org/caddy:2.11.9@sha256:71700e0bcb0a1e54b78259b7c5cf53392b69b8baad42676fa987e47822683448 /app/caddy /usr/local/bin/caddy
COPY --from=build /app/baserow /app/baserow

# Premium and enterprise code is not shipped in this image (see the bake LICENSE note).
USER apps
COPY --chmod=0755 . /

EXPOSE 8080

VOLUME /config
