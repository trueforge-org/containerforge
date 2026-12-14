# Initial draft from plan.md. Not built or tested.

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
ARG TARGETARCH
USER root

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      ca-certificates \
      curl \
      unzip; \
    rm -rf /var/lib/apt/lists/*

# The arm64 asset is named arm64v8, not arm64.
RUN set -eux; \
    case "${TARGETARCH}" in \
      amd64) asset_arch=amd64 ;; \
      arm64) asset_arch=arm64v8 ;; \
      *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    curl -fL -o /tmp/rustdesk.zip "https://github.com/rustdesk/rustdesk-server/releases/download/${VERSION}/rustdesk-server-linux-${asset_arch}.zip"; \
    mkdir -p /app/rustdesk /usr/share/licenses/rustdesk; \
    unzip -j -o /tmp/rustdesk.zip '*hbbs' '*hbbr' -d /app/rustdesk; \
    chmod 0755 /app/rustdesk/hbbs /app/rustdesk/hbbr; \
    curl -fL -o /usr/share/licenses/rustdesk/LICENSE "https://raw.githubusercontent.com/rustdesk/rustdesk-server/${VERSION}/LICENSE"; \
    rm -f /tmp/rustdesk.zip

# Keys and state are written to the working directory, so run from /config (plan section 4).
ENV HOME=/config \
    TMPDIR=/tmp

USER apps
COPY --chmod=0755 . /

EXPOSE 21115 21116 21116/udp 21117 21118 21119

VOLUME /config
WORKDIR /config
