FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

ARG VERSION
ARG TARGETARCH
USER root

ENV HOME=/config

# Release tarball, verified against the checksums.txt asset of the v6.18.0 release (plan section 1).
# The upstream image is alpine (musl). This is a static Go build, so it is used on glibc ubuntu instead.
RUN set -eux; \
  case "${TARGETARCH}" in \
    amd64) ARCH=x86_64 ;; \
    arm64) ARCH=arm64 ;; \
    *) echo "unsupported arch ${TARGETARCH}" >&2; exit 1 ;; \
  esac; \
  curl -fsSL -o /tmp/ddns-go.tar.gz \
    "https://github.com/jeessy2/ddns-go/releases/download/v${VERSION}/ddns-go_${VERSION}_linux_${ARCH}.tar.gz"; \
  mkdir -p /tmp/ddns-go-extract /app /usr/share/licenses/ddns-go; \
  tar xzf /tmp/ddns-go.tar.gz -C /tmp/ddns-go-extract; \
  install -m 0755 /tmp/ddns-go-extract/ddns-go /app/ddns-go; \
  install -m 0644 /tmp/ddns-go-extract/LICENSE /usr/share/licenses/ddns-go/LICENSE; \
  chown -R apps:apps /app; \
  chmod -R 755 /app; \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 9876
VOLUME /config
