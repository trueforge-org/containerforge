FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/tmp \
  SP_DB_TYPE=sqlite \
  SP_DB_DIR=/config \
  SP_FILESTORAGE_LOCAL_ROOT=/config/files

RUN echo "*** Installing SolidPing ***" && \
  case "${TARGETARCH}" in \
    amd64) SP_SHA256=bab7dc9a04906a541faefc9499810b3160e2551ec525ccc562c5a86fd2ac9e1c ;; \
    arm64) SP_SHA256=0da722f46e6ccf5530676309203bf3dad3dc1541d364ae542a51a98337bd2e97 ;; \
    *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  curl -fsSL --proto '=https' -o \
    /tmp/solidping.gz \
    "https://github.com/fclairamb/solidping/releases/download/v${VERSION}/solidping-linux-${TARGETARCH}.gz" && \
  echo "${SP_SHA256}  /tmp/solidping.gz" | sha256sum -c - && \
  mkdir -p /app/solidping && \
  gunzip -c /tmp/solidping.gz > /app/solidping/solidping && \
  chmod 0755 /app/solidping/solidping && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  echo "*** Cleaning Up ***" && \
  rm -f /tmp/solidping.gz

USER apps
COPY --chmod=0755 . /

EXPOSE 4000

VOLUME /config
