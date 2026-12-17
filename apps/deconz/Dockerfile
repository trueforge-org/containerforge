FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:1fde61b9533b8b58a3db1df4a39231505026961125375db690a057e225fab2f4

ARG VERSION
ARG TARGETARCH
ARG CHANNEL=stable
USER root

ENV \
  HOME=/config \
  DECONZ_APPDATA_DIR=/config \
  DECONZ_WEB_PORT=8080 \
  DECONZ_WS_PORT=8443 \
  DECONZ_UPNP=0 \
  QT_QPA_PLATFORM=offscreen

# Vendor .deb installed with apt so apt resolves the Qt5 dependencies.
RUN set -eu; \
  case "$TARGETARCH" in \
    amd64) deb_url="http://deconz.dresden-elektronik.de/ubuntu/${CHANNEL}/deconz-${VERSION}-qt5.deb" ;; \
    arm64) deb_url="http://deconz.dresden-elektronik.de/debian/${CHANNEL}/deconz_${VERSION}-debian-buster-${CHANNEL}_arm64.deb" ;; \
    *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
  esac; \
  echo "*** Installing deCONZ ${VERSION} ***"; \
  apt-get update; \
  apt-get install -y --no-install-recommends curl ca-certificates; \
  curl -fL -o /tmp/deconz.deb "${deb_url}"; \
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
