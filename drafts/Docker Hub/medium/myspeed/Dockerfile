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
  # UNVERIFIED: if the zip ships no built client or node_modules, run `npm ci --omit=dev` here with npm_config_cache=/tmp/npm
  # Data lives in /config; the symlink is dangling until start.sh creates /config/data
  ln -s /config/data /app/myspeed/data && \
  chown -R apps:apps /app/myspeed && \
  chmod -R 755 /app/myspeed && \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

WORKDIR /app/myspeed
EXPOSE 5216
VOLUME /config
