FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config

RUN echo "*** Installing ntfy ***" && \
  case "${TARGETARCH}" in \
    amd64|arm64) ;; \
    *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  base="https://github.com/binwiederhier/ntfy/releases/download/v${VERSION}" && \
  curl -fsSL -o "/tmp/ntfy_${VERSION}_linux_${TARGETARCH}.tar.gz" \
    "${base}/ntfy_${VERSION}_linux_${TARGETARCH}.tar.gz" && \
  curl -fsSL -o /tmp/checksums.txt \
    "${base}/checksums.txt" && \
  (cd /tmp && grep " ntfy_${VERSION}_linux_${TARGETARCH}\.tar\.gz\$" checksums.txt | sha256sum -c -) && \
  mkdir -p /tmp/ntfy && \
  tar xzf "/tmp/ntfy_${VERSION}_linux_${TARGETARCH}.tar.gz" --strip-components=1 -C /tmp/ntfy && \
  install -m 0755 /tmp/ntfy/ntfy /app/ntfy && \
  mkdir -p /usr/share/licenses/ntfy && \
  cp /tmp/ntfy/LICENSE /usr/share/licenses/ntfy/LICENSE && \
  curl -fsSL -o /usr/share/licenses/ntfy/LICENSE.GPLv2 \
    "https://raw.githubusercontent.com/binwiederhier/ntfy/v${VERSION}/LICENSE.GPLv2" && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 8080

VOLUME /config
