FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
ARG TARGETARCH
ARG VERYSYNC_REF=master

USER root

ENV \
  HOME=/config \
  PORT=8886

RUN echo "*** Installing VeriSync ***" && \
  case "${TARGETARCH}" in \
    amd64) ;; \
    arm64) ;; \
    *) echo "Unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  base="verysync-linux-${TARGETARCH}-v${VERSION}" && \
  curl -fsSL -o /tmp/verysync.tar.gz \
    "https://raw.githubusercontent.com/Jonnyan404/verysync/${VERYSYNC_REF}/files/${base}.tar.gz" && \
  mkdir -p /tmp/verysync-src /app/verysync /usr/share/licenses/verysync && \
  tar -xzf /tmp/verysync.tar.gz -C /tmp/verysync-src && \
  install -m 0755 "/tmp/verysync-src/${base}/verysync" /app/verysync/verysync && \
  curl -fsSL -o /usr/share/licenses/verysync/LICENSE \
    "https://raw.githubusercontent.com/Jonnyan404/verysync/${VERYSYNC_REF}/LICENSE" && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  echo "*** Cleaning Up ***" && \
  rm -rf /tmp/verysync.tar.gz /tmp/verysync-src

USER apps
COPY --chmod=0755 . /

WORKDIR /app/verysync

EXPOSE 8886 22330

VOLUME /config
