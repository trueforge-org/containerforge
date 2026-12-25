# Upstream: mealie-recipes/mealie docker/Dockerfile @ v3.31.0 (node frontend, uv wheel, venv at /opt/mealie).
# Adapted: ContainerForge python 3.15 bases (upstream supports only 3.14, see the build stage), /config data via symlink, USER apps.

# Source fetched once by tag and shared by the later stages.
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc AS source

ARG VERSION
USER root

RUN mkdir -p /src && \
  curl -fsSL -o /tmp/mealie.tar.gz \
    "https://github.com/mealie-recipes/mealie/archive/refs/tags/v${VERSION}.tar.gz" && \
  tar xf /tmp/mealie.tar.gz -C /src --strip-components=1 && \
  rm /tmp/mealie.tar.gz

# Frontend build. UNVERIFIED: upstream uses node 26; the node major in this base is not confirmed.
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc AS frontend

USER root
ENV npm_config_cache=/tmp/npm

COPY --from=source /src /src

RUN npm install -g pnpm@12.18.0 && \
  cd /src/frontend && \
  pnpm clean-install && \
  pnpm generate && \
  mkdir -p /out && \
  cp -a dist /out/dist && \
  rm -rf /tmp/*

FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc AS build

ARG VERSION
USER root

ENV PIP_CACHE_DIR=/tmp/pip \
  UV_CACHE_DIR=/tmp/uv \
  UV_FROZEN=1 \
  NLTK_DATA=/nltk_data/

RUN apt-get update && \
  apt-get install -y --no-install-recommends \
    build-essential \
    libpq-dev \
    libwebp-dev \
    libsasl2-dev \
    libldap2-dev \
    libssl-dev && \
  rm -rf /var/lib/apt/lists/*

COPY --from=source /src /src
COPY --from=frontend /out/dist /src/mealie/frontend

# Wheel and hashed dependency list are built from uv.lock; the venv lives outside /app.
# Upstream caps requires-python below 3.15, so uv.lock lists no Python 3.15 wheels and pip would compile
# every package. Lift the cap and refresh the lock: the locked versions stay, the missing wheels are added.
RUN pip install uv==0.13.7 && \
  cd /src && \
  grep -qx 'requires-python = ">=3.14,<3.15"' pyproject.toml && \
  sed -i 's/^requires-python = ">=3.14,<3.15"$/requires-python = ">=3.14"/' pyproject.toml && \
  env -u UV_FROZEN -u UV_EXTRA_INDEX_URL uv lock && \
  uv build --out-dir /tmp/dist && \
  uv export --no-dev --extra pgsql --no-emit-project --no-editable \
    --format requirements-txt --output-file /tmp/dist/dependencies.txt && \
  python3 -m venv --upgrade-deps /opt/mealie && \
  /opt/mealie/bin/pip install --require-hashes -r /tmp/dist/dependencies.txt && \
  /opt/mealie/bin/pip install --no-deps "/tmp/dist/mealie-${VERSION}-py3-none-any.whl" && \
  rm -rf /tmp/*

# UNVERIFIED: setup_nltk_data.sh was not read. It is run from the source tree and needs the
# network at build time only, so nothing is downloaded at runtime.
RUN mkdir -p /nltk_data && \
  PATH="/opt/mealie/bin:${PATH}" bash /src/docker/setup_nltk_data.sh && \
  chmod -R a+rX /nltk_data && \
  rm -rf /tmp/*

FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

ARG VERSION
USER root

ENV PRODUCTION=true \
  TESTING=false \
  APP_PORT=9000 \
  HOST=0.0.0.0 \
  MEALIE_HOME=/app \
  VENV_PATH=/opt/mealie \
  NLTK_DATA=/nltk_data/ \
  PYTHONUNBUFFERED=1 \
  PYTHONDONTWRITEBYTECODE=1 \
  PATH="/opt/mealie/bin:${PATH}"

# Check the base first: curl and libpq5 may already be present.
RUN apt-get update && \
  apt-get install -y --no-install-recommends \
    ffmpeg \
    libldap-common \
    libldap2 && \
  rm -rf /var/lib/apt/lists/*

COPY --from=build /opt/mealie /opt/mealie
COPY --from=build /nltk_data /nltk_data
COPY --from=build /src/LICENSE /usr/share/licenses/mealie/LICENSE

# Mealie writes .secret, .session_secret and the SQLite database under /app/data.
# /app is read-only at runtime, so the symlink points at the writable /config volume.
RUN ln -s /config/data /app/data

USER apps
COPY --chmod=0755 . /

EXPOSE 9000

VOLUME /config

WORKDIR /app
