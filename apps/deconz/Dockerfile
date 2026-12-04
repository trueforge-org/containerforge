FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
ARG TARGETARCH
ARG CHANNEL=stable
# UNVERIFIED: upstream publishes no checksum. These are our own pins, computed from the vendor .deb (2.33.2, stable) fetched over HTTP.
ARG DECONZ_SHA256_AMD64="d3afbeadfa29ccb2e19b2d9497799a8c6f484757ac30b9fb9912a8ea73a64225"
ARG DECONZ_SHA256_ARM64="2f8fc34f2c5dd2e8b73faa3d636dec21be96e135fa238cb817a96524e2f27312"
USER root

ENV \
  HOME=/config \
  DECONZ_APPDATA_DIR=/config \
  DECONZ_WEB_PORT=8080 \
  DECONZ_WS_PORT=8443 \
  DECONZ_UPNP=0 \
  QT_QPA_PLATFORM=minimal

# Vendor .deb installed with apt so apt resolves the Qt5 dependencies.
# UNVERIFIED: the .deb is downloaded over plain HTTP; the sha256 pin is the only integrity check.
# UNVERIFIED: the binary path /usr/bin/deCONZ is assumed; no license file is shipped yet.
RUN set -eu; \
  case "$TARGETARCH" in \
    amd64) deb_url="http://deconz.dresden-elektronik.de/ubuntu/${CHANNEL}/deconz-${VERSION}-qt5.deb"; deb_sha="${DECONZ_SHA256_AMD64}" ;; \
    arm64) deb_url="http://deconz.dresden-elektronik.de/debian/${CHANNEL}/deconz_${VERSION}-debian-buster-${CHANNEL}_arm64.deb"; deb_sha="${DECONZ_SHA256_ARM64}" ;; \
    *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
  esac; \
  if [ -z "${deb_sha}" ]; then echo "sha256 pin for ${TARGETARCH} is not set" >&2; exit 1; fi; \
  echo "*** Installing deCONZ ${VERSION} ***"; \
  apt-get update; \
  apt-get install -y --no-install-recommends curl ca-certificates; \
  curl -fL -o /tmp/deconz.deb "${deb_url}"; \
  echo "${deb_sha}  /tmp/deconz.deb" | sha256sum -c -; \
  apt-get install -y --no-install-recommends /tmp/deconz.deb; \
  setcap -r /usr/bin/deCONZ; \
  rm -f /tmp/deconz.deb; \
  mkdir -p /config; \
  chown apps:apps /config; \
  rm -rf /var/lib/apt/lists/*

USER apps
COPY --chmod=0755 . /

EXPOSE 8080
EXPOSE 8443

VOLUME /config
