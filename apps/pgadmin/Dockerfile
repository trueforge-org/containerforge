FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573

# set version label
ARG VERSION
ARG TARGETARCH
USER root

ENV PIP_CACHE_DIR=/tmp/pip-cache \
    PIP_DISABLE_PIP_VERSION_CHECK=1

# UNVERIFIED: libmagic1 is inferred from upstream, drop it if ldd shows no need
RUN \
  echo "**** install packages ****" && \
  apt-get update && apt-get install -y --no-install-recommends \
    libmagic1 \
    libpq5 && \
  echo "**** install pgadmin ****" && \
  mkdir -p /app/pgadmin && \
  /usr/local/bin/python -m venv /app/pgadmin/venv && \
  # UNVERIFIED: pin the PyPI sha256 for pgadmin4 with --require-hashes (not read yet)
  /app/pgadmin/venv/bin/pip install --no-cache-dir \
    "pgadmin4==${VERSION}" \
    gunicorn==23.0.0 && \
  echo "**** install license ****" && \
  mkdir -p /usr/share/licenses/pgadmin && \
  curl -fL -o /usr/share/licenses/pgadmin/LICENSE \
    "https://raw.githubusercontent.com/pgadmin-org/pgadmin4/REL-$(echo "${VERSION}" | tr . _)/LICENSE" && \
  chown -R root:root /app/pgadmin && \
  chmod -R 755 /app/pgadmin && \
  echo "**** cleanup ****" && \
  rm -rf \
    /tmp/* \
    /root/.cache \
    /var/lib/apt/lists/*

# add local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 5050
VOLUME /config
WORKDIR /config
