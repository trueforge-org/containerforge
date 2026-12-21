FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

ARG VERSION
ARG TARGETARCH
USER root

ENV TZ=Etc/UTC \
  HOME=/config

RUN curl -fL -o /tmp/myspeed.zip \
    "https://github.com/gnmyt/myspeed/releases/download/v${VERSION}/MySpeed-${VERSION}.zip" && \
  mkdir -p /app/myspeed && \
  python3 -m zipfile -e /tmp/myspeed.zip /app/myspeed && \
  # The release zip ships the built client but no node_modules, so install the runtime dependencies from its lock file.
  # sqlite3 has no prebuilt binary for this Node.js and is compiled. Its node-gyp 8 needs distutils, which Python 3.12+ dropped,
  # so setuptools is installed for the build and removed again. node-gyp caches headers under /tmp, not HOME (/config).
  python3 -m pip install --no-cache-dir --root-user-action=ignore setuptools && \
  npm_config_cache=/tmp/npm npm_config_devdir=/tmp/node-gyp npm ci --omit=dev --no-audit --no-fund --prefix /app/myspeed && \
  python3 -m pip uninstall -y --root-user-action=ignore setuptools && \
  # Data and downloaded speedtest binaries live in /config; the symlinks are dangling until start.sh creates the targets
  ln -s /config/data /app/myspeed/data && \
  ln -s /config/bin /app/myspeed/bin && \
  chown -R apps:apps /app/myspeed && \
  chmod -R 755 /app/myspeed && \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

WORKDIR /app/myspeed
EXPOSE 5216
VOLUME /config
