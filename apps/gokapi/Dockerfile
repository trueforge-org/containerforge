FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:c203eb4936fc9b9305906e23eb832cac9d78d6e8c944c44d35f857dd7aca4aa7

ARG VERSION
ARG TARGETARCH

USER root

ENV \
  HOME=/config \
  GOKAPI_CONFIG_DIR=/config/config \
  GOKAPI_DATA_DIR=/config/data

RUN set -eux; \
    case "${TARGETARCH}" in \
      amd64) ;; \
      arm64) ;; \
      *) echo "unsupported arch ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    curl -fsSL -o /tmp/gokapi.zip "https://github.com/Forceu/Gokapi/releases/download/v${VERSION}/gokapi-${VERSION}_linux-${TARGETARCH}.zip"; \
    unzip -q /tmp/gokapi.zip gokapi -d /app/; \
    mkdir -p /usr/share/licenses/gokapi; \
    curl -fsSL -o /usr/share/licenses/gokapi/LICENSE.md "https://raw.githubusercontent.com/Forceu/Gokapi/v${VERSION}/LICENSE.md"; \
    chown -R apps:apps /app; \
    chmod -R 755 /app; \
    rm -f /tmp/gokapi.zip

USER apps
COPY --chmod=0755 . /

EXPOSE 53842

VOLUME /config

WORKDIR /config
