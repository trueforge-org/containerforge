FROM ghcr.io/trueforge-org/python:3.15.2

ARG VERSION
ARG TARGETARCH
# No checksum is published upstream. This is the SHA-256 of the MySpeed-1.0.9.zip release asset, computed locally.
ARG MYSPEED_ZIP_SHA256=7cc615c146c00d4e3f35109e7c0cc153255248a3d26254195897e7514bccc182
USER root

ENV TZ=Etc/UTC \
  HOME=/config

# UNVERIFIED: unzip is not assumed present in the base, so the archive is extracted with Python's zipfile module.
RUN curl -fL -o /tmp/myspeed.zip \
    "https://github.com/gnmyt/myspeed/releases/download/v${VERSION}/MySpeed-${VERSION}.zip" && \
  echo "${MYSPEED_ZIP_SHA256}  /tmp/myspeed.zip" | sha256sum -c - && \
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
