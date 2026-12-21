FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/tmp \
  SP_DB_TYPE=sqlite \
  SP_DB_DIR=/config \
  SP_FILESTORAGE_LOCAL_ROOT=/config/files

RUN echo "*** Installing SolidPing ***" && \
  curl -fsSL --proto '=https' -o \
    /tmp/solidping.gz \
    "https://github.com/fclairamb/solidping/releases/download/v${VERSION}/solidping-linux-${TARGETARCH}.gz" && \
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
