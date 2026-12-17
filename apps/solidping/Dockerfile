FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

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
