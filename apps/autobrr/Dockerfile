FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:c203eb4936fc9b9305906e23eb832cac9d78d6e8c944c44d35f857dd7aca4aa7

ARG VERSION
ARG TARGETARCH

USER root

# Prebuilt static Go binaries from the release tarball (no compile in this image).
RUN echo "*** Installing autobrr ${VERSION} ***" && \
  case "${TARGETARCH}" in \
    amd64) ASSET_ARCH=x86_64; ASSET_SHA256="${SHA256_AMD64}" ;; \
    arm64) ASSET_ARCH=arm64; ASSET_SHA256="${SHA256_ARM64}" ;; \
    *) echo "Unsupported architecture: ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  mkdir -p /tmp/autobrr-dist && \
  curl -fL -o /tmp/autobrr-dist/autobrr.tar.gz \
    "https://github.com/autobrr/autobrr/releases/download/v${VERSION}/autobrr_${VERSION}_linux_${ASSET_ARCH}.tar.gz" && \
  tar xzf /tmp/autobrr-dist/autobrr.tar.gz -C /tmp/autobrr-dist && \
  install -d /app /usr/share/licenses/autobrr && \
  install -m 0755 /tmp/autobrr-dist/autobrr /tmp/autobrr-dist/autobrrctl /app/ && \
  install -m 0644 /tmp/autobrr-dist/LICENSE /usr/share/licenses/autobrr/LICENSE && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  rm -rf /tmp/autobrr-dist

ENV \
  HOME=/config \
  XDG_CONFIG_HOME=/config \
  XDG_DATA_HOME=/config \
  AUTOBRR__HOST=0.0.0.0 \
  AUTOBRR__PORT=7474

USER apps
COPY --chmod=0755 . /

WORKDIR /app
EXPOSE 7474
VOLUME /config
