FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

ARG VERSION
ARG TARGETARCH
USER root

# VERSION must stay at 2026.1.2 or older: cloudflared 2026.2.0+ removed proxy-dns.
RUN echo "*** Installing cloudflared ${VERSION} ***" && \
  case "$TARGETARCH" in \
    amd64) ;; \
    arm64) ;; \
    *) echo "Unsupported architecture: $TARGETARCH" && exit 1 ;; \
  esac && \
  curl -fsSL -o /tmp/cloudflared \
    "https://github.com/cloudflare/cloudflared/releases/download/${VERSION}/cloudflared-linux-${TARGETARCH}" && \
  install -D -m 0755 /tmp/cloudflared /app/cloudflared && \
  /app/cloudflared --version | grep -q "${VERSION}" && \
  install -d /usr/share/licenses/dns-doh-companion && \
  curl -fsSL -o /usr/share/licenses/dns-doh-companion/LICENSE \
    "https://raw.githubusercontent.com/cloudflare/cloudflared/${VERSION}/LICENSE" && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  rm -rf /tmp/*

ENV HOME=/tmp

USER apps
COPY --chmod=0755 . /

EXPOSE 5053/tcp 5053/udp

VOLUME /config
