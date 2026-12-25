
# Frontend build (Node) and source fetch. Node comes from the python base, which is only used in this stage.
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc AS frontend

ARG VERSION
USER root

ENV \
  HOME=/tmp \
  NPM_CONFIG_CACHE=/tmp/npm

RUN echo "*** Fetching linkding ${VERSION} ***" && \
  curl -fsL -o /tmp/linkding.tar.gz \
    "https://github.com/sissbruecker/linkding/archive/refs/tags/v${VERSION}.tar.gz" && \
  mkdir -p /build/linkding && \
  tar xzf /tmp/linkding.tar.gz -C /build/linkding --strip-components=1 && \
  rm /tmp/linkding.tar.gz

WORKDIR /build/linkding
RUN npm ci && \
  npm run build && \
  rm -rf node_modules

# Python dependencies in a project venv inside /app/linkding (the base /app/venv is never touched).
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc AS builder

USER root

ENV \
  HOME=/tmp \
  UV_CACHE_DIR=/tmp/uv

# UNVERIFIED: base may already ship uv. Version is upstream's installer pin (uv 0.8.13).
RUN pip install --no-cache-dir uv==0.8.13

COPY --from=frontend /build/linkding /app/linkding

WORKDIR /app/linkding
# UNVERIFIED: upstream also syncs the postgres group, which is not built here. Python 3.15 support is unverified.
RUN uv sync --frozen --no-dev && \
  mkdir -p data && \
  ./.venv/bin/python manage.py collectstatic --noinput && \
  rm -rf data && \
  ln -s /config/data data && \
  rm -rf /tmp/uv

# UNVERIFIED: upstream compiles libicu.so for SQLite ICU collation (compile-icu stage). Not ported yet.

FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

ARG VERSION
USER root

ENV \
  HOME=/config \
  VIRTUAL_ENV=/app/linkding/.venv \
  PATH=/app/linkding/.venv/bin:$PATH \
  UWSGI_MAX_FD=4096

COPY --from=builder /app/linkding /app/linkding

RUN chown -R apps:apps /app/linkding && \
  chmod -R 755 /app/linkding

USER apps
COPY --chmod=0755 . /

WORKDIR /app/linkding

EXPOSE 9090

VOLUME /config
