
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION
ARG TARGETARCH
USER root

# HOME holds the packaged binary's extraction cache (node_sqlite3.node), so it must be exec-capable; /tmp may be noexec
ENV \
  HOME=/config \
  PORT=8080 \
  NC_APP_DATA_DIR=/config

# Only releases up to 2026.06.1 ship Noco-linux-* binaries (see plan section 1)
RUN echo "*** Installing NocoDB ***" && \
  case "${TARGETARCH}" in \
    amd64) NOCO_ARCH=x64 ;; \
    arm64) NOCO_ARCH=arm64 ;; \
    *) echo "unsupported arch ${TARGETARCH}" && exit 1 ;; \
  esac && \
  mkdir -p /app /usr/share/licenses/nocodb && \
  curl -fsSL -o \
    /app/Noco \
    "https://github.com/nocodb/nocodb/releases/download/${VERSION}/Noco-linux-${NOCO_ARCH}" && \
  chmod 0755 /app/Noco && \
  echo "*** Fetching license (UNVERIFIED: tag URL for 2026.06.1; fall back to develop) ***" && \
  curl -fsSL -o \
    /usr/share/licenses/nocodb/LICENSE.md \
    "https://raw.githubusercontent.com/nocodb/nocodb/${VERSION}/LICENSE.md" && \
  chown -R apps:apps /app && chmod -R 755 /app

USER apps
COPY --chmod=0755 . /

EXPOSE 8080

VOLUME /config

WORKDIR /config

CMD ["/start.sh"]
