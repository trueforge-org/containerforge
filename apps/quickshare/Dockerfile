FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config

RUN echo "*** Installing quickshare ***" && \
  case "${TARGETARCH}" in \
    amd64) ;; \
    arm64) ;; \
    *) echo "unsupported arch ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  mkdir -p /app /usr/share/licenses/quickshare && \
  curl -fsSL -o \
    /tmp/qs.zip \
    "https://github.com/ihexxa/quickshare/releases/download/v${VERSION#v}/quickshare_linux_${TARGETARCH}.zip" && \
  unzip -j /tmp/qs.zip 'dist/*/quickshare' -d /app && \
  chmod 0755 /app/quickshare && \
  curl -fsSL -o \
    /usr/share/licenses/quickshare/LICENSE \
    "https://raw.githubusercontent.com/ihexxa/quickshare/v${VERSION#v}/LICENSE" && \
  chown -R root:root /app && \
  echo "*** Cleaning Up ***" && \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 8686

WORKDIR /config
VOLUME /config
