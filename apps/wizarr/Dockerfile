# Static stage: npm builds the web assets; only app/static is kept.
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6 AS static

ARG VERSION
USER root

ENV npm_config_cache=/tmp/npm-cache

RUN \
  echo "**** fetch source code ****" && \
  mkdir -p /tmp/src && \
  curl -fL -o /tmp/wizarr.tar.gz \
    "https://github.com/Wizarrrr/wizarr/archive/refs/tags/v${VERSION}.tar.gz" && \
  tar xzf /tmp/wizarr.tar.gz -C /tmp/src --strip-components=1 && \
  echo "**** build static assets ****" && \
  npm --prefix /tmp/src/app/static/ ci && \
  DOCKER_BUILD=true npm --prefix /tmp/src/app/static/ run build && \
  rm -rf /tmp/src/app/static/node_modules /tmp/wizarr.tar.gz /tmp/npm-cache

# Backend stage: Python venv, translations and source, built on the python base.
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6 AS backend

ARG VERSION
USER root

# uv pinned to the same version and digest as apps/flexget
COPY --from=ghcr.io/astral-sh/uv:0.13.15@sha256:9e1afff0fa28872489c48436636abdb8b81f1a7cb4ad2052e73cb28b834f0027 /uv /usr/local/bin/uv

ENV UV_LINK_MODE=copy \
    UV_COMPILE_BYTECODE=1 \
    UV_CACHE_DIR=/tmp/uv-cache \
    UV_PYTHON_DOWNLOADS=never \
    UV_PROJECT_ENVIRONMENT=/app/wizarr/.venv

RUN \
  echo "**** fetch source code ****" && \
  mkdir -p /app/wizarr && \
  curl -fL -o /tmp/wizarr.tar.gz \
    "https://github.com/Wizarrrr/wizarr/archive/refs/tags/v${VERSION}.tar.gz" && \
  tar xzf /tmp/wizarr.tar.gz -C /app/wizarr --strip-components=1 && \
  echo "**** install python dependencies ****" && \
  cd /app/wizarr && \
  uv sync --frozen --no-dev --no-install-project && \
  uv sync --frozen --no-dev && \
  echo "**** compile translations ****" && \
  uv run --frozen --no-dev pybabel compile --use-fuzzy -d app/translations && \
  echo "**** default wizard steps ****" && \
  mkdir -p /opt/default_wizard_steps && \
  cp -r /app/wizarr/wizard_steps/. /opt/default_wizard_steps/ && \
  echo "**** cleanup ****" && \
  rm -rf /tmp/*

# bring in the built static assets from the static stage
COPY --from=static /tmp/src/app/static/ /app/wizarr/app/static/

# Final stage: runtime only.
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

# set version label
ARG VERSION
ARG TARGETARCH
USER root

ENV HOST=0.0.0.0 \
    PORT=5690 \
    FLASK_ENV=production \
    APP_VERSION=${VERSION} \
    PYTHONDONTWRITEBYTECODE=1 \
    XDG_CACHE_HOME=/tmp

# add wizarr and default wizard steps
COPY --from=backend /app/wizarr /app/wizarr
COPY --from=backend /opt/default_wizard_steps /opt/default_wizard_steps

# upstream writes the SQLite database under /data/database; point /data at /config/data.
# The base image ships a real /data directory, so rm -rf it first to replace it with the
# symlink (otherwise `ln -s` nests it at /data/data instead of replacing /data).
RUN rm -rf /data && ln -s /config/data /data

# add local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 5690
VOLUME /config

WORKDIR /config
